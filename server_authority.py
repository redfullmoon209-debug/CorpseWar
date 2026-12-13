"""Corpse War server authority foundation (Python 3.11+, stdlib).
Run python server_authority.py for local self-tests.
This is server-only code; NEVER export it as a client authority.
No public transport is provided. issue_session requires a verified identity
from a future authentication service. Local Godot saves are NOT authoritative.
Register only reviewed server-owned command handlers; deny unknown commands.
"""
import hashlib
import json
import math
import secrets
import sqlite3
import time
import unittest
import tempfile
from pathlib import Path

MAX_GOLD = 10**12
MAX_MESSAGE = 4096
MAX_SEQ = 2**53 - 1
MAX_COMMANDS_PER_SECOND = 30

class Denied(Exception):
    pass

def integer(value, low, high):
    if type(value) is not int or not low <= value <= high:
        raise Denied("invalid_integer")
    return value

def identifier(value):
    if not isinstance(value, str) or not 1 <= len(value) <= 96 or not value.isascii() or not all(c.isalnum() or c in "_-" for c in value):
        raise Denied("invalid_id")
    return value

def fields(payload, *names):
    if type(payload) is not dict or set(payload) != set(names):
        raise Denied("invalid_fields")

def token_hash(token):
    return hashlib.sha256(token.encode("ascii")).hexdigest()

SCHEMA = """
CREATE TABLE IF NOT EXISTS players(
 id TEXT PRIMARY KEY, gold INTEGER NOT NULL CHECK(gold BETWEEN 0 AND 1000000000000),
 role TEXT NOT NULL CHECK(role IN ('player','gm')), banned INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS sessions(
 digest TEXT PRIMARY KEY, player TEXT NOT NULL REFERENCES players(id),
 expires INTEGER NOT NULL, seq INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS rate(
 player TEXT PRIMARY KEY REFERENCES players(id), bucket INTEGER NOT NULL, count INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS items(
 id TEXT PRIMARY KEY, owner TEXT NOT NULL REFERENCES players(id), kind TEXT NOT NULL,
 tradable INTEGER NOT NULL CHECK(tradable IN (0,1))
);
CREATE TABLE IF NOT EXISTS offers(
 id TEXT PRIMARY KEY, sender TEXT NOT NULL REFERENCES players(id),
 recipient TEXT NOT NULL REFERENCES players(id), offered TEXT NOT NULL,
 requested TEXT NOT NULL, gold_out INTEGER NOT NULL, gold_in INTEGER NOT NULL,
 expires INTEGER NOT NULL, status TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS audit(
 id INTEGER PRIMARY KEY, at INTEGER NOT NULL, player TEXT NOT NULL,
 action TEXT NOT NULL, outcome TEXT NOT NULL, detail TEXT NOT NULL DEFAULT ''
);
"""

class Authority:
    def __init__(self, path):
        self.path = str(path)
        with self.connect() as db:
            db.execute("PRAGMA journal_mode=WAL")
            db.executescript(SCHEMA)
        self.handlers = {
            "trade_offer": self._offer,
            "trade_accept": self._accept,
            "trade_cancel": self._cancel,
        }

    def connect(self):
        db = sqlite3.connect(self.path, timeout=10)
        db.row_factory = sqlite3.Row
        db.execute("PRAGMA foreign_keys=ON")
        return db

    # TRUSTED SERVER ONLY: not exposed as player commands.
    def provision_player(self, player):
        with self.connect() as db:
            db.execute("INSERT INTO players(id,gold,role) VALUES(?,0,'player')", (identifier(player),))

    def issue_session(self, verified_player, ttl=3600):
        identifier(verified_player)
        integer(ttl, 1, 86400)
        token = secrets.token_urlsafe(32)
        with self.connect() as db:
            row = db.execute("SELECT banned FROM players WHERE id=?", (verified_player,)).fetchone()
            if not row or row["banned"]:
                raise Denied("account_unavailable")
            db.execute("INSERT INTO sessions(digest,player,expires) VALUES(?,?,?)",
                       (token_hash(token), verified_player, int(time.time()) + ttl))
        return token

    def revoke_session(self, token):
        with self.connect() as db:
            db.execute("DELETE FROM sessions WHERE digest=?", (token_hash(token),))

    @staticmethod
    def require_gm(db, player):
        row = db.execute("SELECT role,banned FROM players WHERE id=?", (player,)).fetchone()
        if not row or row["role"] != "gm" or row["banned"]:
            raise Denied("forbidden")

    @staticmethod
    def _balance(db, player):
        row = db.execute("SELECT gold,banned FROM players WHERE id=?", (player,)).fetchone()
        if not row or row["banned"]:
            raise Denied("account_unavailable")
        return row["gold"]

    @staticmethod
    def _gold(db, player, delta):
        balance = Authority._balance(db, player) + delta
        if not 0 <= balance <= MAX_GOLD:
            raise Denied("invalid_balance")
        db.execute("UPDATE players SET gold=? WHERE id=?", (balance, player))

    def grant_reward(self, verified_player, gold, kinds):
        """Internal reward hook. Caller must verify reward eligibility/idempotency.
        Not a player command; do not bind directly to network input."""
        integer(gold, 0, MAX_GOLD)
        if type(kinds) is not list or len(kinds) > 100:
            raise Denied("invalid_reward")
        ids = []
        with self.connect() as db:
            db.execute("BEGIN IMMEDIATE")
            self._gold(db, verified_player, gold)
            for kind in kinds:
                item = secrets.token_hex(16)
                db.execute("INSERT INTO items VALUES(?,?,?,1)", (item, verified_player, identifier(kind)))
                ids.append(item)
            db.execute("INSERT INTO audit(at,player,action,outcome,detail) VALUES(?,?,?,?,?)",
                       (int(time.time()), verified_player, "server_reward", "ok", json.dumps({"gold":gold,"items":ids})))
        return ids

    def execute(self, token, seq, action, payload):
        """Authenticated command gateway. Transport must enforce TLS, request
        byte limits before decoding, IP throttling and verified login."""
        if not isinstance(token, str) or len(token) != 43 or not token.isascii():
            return {"ok":False,"error":"unauthenticated"}
        try:
            integer(seq, 1, MAX_SEQ)
            identifier(action)
            if type(payload) is not dict or len(json.dumps(payload, allow_nan=False).encode()) > MAX_MESSAGE:
                raise Denied("invalid_payload")
        except (Denied, TypeError, ValueError, OverflowError, RecursionError):
            return {"ok":False,"error":"invalid_request"}
        now = int(time.time())
        with self.connect() as db:
            db.execute("BEGIN IMMEDIATE")
            row = db.execute("""SELECT s.player,s.seq,s.expires,p.banned FROM sessions s
                JOIN players p ON p.id=s.player WHERE digest=?""", (token_hash(token),)).fetchone()
            if not row or row["expires"] <= now or row["banned"]:
                return {"ok":False,"error":"unauthenticated"}
            actor = row["player"]
            rate = db.execute("SELECT bucket,count FROM rate WHERE player=?", (actor,)).fetchone()
            count = rate["count"] if rate and rate["bucket"] == now else 0
            if count >= MAX_COMMANDS_PER_SECOND:
                return {"ok":False,"error":"rate_limited"}
            db.execute("""INSERT INTO rate VALUES(?,?,?) ON CONFLICT(player)
                DO UPDATE SET bucket=excluded.bucket,count=excluded.count""", (actor,now,count+1))
            if seq <= row["seq"]:
                return {"ok":False,"error":"replayed_command"}
            db.execute("UPDATE sessions SET seq=? WHERE digest=?", (seq, token_hash(token)))
            db.execute("SAVEPOINT command")
            try:
                handler = self.handlers.get(action)
                if handler is None:
                    raise Denied("unknown_command")
                result = handler(db, actor, payload, now)
                db.execute("RELEASE command")
                outcome = "ok"
                response = {"ok":True,"result":result}
            except Denied as exc:
                db.execute("ROLLBACK TO command")
                db.execute("RELEASE command")
                outcome = str(exc)
                response = {"ok":False,"error":outcome}
            db.execute("INSERT INTO audit(at,player,action,outcome,detail) VALUES(?,?,?,?,?)",
                       (now,actor,action,outcome,json.dumps({"seq":seq,"offer":payload.get("offer")})))
            return response

    @staticmethod
    def _items(db, owner, ids):
        if type(ids) is not list or len(ids) > 20:
            raise Denied("invalid_items")
        for item in ids:
            identifier(item)
        if len(set(ids)) != len(ids):
            raise Denied("duplicate_item")
        for item in ids:
            row = db.execute("SELECT owner,tradable FROM items WHERE id=?", (item,)).fetchone()
            if not row or row["owner"] != owner or not row["tradable"]:
                raise Denied("item_unavailable")

    def _offer(self, db, actor, p, now):
        fields(p,"recipient","offered","requested","gold_out","gold_in")
        recipient = identifier(p["recipient"])
        if actor == recipient:
            raise Denied("self_trade")
        a = integer(p["gold_out"],0,MAX_GOLD)
        b = integer(p["gold_in"],0,MAX_GOLD)
        self._items(db,actor,p["offered"])
        self._items(db,recipient,p["requested"])
        if self._balance(db,actor) < a or self._balance(db,recipient) < b:
            raise Denied("insufficient_gold")
        if not (a or b or p["offered"] or p["requested"]):
            raise Denied("empty_trade")
        if db.execute("SELECT COUNT(*) FROM offers WHERE sender=? AND status='open' AND expires>?", (actor,now)).fetchone()[0] >= 10:
            raise Denied("too_many_offers")
        offer = secrets.token_hex(16)
        db.execute("INSERT INTO offers VALUES(?,?,?,?,?,?,?,?,?)",
                   (offer,actor,recipient,json.dumps(p["offered"]),json.dumps(p["requested"]),a,b,now+120,"open"))
        return {"offer":offer,"expires":now+120}

    def _accept(self, db, actor, p, now):
        fields(p,"offer")
        offer = identifier(p["offer"])
        r = db.execute("SELECT * FROM offers WHERE id=?", (offer,)).fetchone()
        if not r or r["recipient"] != actor or r["status"] != "open" or r["expires"] <= now:
            raise Denied("offer_unavailable")
        sender = r["sender"]
        outgoing, incoming = json.loads(r["offered"]), json.loads(r["requested"])
        self._items(db,sender,outgoing)
        self._items(db,actor,incoming)
        a,b = r["gold_out"],r["gold_in"]
        if self._balance(db,sender) < a or self._balance(db,actor) < b:
            raise Denied("insufficient_gold")
        self._gold(db,sender,b-a)
        self._gold(db,actor,a-b)
        for item in outgoing:
            db.execute("UPDATE items SET owner=? WHERE id=?", (actor,item))
        for item in incoming:
            db.execute("UPDATE items SET owner=? WHERE id=?", (sender,item))
        db.execute("UPDATE offers SET status='done' WHERE id=?", (offer,))
        return {"offer":offer,"status":"done"}

    def _cancel(self, db, actor, p, now):
        fields(p,"offer")
        offer = identifier(p["offer"])
        changed = db.execute("""UPDATE offers SET status='cancelled'
            WHERE id=? AND status='open' AND (sender=? OR recipient=?)""", (offer,actor,actor))
        if changed.rowcount != 1:
            raise Denied("offer_unavailable")
        return {"offer":offer,"status":"cancelled"}

class SecurityTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.a = Authority(Path(self.tmp.name)/"test.db")
        for name in ("alice","bob","eve"):
            self.a.provision_player(name)
        self.item = self.a.grant_reward("alice",100,["sword"])[0]
        self.a.grant_reward("bob",50,[])
        self.alice,self.bob,self.eve = [self.a.issue_session(x) for x in ("alice","bob","eve")]
    def offer(self, seq=1):
        return self.a.execute(self.alice,seq,"trade_offer",{"recipient":"bob","offered":[self.item],"requested":[],"gold_out":10,"gold_in":5})["result"]["offer"]
    def test_trade_and_replay(self):
        offer = self.offer()
        self.assertFalse(self.a.execute(self.eve,1,"trade_accept",{"offer":offer})["ok"])
        self.assertTrue(self.a.execute(self.bob,1,"trade_accept",{"offer":offer})["ok"])
        self.assertFalse(self.a.execute(self.bob,1,"trade_accept",{"offer":offer})["ok"])
        self.assertFalse(self.a.execute(self.bob,2,"trade_accept",{"offer":offer})["ok"])
        with self.a.connect() as db:
            self.assertEqual(db.execute("SELECT owner FROM items WHERE id=?", (self.item,)).fetchone()[0],"bob")
            self.assertEqual(self.a._balance(db,"alice"),95)
            self.assertEqual(self.a._balance(db,"bob"),55)
    def test_overlapping_offers(self):
        first,second = self.offer(),self.offer(2)
        self.assertTrue(self.a.execute(self.bob,1,"trade_accept",{"offer":first})["ok"])
        self.assertFalse(self.a.execute(self.bob,2,"trade_accept",{"offer":second})["ok"])
    def test_forged_commands(self):
        self.assertFalse(self.a.execute(self.alice,1,"grant_reward",{"gold":999999})["ok"])
        self.assertFalse(self.a.execute(self.alice,2,"gm",{})["ok"])
        self.assertFalse(self.a.execute("x"*43,1,"trade_cancel",{})["ok"])
        self.assertFalse(self.a.execute(self.alice,3,"trade_offer",{"recipient":"bob","offered":[],"requested":[],"gold_out":-1,"gold_in":0})["ok"])
    def test_cancel_and_revoke(self):
        offer = self.offer()
        self.assertTrue(self.a.execute(self.alice,2,"trade_cancel",{"offer":offer})["ok"])
        self.assertFalse(self.a.execute(self.bob,1,"trade_accept",{"offer":offer})["ok"])
        self.a.revoke_session(self.alice)
        self.assertFalse(self.a.execute(self.alice,3,"trade_cancel",{"offer":offer})["ok"])

if __name__ == "__main__":
    unittest.main()
