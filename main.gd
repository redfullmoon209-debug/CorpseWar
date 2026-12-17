extends Node3D

var ui: Control
var world: Node3D
var field_map: Node3D
var main_city_ground: Node3D
var main_city_dressing: Node3D
const MAIN_CITY_DRESSING = preload("res://Maps/MainCity/safe_city_dressing.gd")
var legacy_field_fixture := false
const MAIN_CITY = preload("res://Maps/MainCity/main_city_ground.gd")
var training_map: Node3D
var in_training_map := false
var in_obsidian_arena := false
var in_tiger_dungeon := false
var tiger_dungeon: Node3D
var in_leveling_preview := false
var in_japanese_city := false
var leveling_preview: Node3D
var field_environment: Environment
var field_mobs: Array[Node3D] = []
var field_allies: Array[Node3D] = []
var player: Node3D
var camera: Camera3D
var rig: Node3D
var preview: Node3D
var gender := 0
var hair := 1
var hair_color := Color("#211d1b")
var creation_hair_options: OptionButton
var creation_hair_color: ColorPickerButton
const MAX_HAIR_STYLE := 99
var male_hair_catalog: Array[int]=[]
var face := 0
var skin := 0
var stature := 1.0
var character_name := "Survivor"
const PROFILE_PATH := "user://corpsewar_profiles.cfg"
var current_account := "guest"
var local_accounts: Dictionary = {}
var creation_model: Node3D
var profile_camera: Camera3D
var profile_preview_motion: Dictionary={}
var inventory_preview_motion: Dictionary={}
var profile_preview_aspect := 1.0
var creation_name: LineEdit
var creation_status: Label
var creation_confirm: Button
var creation_delete_password: LineEdit
var creation_delete_repeat: LineEdit
var character_profile_id := ""
var delete_failures: Dictionary = {}
# Local prototype migration only. Disable when authenticated server accounts launch.
const ALLOW_LEGACY_CHARACTER_DELETE := true
var creation_last_checked := ""
var hud_control_hint: Label
var male_button: Button
var female_button: Button
var yaw := 0.0
var pitch := 0.45
var distance := 9.0
var active := false
var touches := {}
var move_id := -1
var move_start := Vector2.ZERO
var move_axis := Vector2.ZERO
var pinch := 0.0
var filtered_move_axis := Vector2.ZERO
var camera_render_yaw := 0.0
var camera_render_pitch := 0.45
var camera_render_distance := 9.0
var mouse_move_active := false
var inventory_model: Node3D
var inventory_yaw := 0.0
var inventory_drag_id := -1
var inventory_mouse_drag := false
var bag: Panel
const TRADE_LIMIT := 20
const STACK_MAX := 999
const TRADE_BAG_PAGE_SIZE := 50
const TRADE_BAG_LAST_PAGE := 7
var trade_active := false
var trade_partner_name := "Test ally"
var trade_partner_unit: Node3D
var trade_review := false
var trade_offer: Dictionary = {}
var trade_other_offer: Dictionary = {}
var trade_gold := 0
var trade_other_gold := 0
var trade_ready := [false,false]
var trade_confirmed := [false,false]
var trade_other_items: Dictionary = {0:"Survivor shirt",1:"Revive scroll",2:"Starter sword"}
var trade_other_balance := 100
var trade_notice := ""
var trade_revision := 0
var trade_review_revision := -1
var trade_status_label: Label
var trade_ready_labels: Array[Label] = []
var trade_review_panel: Panel
var bag_grid: GridContainer
var page_label: Label
var page := 0
var selected := -1
var selected_equip := ""
var bag_lang := 0
var bag_tab := 0
var skill_branch := 0
var skill_selected := -1
var skill_slots: Array[int] = [-1,-1,-1,-1,-1,-1,-1,-1]
const SLOT_UNLOCK_SCROLL := "Skill slot unlock scroll"
const SLOT_UNLOCK_TEST_PRICE := 100 # Local test cash only; production price not set.
var paid_skill_slots := 0
var control_immunity: Dictionary = {}
var story_chapter := 0
var story_kills := 0
var progression_guides: Dictionary = {}
var side_level := 0
var side_kills := 0
var side_claimed: Dictionary = {}
const FACTION_UNLOCK_LEVEL := 18
const GUILD_CREATE_LEVEL := 22
var character_faction := ""
var hunt_data: Dictionary = {}
var hunt_bosses: Dictionary = {}
var hunt_clock := 0.0
const HUNT_SCROLL := "Special hunt permit"
const HUNT_KILLS := 20 # Daily hunts and legacy offers retain their original goal.
const SPECIAL_HUNT_KILLS_BY_BAND := [5,10,15,30,40,50,60,75,90,100]
const HUNT_COLORS := ["#eeeeee","#50bc68","#4d9be8","#b47ae4","#ed9c43","#e65353","#e9bd46","#52d4ca","#e479c1","#83849c","#e6c878"]
const DAILY_WEIGHTS := [28,21,16,12,8,6,4,2,1.5,1,0.5]
const SPECIAL_WEIGHTS := [35,25,18,12,7,3]
const ONLINE_REWARDS := ["Attack buff","Defense buff","HP buff","Move speed buff","Attack speed buff","EXP x2 1h"]
# Provisional story milestones; content/rewards can be replaced independently.
const STORY_CHAPTERS := [[10,5,"สัญญาณจากซากเมือง","Signals from the ruins","废墟信号"],[20,10,"เส้นทางเสบียง","Supply route","补给路线"],[35,10,"แนวรบผู้รอดชีวิต","Survivor front","幸存者前线"],[50,15,"เขตกักกัน","Quarantine zone","隔离区"],[70,20,"ต้นตอการระบาด","Outbreak source","疫情源头"],[90,25,"สงครามซากผีดิบ","Corpse War","尸潮战争"]]
var skill_slot_selected := 0
# Temporary offline combat test: all defined attack skills can be assigned.
var combat_mobs: Array[Node3D] = []
var combat_target: Node3D
var locked_player: Node3D
var follow_player: Node3D
var target_panel: Panel
var target_hp_bar: ProgressBar
var target_info: Label
var target_actions: Array[Button] = []
var target_revive_button: Button
var target_scroll_label: Label
var target_shop: ConfirmationDialog
var target_whisper: ConfirmationDialog
var target_friend_names: Array[String] = []
var blocked_names: Array[String] = []
var incoming_friends: Array[String] = []
var outgoing_friends: Array[String] = []
var party_invites: Array[String] = []
var social_selected := ""
var friend_filter := 0
var party_filter := 0
var guild_filter := 0
var party_leader := ""
var party_options := {"loot":0,"exp":0,"invite":false,"requests":true,"map":true}
var local_guild: Dictionary = {}
var social_status := ""
var shop_mode := -1
var shop_session := 0 # 0 physical NPC, 1 VIP, 2 one-use pass, 3 cash only
var shop_cash := false
var shop_job := 0
var shop_part := 0
var shop_catalog_page := 0
var shop_selected := -1
var shop_search := ""
var shop_sub := 0
var forge_mode := 0
var forge_primary := -1
var forge_secondary := -1
var forge_protect := false
var forge_luck := false
var forge_notice := ""
const BLACKSMITH := 9
const CRAFTER := 10
const CITY_NPCS := [0,2,7,9,4,5,CRAFTER]
const ARMOR_LEVELS := [1,26,51,76]
const ARMOR_BASE := [[40,300,80],[58,435,116],[80,600,160],[108,810,216]]
const ARMOR_RARITY := [1.0,1.08,1.16,1.25,1.35]
const ARMOR_SALVAGE := [1,3,8,20,50]
const ARMOR_RARITY_COLORS := ["#dedee2","#36c75c","#a855f7","#ff941f","#ff4040"]
const LEGENDARY_MATERIALS := {"Legendary core":25,"Boss soul fragment":120,"Advanced crystal":80,"Armor salvage T4":200,"Armor protection":1}
const LEGENDARY_FEE := 8000000
const ACCESSORY_PARTS := ["Ring","Necklace","Bracelet"]
const FORGE_TYPES := ["Weapon","Armor","Accessory"]
const WEAPON_STONES := [1,1,1,2,2,2,3,3,3,5,5,8,8,9,10]
const WEAPON_RATE := [100,100,95,90,85,80,75,70,65,60,55,50,40,30,20]
const OTHER_STONES := [1,1,1,2,2,3,3,5,7,10]
const OTHER_RATE := [100,100,95,90,80,70,60,50,40,30]
const CRAFT_RATE := [100,80,55,30]
const CRAFT_FEE := [1,3,6,12]
const POTION_STOCK := [["Attack buff",5000,"DMG",20],["Defense buff",5000,"DEF",20],["HP buff",3000,"HP",20],["MP buff",3000,"MP",20],["Attack speed buff",5000,"ATK_SPEED",10],["Move speed buff",3000,"SPEED",10],["Critical buff",5000,"CRIT_RATE",5],["Cooldown buff",5000,"CDR",10]]
const SHOP_PASS := "Shop access scroll"
const SHOP_IDS := [0,1,6,2,3,7,8]
const CASH_CATEGORIES := [3,2,6,1,7,8]
const ARMOR_PARTS := ["Mask","Shirt","Gloves","Pants","Boots"]
var city_choice := -1
var city_prompt_from_bag := false
var city_route_portal := false
const TRAINING_CITY_PORTAL := Vector3(0,0,-25)
var city_destination := -1
var vip_test := false
var survival: Dictionary = {}
var survival_tab := 0
# Patch 1: growth is food-driven, independent of character level.
const GROWTH_YOUTH := 500
const GROWTH_ADULT := 1500
const GROWTH_FOOD := [
	["อาหารเติบโต ขั้น 1",10,500],
	["อาหารเติบโต ขั้น 2",20,900],
	["อาหารเติบโต ขั้น 3",35,1500],
	["อาหารเติบโต ขั้น 4",60,2500],
	["อาหารเติบโต ขั้น 5",100,4000]
]
var growth_points := 0
var survival_elapsed := 0.0
var riding := false
var death_gold_lost := 0
var mutant_visual: MeshInstance3D
var storage_remote := false
var recent_combat := 0.0
var market_tab := 0
var market_price := 100
var market_qty := 1
var market_hours := 24
var market_listings: Array = []
var market_receipts: Array = []
var market_history: Array = []
const CITY_WARP := "City warp scroll"
const STORAGE_PASS := "Storage access scroll"
const CITY_POS := [Vector3(-10,0,-10),Vector3(-10,0,-10),Vector3(0,0,-10),Vector3(0,0,-10),Vector3(10,0,-10),Vector3(10,0,-4),Vector3(-10,0,-10),Vector3(-5,0,-4),Vector3(0,0,-10),Vector3(-6,0,-10),Vector3(5,0,-10)]

var target_party_names: Array[String] = []
var target_whispers: Array[String] = []
var target_touch_start := {}
var pointer_move_active := false
var pointer_destination := Vector3.ZERO
var pointer_attack_target: Node3D
var target_marker: MeshInstance3D
var mouse_world_press := Vector2.ZERO
var mouse_world_pending := false
var mouse_orbit_active := false
var target_minimap: Panel
var hud_bag_button: Button
var hud_menu_buttons: Array[Button] = []
var hud_menu_toggle: Button
var hud_menu_grid: Control
var hud_menu_expanded := false
var responsive_size := Vector2.ZERO
var profile_layout_root: Control
var layout_portrait := false
# Device settings, not character progress. Separate HUD layouts for each orientation.
const DEVICE_SETTINGS_PATH := "user://corpsewar_device.cfg"
var device_settings := {"master":80,"effects":80,"music":30,"master_on":true,"effects_on":true,"music_on":true,"players":true,"visual_fx":true,"quality":1}
var hud_custom := {"landscape":{},"portrait":{}}
var settings_tab := 0
var hud_editing := false
var hud_edit_group := 0
var hud_edit_key := ""
var hud_edit_snapshot: Dictionary = {}
var hud_edit_touches: Dictionary = {}
var hud_edit_mouse := false
var hud_edit_overlay: Control
var hud_edit_toolbar: Panel
var hud_edit_proxies := {}
var hud_edit_controls := {}
var hud_edit_defaults := {}
var hud_edit_toolbar_bottom := false
var hud_edit_last_distance := 0.0
var hud_edit_last_center := Vector2.ZERO
var game_sfx: AudioStreamPlayer
var game_music: AudioStreamPlayer
var preview_sfx: AudioStreamWAV
var preview_music: AudioStreamWAV

var hud_buff_tiles: Array[Panel] = []
var hud_buff_labels: Array[Label] = []
var target_hp_text: Label
var hud_profile_panel: Panel
var hud_hp_bar: ProgressBar
var hud_mp_bar: ProgressBar
var hud_hp_text: Label
var hud_job_label: Label
var hud_tracker: Panel
var hud_tracker_buttons: Array[Button] = []
var hud_tracker_text: Label
var hud_tracker_tab := 0
var tracker_focus := false
var quest_sections := [true,false,false,false,false]
var quest_tracker_list: VBoxContainer
var quest_tracker_headers: Array[Button] = []
var quest_tracker_rows: Array[Control] = []
var quest_tracker_labels: Array[Label] = []
var quest_tracker_go: Array[Button] = []
var tracker_detail_button: Button
var quest_page_tab := 0
var floating_numbers: Array[Label3D] = []
const FLOATING_NUMBER_LIMIT := 64

var hud_menu_panel: Panel
var hud_menu_content: Control
var hud_menu_kind := -1
var hud_social_tab := 0
var hud_trade_button: Button # Retained null for regression checks; no HUD trade shortcut.
var trade_request_partner: Node3D
var trade_request_seconds := 0.0
var trade_request_incoming := false
var trade_request_result := ""
var trade_request_panel: Panel
var trade_request_label: Label
var trade_request_serial := 0
const TRADE_REQUEST_TIMEOUT := 30.0
var map_zoom_label: Label
var map_zoom_in: Button
var map_zoom_out: Button
var map_zoom_index := 2
const MAP_ZOOM_RANGES := [17.5,25.0,35.0,50.0,70.0]
var target_map_dots: Array[ColorRect] = []
var target_lock_buttons: Array[Button] = []
var target_rng := RandomNumberGenerator.new()
const TARGET_RANGE := 30.0
const SCROLL_REVIVE_RANGE := 15.0
var combat_energy := 100.0
var combat_cooldowns: Dictionary = {}
var basic_cooldown := 0.0
var attack_pose := 0.0
var attack_animation_arm := 0
var attack_pose_span := 0.30
var fist_next_arm := 0
var dash_cooldown := 0.0
var dash_left := 0.0
const PERFECT_DODGE_SECONDS := 0.24
const DASH_COOLDOWN_SECONDS := 7.0
const DASH_LEVELS := [1,15,30,45,60]
const DASH_DISTANCES := [5.0,5.75,6.5,7.25,8.0]
const DASH_SPEED_TIMES := [2.5,2.75,3.0,3.25,3.5]
const DASH_SPEED_PERCENT := 20.0
const DASH_DETAIL_ID := -2
const MAX_CHARACTER_LEVEL := 1000
const LEGACY_STAT_CAP_LEVEL := 400
const ENDGAME_GEAR_POWER := 10.0
const GEAR_QUALITY_BONUS := [1.0,1.5,2.0,2.8,3.8,5.0]
const STAT_SOFT := {"ATK_SPEED":80.0,"CRIT_RATE":50.0,"CRIT_DMG":250.0,"CDR":35.0,"PEN_PCT":40.0,"DAMAGE_REDUCTION":30.0,"BLOCK_RATE":25.0,"RESISTANCE":35.0,"LIFESTEAL":5.0,"REFLECT":5.0,"SPEED":30.0}
const STAT_HARD := {"ATK_SPEED":150.0,"CRIT_RATE":80.0,"CRIT_DMG":350.0,"CDR":60.0,"PEN_PCT":70.0,"DAMAGE_REDUCTION":50.0,"BLOCK_RATE":40.0,"RESISTANCE":60.0,"LIFESTEAL":15.0,"REFLECT":10.0,"SPEED":50.0}
const PVP_GEAR_FACTOR := 0.65
const PVP_STATUS_FACTOR := 0.70
# One-sided advantage only. Survivor and Specialist are neutral.
const PVP_CLASS_COUNTER_BONUS := 0.25
const PVP_CLASS_COUNTERS := {1:2,2:3,3:1}
const COMBAT_TARGET_SECONDS := {"normal":[5,12],"elite":[30,60],"boss":[180,480],"world_boss":[600,1200],"pvp":[20,45]}
const BASIC_DAMAGE_SHARE := [0.75,0.75,0.60,0.20,0.30]
const OPEN_LEVEL_CAP := 100
# Endgame hard caps: beginner, Striker, Ranger, Catalyst, Specialist.
const ENDGAME_ATK_SPEED_CAP := [100.0,100.0,60.0,50.0,50.0]
const ENDGAME_CRIT_RATE_CAP := [40.0,40.0,60.0,30.0,30.0]
const ENDGAME_CRIT_DAMAGE_CAP := [200.0,200.0,300.0,180.0,180.0]
const ENDGAME_CDR_CAP := [20.0,20.0,25.0,40.0,50.0]
# Balance contract: unbuffed starter sword 15 DMG, normal mob 100 HP, 0.65s attack cooldown.
# Seven hits; budget 15s per ordinary kill including movement, target acquisition and avoidance.
# Target hours by band: 0.375, 1, 3, 5, 8, 20, 40, 80, 160, 320, 640 (Lv1->100).
# EXP reward and mob HP never scale to player equipment or damage. No buff, party or AOE bonuses in baseline.
# Lv101-1000 remain locked. Retain the original Lv1-400 EXP curve and extend monotonically.
# Index 0 = Lv.1 -> 2; Lv.1000 has no next level. Post-launch timing is provisional.
const EXP_TABLE := [
	450, 525, 600, 675, 750, 825, 900, 975, 1050, 1655,
	2815, 2865, 2920, 2975, 3025, 3080, 3135, 3185, 3240, 8280,
	11815, 12040, 12265, 12490, 12710, 12935, 13160, 13385, 13610, 38640,
	51840, 54000, 56160, 58320, 79490, 82945, 86400, 89855, 93310, 99360,
	123785, 126135, 128480, 130825, 133175, 135520, 137865, 140215, 142560, 242880,
	292585, 298135, 303680, 309225, 314775, 320320, 325865, 331415, 336960, 574080,
	675200, 688000, 700800, 713600, 726400, 739200, 752000, 764800, 777600, 1324800,
	1530455, 1559465, 1588480, 1617495, 1646505, 1675520, 1704535, 1733545, 1762560, 3002880,
	3421015, 3485865, 3550720, 3615575, 3680425, 3745280, 3810135, 3874985, 3939840, 6712320,
	7562240, 7705600, 7848960, 7992320, 8135680, 8279040, 8422400, 8565760, 8709120, 8907750,
	9110745, 9318105, 9529830, 9745920, 9966375, 10191200, 10420385, 10653940, 10891855, 11134140,
	11380790, 11631805, 11887185, 12146930, 12411040, 12679520, 12952360, 13229570, 13511140, 13797080,
	14087385, 14382055, 14681090, 14984490, 15292255, 15604385, 15920885, 16241745, 16566975, 16896565,
	17230525, 17569395, 17913720, 18264050, 18620930, 18984900, 19355965, 19735215, 20123195, 20519910,
	20926445, 21342800, 21770615, 22208800, 22658990, 23121185, 23596475, 24084865, 24586895, 25103655,
	25635155, 26181930, 26744530, 27323500, 27919385, 28532735, 29164095, 29814005, 30483010, 31171665,
	31880510, 32609545, 33359860, 34132000, 34925970, 35742860, 36582670, 37447035, 38334860, 39247790,
	40185820, 41150045, 42140465, 43157620, 44202605, 45275420, 46376610, 47506720, 48666300, 49855890,
	51076040, 52327295, 53610200, 54925300, 56273140, 57654265, 59068680, 60517470, 62001185, 63519825,
	65074480, 66665150, 68293470, 69958355, 71661435, 73402710, 75183280, 77003135, 78862830, 80763445,
	82704990, 84688005, 86713040, 88780640, 90891345, 93045705, 95244270, 97487575, 99776175, 102110610,
	104491430, 106918635, 109393315, 111916010, 114486730, 117106560, 119775500, 122495190, 125264540, 128085180,
	130957115, 133881440, 136858145, 139887785, 142971445, 146109130, 149301385, 152548750, 155851775, 159211010,
	162626990, 166100270, 169631395, 173220905, 176869350, 180577275, 184344675, 188172650, 192061745, 196011950,
	200024365, 204098990, 208237460, 212438685, 216704295, 221034300, 225429785, 229890755, 234417750, 239011865,
	243673100, 248402000, 253199110, 258064975, 263000145, 268005160, 273080570, 278226915, 283444750, 288734610,
	294097050, 299532065, 305040750, 310623645, 316280750, 322013165, 327820880, 333705540, 339666050, 345704045,
	351819525, 358013590, 364286230, 370637990, 377069970, 383582170, 390175125, 396849390, 403605505, 410444020,
	417365475, 424370425, 431459410, 438632975, 445891665, 453236030, 460666065, 468182865, 475786975, 483478395,
	491258215, 499126435, 507084690, 515131895, 523269685, 531498060, 539818105, 548229825, 556733770, 565331025,
	574021590, 582806015, 591684845, 600658620, 609727890, 618893205, 628155100, 637514130, 646970840, 656525770,
	666179470, 675931940, 685784265, 695737000, 705790140, 715944780, 726200915, 736560180, 747021495, 757586485,
	768255160, 779028600, 789906815, 800890350, 811980290, 823176635, 834479940, 845890740, 857409590, 869037030,
	880773605, 892619865, 904576350, 916643610, 928822190, 941112635, 953514945, 966030215, 978658985, 991401255,
	1004258120, 1017229580, 1030317270, 1043520100, 1056839705, 1070276090, 1083830340, 1097502455, 1111292990, 1125203025,
	1139232565, 1153382155, 1167652345, 1182043675, 1196556690, 1211191945, 1225949970, 1240831325, 1255836550, 1270966190,
	1286220795, 1301600355, 1317105975, 1332738190, 1348497005, 1364383510, 1380397705, 1396541225, 1412812980, 1429214610,
	1445746115, 1462408585, 1479202015, 1496126955, 1513184500, 1530374645, 1547697935, 1565154915, 1582746140, 1600472145,
	1618333480, 1636330690, 1654464325, 1672734920, 1691143035, 1709689205, 1728373430, 1747196805, 1766159880, 1785262645,
	1804506200, 1823890540, 1843417305, 1863085400, 1882896465, 1902850500, 1922948595, 1943190750, 1963577510,
	1984108270, 2004783030, 2025601790, 2046564550, 2067671310, 2088922070, 2110316830, 2131855590, 2153538350, 2175365110,
	2197335870, 2219450630, 2241709390, 2264112150, 2286658910, 2309349670, 2332184430, 2355163190, 2378285950, 2401552710,
	2424963470, 2448518230, 2472216990, 2496059750, 2520046510, 2544177270, 2568452030, 2592870790, 2617433550, 2642140310,
	2666991070, 2691985830, 2717124590, 2742407350, 2767834110, 2793404870, 2819119630, 2844978390, 2870981150, 2897127910,
	2923418670, 2949853430, 2976432190, 3003154950, 3030021710, 3057032470, 3084187230, 3111485990, 3138928750, 3166515510,
	3194246270, 3222121030, 3250139790, 3278302550, 3306609310, 3335060070, 3363654830, 3392393590, 3421276350, 3450303110,
	3479473870, 3508788630, 3538247390, 3567850150, 3597596910, 3627487670, 3657522430, 3687701190, 3718023950, 3748490710,
	3779101470, 3809856230, 3840754990, 3871797750, 3902984510, 3934315270, 3965790030, 3997408790, 4029171550, 4061078310,
	4093129070, 4125323830, 4157662590, 4190145350, 4222772110, 4255542870, 4288457630, 4321516390, 4354719150, 4388065910,
	4421556670, 4455191430, 4488970190, 4522892950, 4556959710, 4591170470, 4625525230, 4660023990, 4694666750, 4729453510,
	4764384270, 4799459030, 4834677790, 4870040550, 4905547310, 4941198070, 4976992830, 5012931590, 5049014350, 5085241110,
	5121611870, 5158126630, 5194785390, 5231588150, 5268534910, 5305625670, 5342860430, 5380239190, 5417761950, 5455428710,
	5493239470, 5531194230, 5569292990, 5607535750, 5645922510, 5684453270, 5723128030, 5761946790, 5800909550, 5840016310,
	5879267070, 5918661830, 5958200590, 5997883350, 6037710110, 6077680870, 6117795630, 6158054390, 6198457150, 6239003910,
	6279694670, 6320529430, 6361508190, 6402630950, 6443897710, 6485308470, 6526863230, 6568561990, 6610404750, 6652391510,
	6694522270, 6736797030, 6779215790, 6821778550, 6864485310, 6907336070, 6950330830, 6993469590, 7036752350, 7080179110,
	7123749870, 7167464630, 7211323390, 7255326150, 7299472910, 7343763670, 7388198430, 7432777190, 7477499950, 7522366710,
	7567377470, 7612532230, 7657830990, 7703273750, 7748860510, 7794591270, 7840466030, 7886484790, 7932647550, 7978954310,
	8025405070, 8071999830, 8118738590, 8165621350, 8212648110, 8259818870, 8307133630, 8354592390, 8402195150, 8449941910,
	8497832670, 8545867430, 8594046190, 8642368950, 8690835710, 8739446470, 8788201230, 8837099990, 8886142750, 8935329510,
	8984660270, 9034135030, 9083753790, 9133516550, 9183423310, 9233474070, 9283668830, 9334007590, 9384490350, 9435117110,
	9485887870, 9536802630, 9587861390, 9639064150, 9690410910, 9741901670, 9793536430, 9845315190, 9897237950, 9949304710,
	10001515470, 10053870230, 10106368990, 10159011750, 10211798510, 10264729270, 10317804030, 10371022790, 10424385550, 10477892310,
	10531543070, 10585337830, 10639276590, 10693359350, 10747586110, 10801956870, 10856471630, 10911130390, 10965933150, 11020879910,
	11075970670, 11131205430, 11186584190, 11242106950, 11297773710, 11353584470, 11409539230, 11465637990, 11521880750, 11578267510,
	11634798270, 11691473030, 11748291790, 11805254550, 11862361310, 11919612070, 11977006830, 12034545590, 12092228350, 12150055110,
	12208025870, 12266140630, 12324399390, 12382802150, 12441348910, 12500039670, 12558874430, 12617853190, 12676975950, 12736242710,
	12795653470, 12855208230, 12914906990, 12974749750, 13034736510, 13094867270, 13155142030, 13215560790, 13276123550, 13336830310,
	13397681070, 13458675830, 13519814590, 13581097350, 13642524110, 13704094870, 13765809630, 13827668390, 13889671150, 13951817910,
	14014108670, 14076543430, 14139122190, 14201844950, 14264711710, 14327722470, 14390877230, 14454175990, 14517618750, 14581205510,
	14644936270, 14708811030, 14772829790, 14836992550, 14901299310, 14965750070, 15030344830, 15095083590, 15159966350, 15224993110,
	15290163870, 15355478630, 15420937390, 15486540150, 15552286910, 15618177670, 15684212430, 15750391190, 15816713950, 15883180710,
	15949791470, 16016546230, 16083444990, 16150487750, 16217674510, 16285005270, 16352480030, 16420098790, 16487861550, 16555768310,
	16623819070, 16692013830, 16760352590, 16828835350, 16897462110, 16966232870, 17035147630, 17104206390, 17173409150, 17242755910,
	17312246670, 17381881430, 17451660190, 17521582950, 17591649710, 17661860470, 17732215230, 17802713990, 17873356750, 17944143510,
	18015074270, 18086149030, 18157367790, 18228730550, 18300237310, 18371888070, 18443682830, 18515621590, 18587704350, 18659931110,
	18732301870, 18804816630, 18877475390, 18950278150, 19023224910, 19096315670, 19169550430, 19242929190, 19316451950, 19390118710,
	19463929470, 19537884230, 19611982990, 19686225750, 19760612510, 19835143270, 19909818030, 19984636790, 20059599550, 20134706310,
	20209957070, 20285351830, 20360890590, 20436573350, 20512400110, 20588370870, 20664485630, 20740744390, 20817147150, 20893693910,
	20970384670, 21047219430, 21124198190, 21201320950, 21278587710, 21355998470, 21433553230, 21511251990, 21589094750, 21667081510,
	21745212270, 21823487030, 21901905790, 21980468550, 22059175310, 22138026070, 22217020830, 22296159590, 22375442350, 22454869110,
	22534439870, 22614154630, 22694013390, 22774016150, 22854162910, 22934453670, 23014888430, 23095467190, 23176189950, 23257056710,
	23338067470, 23419222230, 23500520990, 23581963750, 23663550510, 23745281270, 23827156030, 23909174790, 23991337550, 24073644310,
	24156095070, 24238689830, 24321428590, 24404311350, 24487338110, 24570508870, 24653823630, 24737282390, 24820885150, 24904631910,
	24988522670, 25072557430, 25156736190, 25241058950, 25325525710, 25410136470, 25494891230, 25579789990, 25664832750, 25750019510,
	25835350270, 25920825030, 26006443790, 26092206550, 26178113310, 26264164070, 26350358830, 26436697590, 26523180350, 26609807110,
	26696577870, 26783492630, 26870551390, 26957754150, 27045100910, 27132591670, 27220226430, 27308005190, 27395927950, 27483994710,
	27572205470, 27660560230, 27749058990, 27837701750, 27926488510, 28015419270, 28104494030, 28193712790, 28283075550, 28372582310,
	28462233070, 28552027830, 28641966590, 28732049350, 28822276110, 28912646870, 29003161630, 29093820390, 29184623150, 29275569910,
	29366660670, 29457895430, 29549274190, 29640796950, 29732463710, 29824274470, 29916229230, 30008327990, 30100570750, 30192957510,
	30285488270, 30378163030, 30470981790, 30563944550, 30657051310, 30750302070, 30843696830, 30937235590, 31030918350, 31124745110,
	31218715870, 31312830630, 31407089390, 31501492150, 31596038910, 31690729670, 31785564430, 31880543190, 31975665950, 32070932710,
	32166343470, 32261898230, 32357596990, 32453439750, 32549426510, 32645557270, 32741832030, 32838250790, 32934813550, 33031520310,
	33128371070, 33225365830, 33322504590, 33419787350, 33517214110, 33614784870, 33712499630, 33810358390, 33908361150, 34006507910,
	34104798670, 34203233430, 34301812190, 34400534950, 34499401710, 34598412470, 34697567230, 34796865990, 34896308750, 34995895510,
	35095626270, 35195501030, 35295519790, 35395682550, 35495989310, 35596440070, 35697034830, 35797773590, 35898656350, 35999683110,
	36100853870, 36202168630, 36303627390, 36405230150, 36506976910, 36608867670, 36710902430, 36813081190, 36915403950, 37017870710,
	37120481470, 37223236230, 37326134990, 37429177750, 37532364510, 37635695270, 37739170030, 37842788790, 37946551550, 38050458310,
	38154509070, 38258703830, 38363042590, 38467525350, 38572152110, 38676922870, 38781837630, 38886896390, 38992099150, 39097445910,
	39202936670, 39308571430, 39414350190, 39520272950, 39626339710, 39732550470, 39838905230, 39945403990, 40052046750, 40158833510
]
# Growth rows: beginner, Striker, Ranger, Catalyst, Specialist (STR, STA, INT, DEX, AGI).
# Same base attributes for all classes. Weapon style, reach and skills determine combat output.
const ATTRIBUTE_GROWTH := [[0.55,0.55,0.55,0.35,0.35],[0.85,0.85,0.85,0.55,0.55],[0.85,0.85,0.85,0.55,0.55],[0.85,0.85,0.85,0.55,0.55],[0.85,0.85,0.85,0.55,0.55]]
const CLASS_DPS_FACTOR := [1.0,1.20,1.00,0.78,0.86]
const BRANCH_DPS_FACTOR := [0.80,1.0]
const REFERENCE_ATTACK_INTERVAL := 0.80
const EQUIPMENT_STATS := {"Starter sword":{"ATK":10.0,"slot":"Right weapon"},"Survivor shirt":{"DEF":5.0,"slot":"Shirt"}}
# One inventory item represents a complete two-handed or paired weapon set.
const TEST_WEAPONS := {
	"Test greatsword":{"job":1,"branch":0,"ATK":18.0,"range":3.0,"radius":2.4,"cooldown":0.85,"names":["ดาบใหญ่","Greatsword","巨剑"]},
	"Test dual swords":{"job":1,"branch":1,"ATK":18.0,"range":3.0,"radius":0.0,"cooldown":0.55,"names":["ดาบคู่","Dual swords","双剑"]},
	"Test explosive gun":{"job":2,"branch":0,"ATK":18.0,"range":12.0,"radius":2.2,"cooldown":0.95,"names":["ปืนระเบิด","Explosive gun","爆破枪"]},
	"Test sniper gun":{"job":2,"branch":1,"ATK":18.0,"range":14.0,"radius":0.0,"cooldown":0.95,"names":["สไนเปอร์","Sniper","狙击枪"]},
	"Test chemical weapon":{"job":3,"branch":0,"CHEM_ATK":18.0,"range":7.0,"radius":2.8,"cooldown":0.85,"names":["คทาสนามพลาสมา","Plasma field staff","等离子力场法杖"]},
	"Test dual chemical weapon":{"job":3,"branch":1,"CHEM_ATK":18.0,"range":7.0,"radius":0.0,"cooldown":0.65,"names":["คทาลำแสงโฟกัส","Focus beam staff","聚焦射线法杖"]},
	"Test energy hammer":{"job":4,"branch":0,"ATK":18.0,"range":3.2,"radius":2.4,"cooldown":0.9,"names":["ค้อนพลังงาน","Hammer","能量锤"]},
	"Test mechanical gauntlets":{"job":4,"branch":1,"ATK":18.0,"range":2.7,"radius":0.0,"cooldown":0.45,"names":["หมัดจักรกล","Mechanical fists","机械拳套"]}
}
var test_weapons_claimed := false
const CORE_LEVELS := [1,3,5,7,9,13,15,17,19,20,22,25]
const CORE_MULTIPLIERS := [2.0,2.1,2.2,2.3,2.4,2.5,2.6,2.7,2.8,2.9,3.0,3.25]
const CORE_PATCH_MAX := 9
const CORE_REQUIRED_LEVEL := 35
const CORE_SKILL_ID := -3
const CORE_SKILL_MAX := 25
const CORE_SKILL_MAX_AT_LEVEL := 55
var sp_awarded_level := 1
var core_skill_rank := 0
const CORE_JOB_NAMES := ["Survivor","Striker","Ranger","Catalyst","Specialist"]
const CORE_PRICES := {1:500,3:2500,5:10000}
const CORE_ELITE_CHANCE := 0.01
const CORE_BOSS_CHANCE := 0.02
const CORE_QUEST_KILLS := 10
var core_quest_kills := 0
var core_quest_claimed := false
var core_combo := 0
var core_hud_label: Label
var core_status := ""
var character_job := 0
var character_branch := -1
var quest_preview_job := 0
var quest_preview_branch := -1
var character_level := 1
var character_exp := 0
var exp_bar: ProgressBar
var exp_label: Label
var exp_notice: Label
var exp_notice_time := 0.0
var progression_debug_override := false
var gm_sandbox_mode := false
var dash_speed_remaining := 0.0
var dash_skill_icon: Button
var dash_speed_label: Label
var perfect_dodge_count := 0
var player_statuses: Dictionary = {}
var dash_direction := Vector3.ZERO
var motion_start := Vector3.ZERO
var motion_end := Vector3.ZERO
var motion_elapsed := 0.0
var motion_duration := 0.0
var motion_height := 0.0
var motion_attack: Dictionary = {}
var dash_buttons: Array[Button] = []
var combat_hud: Control
var combat_buttons: Array[Button] = []
var combat_slot_labels: Array[Label] = []
var basic_button: Button
var combat_status: Label
var combat_energy_label: Label
var combat_target_label: Label
var status_time := 0.0
var skill_demo_tween: Tween
var skill_demo_fx: Node3D
var skill_job := 0
const SUPPORT_FIRST := 115
const SUPPORT_COUNT := 13
const SUPPORT_SPECIAL_FIRST := 128
const SUPPORT_TOTAL := 15
const SPECIAL_VALUES := [30,50,75,85,100]
var support_test_level := 20
var support_weapon_path := 0
var support_special_button: Button
var support_weapon_button: Button
var support_special_label: Label
var support_level_button: Button
var support_recipient: Node3D
const SUPPORT_MAX_LEVEL := 10
const SKILL_SCROLLS := ["Skill scroll I","Skill scroll II","Skill scroll III","Skill scroll IV","Skill scroll V"]
const SKILL_SCROLL_PRICES := [3000,15000,50000,120000,250000]
const SUPPORT_TEST_SP := 20
var support_levels: Dictionary = {}
var skill_exp: Dictionary = {}
var skill_exp_items_used: Dictionary = {}
const SKILL_EXP_TABLE := [60,180,450,900,1800,3600,7200,14400,28800]
const SKILL_EXP_ITEM := "Skill EXP manual"
const SKILL_EXP_ITEM_PRICE := 30000
var support_sp := SUPPORT_TEST_SP
const TEST_PP := 20
var skill_pp := TEST_PP
var point_tab := 0 # 0 SP, 1 PP
var support_catalog := false
var support_panel: Panel
var support_toggle: Button
var support_all: Button
var support_buttons: Array[Button] = []
var support_labels: Array[Label] = []
var support_allies: Array[Node3D] = []
var player_buffs: Dictionary = {}
var support_cooldowns: Dictionary = {}
var support_queue: Array[int] = []
var support_cast_timer := 0.0
const REVIVE_CAST_SECONDS := 5.0
var revive_remaining := 0.0
var revive_target: Node3D
var revive_item: Dictionary = {}
var revive_bar: ProgressBar
var revive_label: Label
var combat_health := 100.0
const DEATH_TIMEOUT := 300.0
const REVIVE_SCROLL := "Revive scroll"
var player_dead := false
var death_remaining := 0.0
var death_source := ""
var death_source_type := ""
var death_damage := 0
var auto_revive_scroll := false
var death_overlay: ColorRect
var death_panel: Panel
var gm_button: Button
var gm_panel: Panel
var gm_status: Label
var gm_level_input: SpinBox
var gm_gold_input: SpinBox
var death_chat_panel: Panel
var death_chat_log: RichTextLabel
var death_chat_input: LineEdit
var death_shop_panel: Panel
var death_shop_balance: Label
var death_shop_notice: Label
var death_shop_buy: Button
var death_shop_quantity: SpinBox
const TEST_SCROLL_PRICE := 10
var test_cash := 100
var death_countdown: Label
var death_cause: Label
var death_scroll_button: Button
var death_auto: CheckBox
var death_notice: Label
var mob_tick_accumulator := 0.0
var combat_health_label: Label
var support_status: Label
const SKILL_JOBS := [["เริ่มต้น","Starter","初始"],["Striker","Striker","Striker"],["Ranger","Ranger","Ranger"],["Catalyst","Catalyst","Catalyst"],["Specialist","Specialist","Specialist"]]
# Imported from NexTgenLeo 5defc188aa188ce10d155034966fb36f24aadf17: data/balance.json and data/nextgen_class_design.json.
const SOURCE_CLASS_DESIGN := {"version":1,"progression":{"beginner_until":10,"class_unlock_level":10,"launch_level_cap":100,"planned_level_cap":1000,"require_unequip":true,"manual_stat_allocation":false},"classes":[{"id":"Striker","paths":{"AOE":"greatsword","Single":"dual_swords"}},{"id":"Catalyst","paths":{"AOE":"bottle_lighter","Single":"dual_chemical_bottles"},"single_weapon_provisional":true},{"id":"Ranger","paths":{"AOE":"two_handed_gun","Single":"dual_guns"}},{"id":"Specialist","paths":{"AOE":"energy_hammer","Single":"mechanical_gauntlets"},"support":true}],"branches":{"ids":["DMG","DEF"],"mixed_allocation":true},"sp":{"pve_only":true},"pp":{"pvp_multiplier":1,"pve_weakness_multiplier":0.2,"defense_pvp_only":true},"slots":{"attack_total":7,"attack_free":3,"buffs_separate":true},"ui":{"reference":[960,540],"window":[5,73.5,710,393],"languages":["th","en","zh"],"opacity":0.8,"inventory":{"total":400,"free":200},"skill_split":[40,60],"skill_vertical_split":[80,20]},"implementation_status":"design_contract_only; runtime migration and testing pending"}
const SOURCE_WEAPONS := {"sword":{"name":"ดาบเริ่มต้น","price":80,"sell":20,"stack":1,"kind":"equipment","slot":"weapon","icon":"/","rarity":"Rare","profession":"Red","weapon_type":1,"compatible":[],"tier":1},"spear":{"name":"ทวน","price":80,"sell":20,"stack":1,"kind":"equipment","slot":"weapon","icon":"W","rarity":"Rare","profession":"Red","weapon_type":1,"compatible":[],"tier":1},"dual_sword":{"name":"ดาบคู่ · มือขวา","price":80,"sell":20,"stack":1,"kind":"equipment","slot":"weapon","icon":"W","rarity":"Rare","profession":"Red","weapon_type":2,"compatible":["offhand_blade"],"tier":1},"greatsword":{"name":"ดาบใหญ่","price":80,"sell":20,"stack":1,"kind":"equipment","slot":"weapon","icon":"W","rarity":"Rare","profession":"Red","weapon_type":1,"compatible":[],"tier":1},"dual_pistol":{"name":"ปืนคู่ · มือขวา","price":80,"sell":20,"stack":1,"kind":"equipment","slot":"weapon","icon":"W","rarity":"Rare","profession":"Purple","weapon_type":2,"compatible":["pistol_left"],"tier":1},"offhand_blade":{"name":"ดาบคู่ · มือซ้าย","price":65,"sell":16,"stack":1,"kind":"equipment","slot":"weapon_left","icon":"◁","rarity":"Uncommon","profession":"Red","weapon_type":2,"compatible":[],"tier":1},"bomb_large":{"price":80,"sell":20,"stack":1,"kind":"equipment","icon":"W","rarity":"Rare","name":"ลูกบอลระเบิดใหญ่","slot":"weapon","profession":"Blue","weapon_type":1,"compatible":[],"tier":1},"chemical_orb_pair":{"price":80,"sell":20,"stack":1,"kind":"equipment","icon":"W","rarity":"Rare","name":"ลูกบอลสารเคมี · มือขวา","slot":"weapon","profession":"Blue","weapon_type":2,"compatible":["chemical_orb_left"],"tier":1},"chemical_orb_left":{"price":80,"sell":20,"stack":1,"kind":"equipment","icon":"W","rarity":"Rare","name":"ลูกบอลสารเคมี · มือซ้าย","slot":"weapon_left","profession":"Blue","weapon_type":2,"compatible":[],"tier":1},"grenade_launcher":{"price":80,"sell":20,"stack":1,"kind":"equipment","icon":"W","rarity":"Rare","name":"ปืนยิงระเบิด","slot":"weapon","profession":"Purple","weapon_type":1,"compatible":[],"tier":1},"pistol_left":{"price":80,"sell":20,"stack":1,"kind":"equipment","icon":"W","rarity":"Rare","name":"ปืนคู่ · มือซ้าย","slot":"weapon_left","profession":"Purple","weapon_type":2,"compatible":[],"tier":1},"sniper":{"price":80,"sell":20,"stack":1,"kind":"equipment","icon":"W","rarity":"Rare","name":"ปืนสไนเปอร์","slot":"weapon","profession":"Purple","weapon_type":2,"compatible":["scope"],"tier":1},"crossbow":{"price":80,"sell":20,"stack":1,"kind":"equipment","icon":"W","rarity":"Rare","name":"หน้าไม้","slot":"weapon","profession":"Purple","weapon_type":2,"compatible":["scope"],"tier":1},"scope":{"price":80,"sell":20,"stack":1,"kind":"equipment","icon":"W","rarity":"Rare","name":"สโคป","slot":"weapon_left","profession":"Purple","weapon_type":2,"compatible":[],"tier":1}}
const SOURCE_BASIC_ATTACK := {"name":"Claymore","cost":0,"cooldown":0.65,"range":2.6,"power":1,"radius":0}
const CLASS_WEAPON_NAMES := [[["ดาบเริ่มต้น (Claymore)","Starter sword (Claymore)","初始剑"],["ดาบเริ่มต้น (Claymore)","Starter sword (Claymore)","初始剑"]],[["ดาบใหญ่","Greatsword","巨剑"],["ดาบคู่","Dual swords","双剑"]],[["ปืนระเบิด","Explosive gun","爆破枪"],["สไนเปอร์","Sniper","狙击枪"]],[["คทาสนามพลาสมา","Plasma field staff","等离子力场法杖"],["คทาลำแสงโฟกัส","Focus beam staff","聚焦射线法杖"]],[["ค้อนพลังงาน (ประชิด AOE)","Energy hammer (melee AOE)","近战范围能量锤"],["หมัดจักรกล (ประชิด)","Mechanical fists (melee)","机械近战拳套"]]]
const SKILLS := [{"name":"Crescent","cost":18,"cooldown":4,"range":3,"power":1.8,"radius":4,"id":0,"job":0,"branch":0,"starter":true,"level":1,"role":"aoe","names":["Crescent","Crescent","Crescent"]},{"name":"Pierce","cost":22,"cooldown":6,"range":8,"power":2.2,"radius":0,"id":1,"job":0,"branch":1,"starter":true,"level":1,"role":"target","names":["Pierce","Pierce","Pierce"]},{"name":"Judgment","cost":30,"cooldown":9,"range":6,"power":3,"radius":0,"id":2,"job":0,"branch":1,"starter":true,"level":1,"role":"target","names":["Judgment","Judgment","Judgment"]},{"name":"สายแดง หมู่ · จู่โจม","tier":"initial","role":"aoe","cost":18,"cooldown":4,"range":3,"power":1.8,"radius":2.5,"id":3,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · จู่โจม","Red AoE · Strike","突击"],"center":"self"},{"name":"สายแดง หมู่ · โจมตีหนัก","tier":"initial","role":"aoe","cost":22,"cooldown":6,"range":3,"power":2.2,"radius":3,"id":4,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · โจมตีหนัก","Red AoE · Heavy Attack","重击"],"center":"self","control":"stun"},{"name":"สายแดง หมู่ · ท่าไม้ตาย","tier":"initial","role":"aoe","cost":30,"cooldown":9,"range":3,"power":3,"radius":4,"id":5,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · ท่าไม้ตาย","Red AoE · Finisher","终结技"],"center":"self"},{"name":"พุ่งฟัน","tier":"initial","role":"aoe","cost":15,"cooldown":6,"range":7,"power":1.6,"radius":2,"id":6,"job":1,"branch":0,"starter":false,"level":10,"names":["พุ่งฟัน","Dash Strike","突进斩"],"center":"self","mobility":"charge","landing":1.6,"control":"root"},{"name":"สายแดง หมู่ · กวาดล้าง","tier":"initial","role":"aoe","cost":24,"cooldown":5.5,"range":3,"power":2.05,"radius":3.5,"id":7,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · กวาดล้าง","Red AoE · Sweep","横扫"],"center":"self"},{"name":"สายแดง หมู่ · พิฆาต","tier":"initial","role":"aoe","cost":35,"cooldown":9.5,"range":3,"power":3.5,"radius":4.5,"id":8,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · พิฆาต","Red AoE · Execution","歼灭"],"center":"self"},{"name":"สายแดง หมู่ · ทำลายเกราะ","tier":"initial","role":"aoe","cost":24,"cooldown":7,"range":3,"power":1.85,"radius":2.8,"id":9,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · ทำลายเกราะ","Red AoE · Armor Break","破甲"],"center":"self"},{"name":"สายแดง หมู่ · เสริมโจมตี","tier":"initial","role":"buff_attack","cost":19,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":10,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · เสริมโจมตี","Red AoE · Attack Boost","攻击强化"]},{"name":"สายแดง หมู่ · เสริมความเร็ว","tier":"initial","role":"buff_speed","cost":17,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":11,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · เสริมความเร็ว","Red AoE · Speed Boost","速度强化"]},{"name":"สายแดง หมู่ · เสริมป้องกัน","tier":"initial","role":"buff_defense","cost":19,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":12,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · เสริมป้องกัน","Red AoE · Defense Boost","防御强化"]},{"name":"สายแดง หมู่ · วิชาโจมตี","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":13,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · วิชาโจมตี","Red AoE · Attack Mastery","攻击精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายแดง หมู่ · วิชาป้องกัน","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":14,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · วิชาป้องกัน","Red AoE · Defense Mastery","防御精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายแดง หมู่ · วิชาชีวิต","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":15,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · วิชาชีวิต","Red AoE · Life Mastery","生命精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายแดง หมู่ · วิชาพลังงาน","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":16,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · วิชาพลังงาน","Red AoE · Energy Mastery","能量精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายแดง เดี่ยว · จู่โจม","tier":"initial","role":"target","cost":18,"cooldown":4,"range":3,"power":1.8,"radius":0,"id":17,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · จู่โจม","Red Single · Strike","突击"],"center":"target"},{"name":"สายแดง เดี่ยว · โจมตีหนัก","tier":"initial","role":"target","cost":22,"cooldown":6,"range":3,"power":2.2,"radius":0,"id":18,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · โจมตีหนัก","Red Single · Heavy Attack","重击"],"center":"target","control":"stun"},{"name":"สายแดง เดี่ยว · ท่าไม้ตาย","tier":"initial","role":"target","cost":30,"cooldown":9,"range":3,"power":3,"radius":0,"id":19,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · ท่าไม้ตาย","Red Single · Finisher","终结技"],"center":"target"},{"name":"พุ่งฟัน","tier":"initial","role":"target","cost":15,"cooldown":6,"range":7,"power":1.6,"radius":0,"id":20,"job":1,"branch":1,"starter":false,"level":10,"names":["พุ่งฟัน","Dash Strike","突进斩"],"center":"target","mobility":"charge","landing":1.6,"control":"root"},{"name":"สายแดง เดี่ยว · กวาดล้าง","tier":"initial","role":"target","cost":24,"cooldown":5.5,"range":3,"power":2.05,"radius":0,"id":21,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · กวาดล้าง","Red Single · Sweep","横扫"],"center":"target"},{"name":"สายแดง เดี่ยว · พิฆาต","tier":"initial","role":"target","cost":35,"cooldown":9.5,"range":3,"power":3.5,"radius":0,"id":22,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · พิฆาต","Red Single · Execution","歼灭"],"center":"target"},{"name":"สายแดง เดี่ยว · ทำลายเกราะ","tier":"initial","role":"target","cost":24,"cooldown":7,"range":3,"power":1.85,"radius":0,"id":23,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · ทำลายเกราะ","Red Single · Armor Break","破甲"],"center":"target"},{"name":"สายแดง เดี่ยว · เสริมโจมตี","tier":"initial","role":"buff_attack","cost":19,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":24,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · เสริมโจมตี","Red Single · Attack Boost","攻击强化"]},{"name":"สายแดง เดี่ยว · เสริมความเร็ว","tier":"initial","role":"buff_speed","cost":17,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":25,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · เสริมความเร็ว","Red Single · Speed Boost","速度强化"]},{"name":"สายแดง เดี่ยว · เสริมป้องกัน","tier":"initial","role":"buff_defense","cost":19,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":26,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · เสริมป้องกัน","Red Single · Defense Boost","防御强化"]},{"name":"สายแดง เดี่ยว · วิชาโจมตี","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":27,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · วิชาโจมตี","Red Single · Attack Mastery","攻击精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายแดง เดี่ยว · วิชาป้องกัน","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":28,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · วิชาป้องกัน","Red Single · Defense Mastery","防御精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายแดง เดี่ยว · วิชาชีวิต","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":29,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · วิชาชีวิต","Red Single · Life Mastery","生命精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายแดง เดี่ยว · วิชาพลังงาน","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":30,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · วิชาพลังงาน","Red Single · Energy Mastery","能量精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายม่วง หมู่ · จู่โจม","tier":"initial","role":"aoe","cost":18,"cooldown":4,"range":12,"power":1.8,"radius":2,"id":31,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · จู่โจม","Purple AoE · Strike","突击"],"center":"target"},{"name":"สายม่วง หมู่ · โจมตีหนัก","tier":"initial","role":"aoe","cost":22,"cooldown":6,"range":12,"power":2.2,"radius":3,"id":32,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · โจมตีหนัก","Purple AoE · Heavy Attack","重击"],"center":"target","control":"stun"},{"name":"สายม่วง หมู่ · ท่าไม้ตาย","tier":"initial","role":"aoe","cost":30,"cooldown":9,"range":12,"power":3,"radius":4.5,"id":33,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · ท่าไม้ตาย","Purple AoE · Finisher","终结技"],"center":"target"},{"name":"กระโดดถอยยิง","tier":"initial","role":"aoe","cost":15,"cooldown":6,"range":12,"power":1.6,"radius":1.5,"id":34,"job":2,"branch":0,"starter":false,"level":10,"names":["กระโดดถอยยิง","Retreat Shot","后跃射击"],"center":"target","mobility":"retreat","retreat_distance":4,"control":"root"},{"name":"สายม่วง หมู่ · กวาดล้าง","tier":"initial","role":"aoe","cost":24,"cooldown":5.5,"range":12,"power":2.05,"radius":3.5,"id":35,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · กวาดล้าง","Purple AoE · Sweep","横扫"],"center":"target"},{"name":"สายม่วง หมู่ · พิฆาต","tier":"initial","role":"aoe","cost":35,"cooldown":9.5,"range":12,"power":3.5,"radius":5,"id":36,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · พิฆาต","Purple AoE · Execution","歼灭"],"center":"target"},{"name":"สายม่วง หมู่ · ทำลายเกราะ","tier":"initial","role":"aoe","cost":24,"cooldown":7,"range":12,"power":1.85,"radius":2.5,"id":37,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · ทำลายเกราะ","Purple AoE · Armor Break","破甲"],"center":"target"},{"name":"สายม่วง หมู่ · เสริมโจมตี","tier":"initial","role":"buff_attack","cost":19,"cooldown":15,"range":12,"power":0,"radius":0,"duration":12,"id":38,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · เสริมโจมตี","Purple AoE · Attack Boost","攻击强化"]},{"name":"สายม่วง หมู่ · เสริมความเร็ว","tier":"initial","role":"buff_speed","cost":17,"cooldown":15,"range":12,"power":0,"radius":0,"duration":12,"id":39,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · เสริมความเร็ว","Purple AoE · Speed Boost","速度强化"]},{"name":"สายม่วง หมู่ · เสริมป้องกัน","tier":"initial","role":"buff_defense","cost":19,"cooldown":15,"range":12,"power":0,"radius":0,"duration":12,"id":40,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · เสริมป้องกัน","Purple AoE · Defense Boost","防御强化"]},{"name":"สายม่วง หมู่ · วิชาโจมตี","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":41,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · วิชาโจมตี","Purple AoE · Attack Mastery","攻击精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายม่วง หมู่ · วิชาป้องกัน","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":42,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · วิชาป้องกัน","Purple AoE · Defense Mastery","防御精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายม่วง หมู่ · วิชาชีวิต","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":43,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · วิชาชีวิต","Purple AoE · Life Mastery","生命精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายม่วง หมู่ · วิชาพลังงาน","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":44,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · วิชาพลังงาน","Purple AoE · Energy Mastery","能量精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายม่วง เดี่ยว · จู่โจม","tier":"initial","role":"target","cost":18,"cooldown":4,"range":12,"power":1.8,"radius":0,"id":45,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · จู่โจม","Purple Single · Strike","突击"],"center":"target"},{"name":"สายม่วง เดี่ยว · โจมตีหนัก","tier":"initial","role":"target","cost":22,"cooldown":6,"range":12,"power":2.2,"radius":0,"id":46,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · โจมตีหนัก","Purple Single · Heavy Attack","重击"],"center":"target","control":"stun"},{"name":"สายม่วง เดี่ยว · ท่าไม้ตาย","tier":"initial","role":"target","cost":30,"cooldown":9,"range":12,"power":3,"radius":0,"id":47,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · ท่าไม้ตาย","Purple Single · Finisher","终结技"],"center":"target"},{"name":"กระโดดถอยยิง","tier":"initial","role":"target","cost":15,"cooldown":6,"range":12,"power":1.6,"radius":0,"id":48,"job":2,"branch":1,"starter":false,"level":10,"names":["กระโดดถอยยิง","Retreat Shot","后跃射击"],"center":"target","mobility":"retreat","retreat_distance":4,"control":"root"},{"name":"สายม่วง เดี่ยว · กวาดล้าง","tier":"initial","role":"target","cost":24,"cooldown":5.5,"range":12,"power":2.05,"radius":0,"id":49,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · กวาดล้าง","Purple Single · Sweep","横扫"],"center":"target"},{"name":"สายม่วง เดี่ยว · พิฆาต","tier":"initial","role":"target","cost":35,"cooldown":9.5,"range":12,"power":3.5,"radius":0,"id":50,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · พิฆาต","Purple Single · Execution","歼灭"],"center":"target"},{"name":"สายม่วง เดี่ยว · ทำลายเกราะ","tier":"initial","role":"target","cost":24,"cooldown":7,"range":12,"power":1.85,"radius":0,"id":51,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · ทำลายเกราะ","Purple Single · Armor Break","破甲"],"center":"target"},{"name":"สายม่วง เดี่ยว · เสริมโจมตี","tier":"initial","role":"buff_attack","cost":19,"cooldown":15,"range":12,"power":0,"radius":0,"duration":12,"id":52,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · เสริมโจมตี","Purple Single · Attack Boost","攻击强化"]},{"name":"สายม่วง เดี่ยว · เสริมความเร็ว","tier":"initial","role":"buff_speed","cost":17,"cooldown":15,"range":12,"power":0,"radius":0,"duration":12,"id":53,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · เสริมความเร็ว","Purple Single · Speed Boost","速度强化"]},{"name":"สายม่วง เดี่ยว · เสริมป้องกัน","tier":"initial","role":"buff_defense","cost":19,"cooldown":15,"range":12,"power":0,"radius":0,"duration":12,"id":54,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · เสริมป้องกัน","Purple Single · Defense Boost","防御强化"]},{"name":"สายม่วง เดี่ยว · วิชาโจมตี","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":55,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · วิชาโจมตี","Purple Single · Attack Mastery","攻击精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายม่วง เดี่ยว · วิชาป้องกัน","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":56,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · วิชาป้องกัน","Purple Single · Defense Mastery","防御精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายม่วง เดี่ยว · วิชาชีวิต","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":57,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · วิชาชีวิต","Purple Single · Life Mastery","生命精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายม่วง เดี่ยว · วิชาพลังงาน","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":58,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · วิชาพลังงาน","Purple Single · Energy Mastery","能量精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายน้ำเงิน หมู่ · จู่โจม","tier":"initial","role":"aoe","cost":18,"cooldown":4,"range":7,"power":1.8,"radius":3,"id":59,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · จู่โจม","Blue AoE · Strike","突击"],"center":"target"},{"name":"สายน้ำเงิน หมู่ · โจมตีหนัก","tier":"initial","role":"aoe","cost":22,"cooldown":6,"range":7,"power":2.2,"radius":4,"id":60,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · โจมตีหนัก","Blue AoE · Heavy Attack","重击"],"center":"target","control":"stun"},{"name":"สายน้ำเงิน หมู่ · ท่าไม้ตาย","tier":"initial","role":"aoe","cost":30,"cooldown":9,"range":7,"power":3,"radius":5,"id":61,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · ท่าไม้ตาย","Blue AoE · Finisher","终结技"],"center":"target"},{"name":"กระโดดถอยร่ายเวท","tier":"initial","role":"aoe","cost":15,"cooldown":6,"range":7,"power":1.6,"radius":2.5,"id":62,"job":3,"branch":0,"starter":false,"level":10,"names":["กระโดดถอยร่ายเวท","Retreat Cast","后跃施法"],"center":"target","mobility":"retreat","retreat_distance":4,"control":"root"},{"name":"สายน้ำเงิน หมู่ · กวาดล้าง","tier":"initial","role":"aoe","cost":24,"cooldown":5.5,"range":7,"power":2.05,"radius":4.5,"id":63,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · กวาดล้าง","Blue AoE · Sweep","横扫"],"center":"target"},{"name":"สายน้ำเงิน หมู่ · พิฆาต","tier":"initial","role":"aoe","cost":35,"cooldown":9.5,"range":7,"power":3.5,"radius":5.5,"id":64,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · พิฆาต","Blue AoE · Execution","歼灭"],"center":"target"},{"name":"สายน้ำเงิน หมู่ · ทำลายเกราะ","tier":"initial","role":"aoe","cost":24,"cooldown":7,"range":7,"power":1.85,"radius":3.5,"id":65,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · ทำลายเกราะ","Blue AoE · Armor Break","破甲"],"center":"target"},{"name":"สายน้ำเงิน หมู่ · เสริมโจมตี","tier":"initial","role":"buff_attack","cost":19,"cooldown":15,"range":7,"power":0,"radius":0,"duration":12,"id":66,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · เสริมโจมตี","Blue AoE · Attack Boost","攻击强化"]},{"name":"สายน้ำเงิน หมู่ · เสริมความเร็ว","tier":"initial","role":"buff_speed","cost":17,"cooldown":15,"range":7,"power":0,"radius":0,"duration":12,"id":67,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · เสริมความเร็ว","Blue AoE · Speed Boost","速度强化"]},{"name":"สายน้ำเงิน หมู่ · เสริมป้องกัน","tier":"initial","role":"buff_defense","cost":19,"cooldown":15,"range":7,"power":0,"radius":0,"duration":12,"id":68,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · เสริมป้องกัน","Blue AoE · Defense Boost","防御强化"]},{"name":"สายน้ำเงิน หมู่ · วิชาโจมตี","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":69,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · วิชาโจมตี","Blue AoE · Attack Mastery","攻击精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายน้ำเงิน หมู่ · วิชาป้องกัน","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":70,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · วิชาป้องกัน","Blue AoE · Defense Mastery","防御精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายน้ำเงิน หมู่ · วิชาชีวิต","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":71,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · วิชาชีวิต","Blue AoE · Life Mastery","生命精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายน้ำเงิน หมู่ · วิชาพลังงาน","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":72,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · วิชาพลังงาน","Blue AoE · Energy Mastery","能量精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายน้ำเงิน เดี่ยว · จู่โจม","tier":"initial","role":"target","cost":18,"cooldown":4,"range":7,"power":1.8,"radius":0,"id":73,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · จู่โจม","Blue Single · Strike","突击"],"center":"target"},{"name":"สายน้ำเงิน เดี่ยว · โจมตีหนัก","tier":"initial","role":"target","cost":22,"cooldown":6,"range":7,"power":2.2,"radius":0,"id":74,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · โจมตีหนัก","Blue Single · Heavy Attack","重击"],"center":"target","control":"stun"},{"name":"สายน้ำเงิน เดี่ยว · ท่าไม้ตาย","tier":"initial","role":"target","cost":30,"cooldown":9,"range":7,"power":3,"radius":0,"id":75,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · ท่าไม้ตาย","Blue Single · Finisher","终结技"],"center":"target"},{"name":"กระโดดถอยร่ายเวท","tier":"initial","role":"target","cost":15,"cooldown":6,"range":7,"power":1.6,"radius":0,"id":76,"job":3,"branch":1,"starter":false,"level":10,"names":["กระโดดถอยร่ายเวท","Retreat Cast","后跃施法"],"center":"target","mobility":"retreat","retreat_distance":4,"control":"root"},{"name":"สายน้ำเงิน เดี่ยว · กวาดล้าง","tier":"initial","role":"target","cost":24,"cooldown":5.5,"range":7,"power":2.05,"radius":0,"id":77,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · กวาดล้าง","Blue Single · Sweep","横扫"],"center":"target"},{"name":"สายน้ำเงิน เดี่ยว · พิฆาต","tier":"initial","role":"target","cost":35,"cooldown":9.5,"range":7,"power":3.5,"radius":0,"id":78,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · พิฆาต","Blue Single · Execution","歼灭"],"center":"target"},{"name":"สายน้ำเงิน เดี่ยว · ทำลายเกราะ","tier":"initial","role":"target","cost":24,"cooldown":7,"range":7,"power":1.85,"radius":0,"id":79,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · ทำลายเกราะ","Blue Single · Armor Break","破甲"],"center":"target"},{"name":"สายน้ำเงิน เดี่ยว · เสริมโจมตี","tier":"initial","role":"buff_attack","cost":19,"cooldown":15,"range":7,"power":0,"radius":0,"duration":12,"id":80,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · เสริมโจมตี","Blue Single · Attack Boost","攻击强化"]},{"name":"สายน้ำเงิน เดี่ยว · เสริมความเร็ว","tier":"initial","role":"buff_speed","cost":17,"cooldown":15,"range":7,"power":0,"radius":0,"duration":12,"id":81,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · เสริมความเร็ว","Blue Single · Speed Boost","速度强化"]},{"name":"สายน้ำเงิน เดี่ยว · เสริมป้องกัน","tier":"initial","role":"buff_defense","cost":19,"cooldown":15,"range":7,"power":0,"radius":0,"duration":12,"id":82,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · เสริมป้องกัน","Blue Single · Defense Boost","防御强化"]},{"name":"สายน้ำเงิน เดี่ยว · วิชาโจมตี","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":83,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · วิชาโจมตี","Blue Single · Attack Mastery","攻击精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายน้ำเงิน เดี่ยว · วิชาป้องกัน","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":84,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · วิชาป้องกัน","Blue Single · Defense Mastery","防御精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายน้ำเงิน เดี่ยว · วิชาชีวิต","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":85,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · วิชาชีวิต","Blue Single · Life Mastery","生命精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"สายน้ำเงิน เดี่ยว · วิชาพลังงาน","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":86,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · วิชาพลังงาน","Blue Single · Energy Mastery","能量精通"],"point_type":"PP","effect_scope":"pvp"},{"name":"ค้อนฟาด","tier":"initial","role":"aoe","cost":18,"cooldown":4,"range":3.2,"power":1.8,"radius":3,"id":87,"job":4,"branch":0,"starter":false,"level":10,"names":["ค้อนฟาด","Hammer Strike","重锤打击"],"prototype":true,"center":"self"},{"name":"ค้อนทุบพื้น","tier":"initial","role":"aoe","cost":22,"cooldown":6,"range":3.2,"power":2.2,"radius":3.5,"id":88,"job":4,"branch":0,"starter":false,"level":10,"names":["ค้อนทุบพื้น","Ground Smash","震地重锤"],"prototype":true,"center":"self","control":"stun"},{"name":"คลื่นพลังงาน","tier":"initial","role":"aoe","cost":30,"cooldown":9,"range":3.2,"power":3,"radius":4.5,"id":89,"job":4,"branch":0,"starter":false,"level":10,"names":["คลื่นพลังงาน","Energy Pulse","能量脉冲"],"prototype":true,"center":"self"},{"name":"ค้อนพุ่งกระแทก","tier":"initial","role":"aoe","cost":15,"cooldown":6,"range":7,"power":1.6,"radius":2.5,"id":90,"job":4,"branch":0,"starter":false,"level":10,"names":["ค้อนพุ่งกระแทก","Hammer Rush","重锤突进"],"prototype":true,"center":"self","mobility":"charge","landing":1.6,"control":"root"},{"name":"กวาดค้อน","tier":"initial","role":"aoe","cost":24,"cooldown":5.5,"range":3.2,"power":2.05,"radius":4,"id":91,"job":4,"branch":0,"starter":false,"level":10,"names":["กวาดค้อน","Hammer Sweep","横扫重锤"],"prototype":true,"center":"self"},{"name":"แรงสั่นสะเทือน","tier":"initial","role":"aoe","cost":35,"cooldown":9.5,"range":3.2,"power":3.5,"radius":5,"id":92,"job":4,"branch":0,"starter":false,"level":10,"names":["แรงสั่นสะเทือน","Seismic Impact","地震冲击"],"prototype":true,"center":"self"},{"name":"ค้อนทำลายเกราะ","tier":"initial","role":"aoe","cost":24,"cooldown":7,"range":3.2,"power":1.85,"radius":3,"id":93,"job":4,"branch":0,"starter":false,"level":10,"names":["ค้อนทำลายเกราะ","Armor Breaker","破甲重锤"],"prototype":true,"center":"self"},{"name":"เสริมโจมตีทีม","tier":"initial","role":"buff_attack","cost":19,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":94,"job":4,"branch":0,"starter":false,"level":10,"names":["เสริมโจมตีทีม","Team Attack Boost","团队攻击强化"],"prototype":true},{"name":"เสริมความเร็วทีม","tier":"initial","role":"buff_speed","cost":17,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":95,"job":4,"branch":0,"starter":false,"level":10,"names":["เสริมความเร็วทีม","Team Speed Boost","团队速度强化"],"prototype":true},{"name":"ออร่าป้องกันทีม","tier":"initial","role":"buff_defense","cost":19,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":96,"job":4,"branch":0,"starter":false,"level":10,"names":["ออร่าป้องกันทีม","Team Guard Aura","团队防护光环"],"prototype":true},{"name":"วิชาพลังโจมตี","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":97,"job":4,"branch":0,"starter":false,"level":10,"names":["วิชาพลังโจมตี","Attack Mastery","攻击精通"],"prototype":true,"point_type":"PP","effect_scope":"pvp"},{"name":"วิชาป้องกัน","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":98,"job":4,"branch":0,"starter":false,"level":10,"names":["วิชาป้องกัน","Defense Mastery","防御精通"],"prototype":true,"point_type":"PP","effect_scope":"pvp"},{"name":"วิชาชีวิต","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":99,"job":4,"branch":0,"starter":false,"level":10,"names":["วิชาชีวิต","Life Mastery","生命精通"],"prototype":true,"point_type":"PP","effect_scope":"pvp"},{"name":"วิชาพลังงาน","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":100,"job":4,"branch":0,"starter":false,"level":10,"names":["วิชาพลังงาน","Energy Mastery","能量精通"],"prototype":true,"point_type":"PP","effect_scope":"pvp"},{"name":"หมัดตรง","tier":"initial","role":"target","cost":18,"cooldown":4,"range":2.7,"power":1.8,"radius":0,"id":101,"job":4,"branch":1,"starter":false,"level":10,"names":["หมัดตรง","Straight Punch","直拳"],"prototype":true,"center":"target"},{"name":"หมัดหนัก","tier":"initial","role":"target","cost":22,"cooldown":6,"range":2.7,"power":2.2,"radius":0,"id":102,"job":4,"branch":1,"starter":false,"level":10,"names":["หมัดหนัก","Heavy Fist","重拳"],"prototype":true,"center":"target"},{"name":"หมัดกระโดดถอย","tier":"initial","role":"target","cost":30,"cooldown":20,"range":2.7,"power":2,"radius":0,"id":103,"job":4,"branch":1,"starter":false,"level":10,"names":["หมัดกระโดดถอย","Retreat punch","后跃拳击"],"prototype":true,"center":"target","control":"stun","mobility":"retreat","retreat_distance":8},{"name":"หมัดพุ่ง","tier":"initial","role":"target","cost":15,"cooldown":20,"range":10,"power":2,"radius":0,"id":104,"job":4,"branch":1,"starter":false,"level":10,"names":["หมัดพุ่ง","Rush Punch","突进拳"],"prototype":true,"center":"target","mobility":"charge","landing":1.6,"control":"root"},{"name":"หมัดต่อเนื่อง","tier":"initial","role":"target","cost":24,"cooldown":5.5,"range":2.7,"power":2.05,"radius":0,"id":105,"job":4,"branch":1,"starter":false,"level":10,"names":["หมัดต่อเนื่อง","Fist Combo","连续拳"],"prototype":true,"center":"target"},{"name":"หมัดพิฆาต","tier":"initial","role":"target","cost":35,"cooldown":9.5,"range":2.7,"power":3.5,"radius":0,"id":106,"job":4,"branch":1,"starter":false,"level":10,"names":["หมัดพิฆาต","Finishing Fist","终结拳"],"prototype":true,"center":"target"},{"name":"หมัดทำลายเกราะ","tier":"initial","role":"target","cost":24,"cooldown":7,"range":2.7,"power":1.85,"radius":0,"id":107,"job":4,"branch":1,"starter":false,"level":10,"names":["หมัดทำลายเกราะ","Armor Break Fist","破甲拳"],"prototype":true,"center":"target"},{"name":"เสริมโจมตีทีม","tier":"initial","role":"buff_attack","cost":19,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":108,"job":4,"branch":1,"starter":false,"level":10,"names":["เสริมโจมตีทีม","Team Attack Boost","团队攻击强化"],"prototype":true},{"name":"เสริมความเร็วทีม","tier":"initial","role":"buff_speed","cost":17,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":109,"job":4,"branch":1,"starter":false,"level":10,"names":["เสริมความเร็วทีม","Team Speed Boost","团队速度强化"],"prototype":true},{"name":"ออร่าป้องกันทีม","tier":"initial","role":"buff_defense","cost":19,"cooldown":15,"range":3,"power":0,"radius":0,"duration":12,"id":110,"job":4,"branch":1,"starter":false,"level":10,"names":["ออร่าป้องกันทีม","Team Guard Aura","团队防护光环"],"prototype":true},{"name":"วิชาพลังโจมตี","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":111,"job":4,"branch":1,"starter":false,"level":10,"names":["วิชาพลังโจมตี","Attack Mastery","攻击精通"],"prototype":true,"point_type":"PP","effect_scope":"pvp"},{"name":"วิชาป้องกัน","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":112,"job":4,"branch":1,"starter":false,"level":10,"names":["วิชาป้องกัน","Defense Mastery","防御精通"],"prototype":true,"point_type":"PP","effect_scope":"pvp"},{"name":"วิชาชีวิต","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":113,"job":4,"branch":1,"starter":false,"level":10,"names":["วิชาชีวิต","Life Mastery","生命精通"],"prototype":true,"point_type":"PP","effect_scope":"pvp"},{"name":"วิชาพลังงาน","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":114,"job":4,"branch":1,"starter":false,"level":10,"names":["วิชาพลังงาน","Energy Mastery","能量精通"],"prototype":true,"point_type":"PP","effect_scope":"pvp"},{"id":115,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เสริมพละกำลัง","names":["เสริมพละกำลัง","Strength Boost","力量强化"],"support_key":"STR","amount":4,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":116,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เสริมความอึด","names":["เสริมความอึด","Stamina Boost","耐力强化"],"support_key":"STA","amount":4,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":117,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เสริมสติปัญญา","names":["เสริมสติปัญญา","Intelligence Boost","智力强化"],"support_key":"INT","amount":4,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":118,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เสริมความแม่นยำ","names":["เสริมความแม่นยำ","Dexterity Boost","敏捷精通"],"support_key":"DEX","amount":4,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":119,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เสริมความคล่องตัว","names":["เสริมความคล่องตัว","Agility Boost","灵活强化"],"support_key":"AGI","amount":4,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":120,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เพิ่มพลังชีวิต","names":["เพิ่มพลังชีวิต","Max HP Boost","生命上限强化"],"support_key":"HP","amount":2,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":121,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เพิ่มมานา","names":["เพิ่มมานา","Max MP Boost","法力上限强化"],"support_key":"MP","amount":2,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":122,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เสริมป้องกัน","names":["เสริมป้องกัน","Defense Boost","防御强化"],"support_key":"DEF","amount":2,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":123,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เสริมดาเมจ","names":["เสริมดาเมจ","Damage Boost","伤害强化"],"support_key":"DMG","amount":2,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":124,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เสริมคริติคอลดาเมจ","names":["เสริมคริติคอลดาเมจ","Critical Damage Boost","暴击伤害强化"],"support_key":"CRIT DMG","amount":2,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":125,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"เพิ่มความเร็ววิ่ง","names":["เพิ่มความเร็ววิ่ง","Run Speed Boost","移动速度强化"],"support_key":"SPEED","amount":2,"duration":600,"cost":4,"cooldown":10,"range":15,"radius":15,"power":0,"prototype":true},{"id":126,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"ฟื้นฟู HP และ MP","names":["ฟื้นฟู HP และ MP","Regeneration","生命法力恢复"],"support_key":"REGEN","amount":5,"duration":600,"cost":6,"cooldown":15,"range":15,"radius":15,"power":0,"prototype":true},{"id":127,"job":4,"branch":-1,"starter":false,"tier":"initial","role":"buff_support","level":10,"name":"ชุบชีวิต","names":["ชุบชีวิต","Revive","复活"],"support_key":"REVIVE","amount":2,"duration":0,"cost":25,"cooldown":30,"range":15,"radius":15,"power":0,"prototype":true},{"id":128,"job":4,"branch":0,"starter":false,"tier":"special","role":"buff_support","level":20,"name":"ค้อนทำลายเกราะบอส","names":["ค้อนทำลายเกราะบอส","Boss Armor Break","首领破甲"],"support_key":"BOSS BREAK","amount":30,"duration":20,"cost":10,"cooldown":20,"range":15,"radius":0,"power":0,"prototype":true,"special":true},{"id":129,"job":4,"branch":1,"starter":false,"tier":"special","role":"buff_support","level":20,"name":"ถุงมือเสริมดาเมจ","names":["ถุงมือเสริมดาเมจ","Power Surge","能量增伤"],"support_key":"POWER SURGE","amount":30,"duration":20,"cost":10,"cooldown":20,"range":15,"radius":0,"power":0,"prototype":true,"special":true},{"name":"สายแดง หมู่ · วิชาโจมตี (PvE)","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":130,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · วิชาโจมตี (PvE)","Red AoE · Attack Mastery (PvE)","攻击精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายแดง หมู่ · วิชาป้องกัน (PvE)","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":131,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · วิชาป้องกัน (PvE)","Red AoE · Defense Mastery (PvE)","防御精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายแดง หมู่ · วิชาชีวิต (PvE)","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":132,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · วิชาชีวิต (PvE)","Red AoE · Life Mastery (PvE)","生命精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายแดง หมู่ · วิชาพลังงาน (PvE)","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":133,"job":1,"branch":0,"starter":false,"level":10,"names":["สายแดง หมู่ · วิชาพลังงาน (PvE)","Red AoE · Energy Mastery (PvE)","能量精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายแดง เดี่ยว · วิชาโจมตี (PvE)","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":134,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · วิชาโจมตี (PvE)","Red Single · Attack Mastery (PvE)","攻击精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายแดง เดี่ยว · วิชาป้องกัน (PvE)","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":135,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · วิชาป้องกัน (PvE)","Red Single · Defense Mastery (PvE)","防御精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายแดง เดี่ยว · วิชาชีวิต (PvE)","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":136,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · วิชาชีวิต (PvE)","Red Single · Life Mastery (PvE)","生命精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายแดง เดี่ยว · วิชาพลังงาน (PvE)","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":137,"job":1,"branch":1,"starter":false,"level":10,"names":["สายแดง เดี่ยว · วิชาพลังงาน (PvE)","Red Single · Energy Mastery (PvE)","能量精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายม่วง หมู่ · วิชาโจมตี (PvE)","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":138,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · วิชาโจมตี (PvE)","Purple AoE · Attack Mastery (PvE)","攻击精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายม่วง หมู่ · วิชาป้องกัน (PvE)","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":139,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · วิชาป้องกัน (PvE)","Purple AoE · Defense Mastery (PvE)","防御精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายม่วง หมู่ · วิชาชีวิต (PvE)","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":140,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · วิชาชีวิต (PvE)","Purple AoE · Life Mastery (PvE)","生命精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายม่วง หมู่ · วิชาพลังงาน (PvE)","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":141,"job":2,"branch":0,"starter":false,"level":10,"names":["สายม่วง หมู่ · วิชาพลังงาน (PvE)","Purple AoE · Energy Mastery (PvE)","能量精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายม่วง เดี่ยว · วิชาโจมตี (PvE)","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":142,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · วิชาโจมตี (PvE)","Purple Single · Attack Mastery (PvE)","攻击精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายม่วง เดี่ยว · วิชาป้องกัน (PvE)","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":143,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · วิชาป้องกัน (PvE)","Purple Single · Defense Mastery (PvE)","防御精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายม่วง เดี่ยว · วิชาชีวิต (PvE)","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":144,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · วิชาชีวิต (PvE)","Purple Single · Life Mastery (PvE)","生命精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายม่วง เดี่ยว · วิชาพลังงาน (PvE)","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":12,"power":0,"radius":0,"id":145,"job":2,"branch":1,"starter":false,"level":10,"names":["สายม่วง เดี่ยว · วิชาพลังงาน (PvE)","Purple Single · Energy Mastery (PvE)","能量精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายน้ำเงิน หมู่ · วิชาโจมตี (PvE)","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":146,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · วิชาโจมตี (PvE)","Blue AoE · Attack Mastery (PvE)","攻击精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายน้ำเงิน หมู่ · วิชาป้องกัน (PvE)","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":147,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · วิชาป้องกัน (PvE)","Blue AoE · Defense Mastery (PvE)","防御精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายน้ำเงิน หมู่ · วิชาชีวิต (PvE)","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":148,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · วิชาชีวิต (PvE)","Blue AoE · Life Mastery (PvE)","生命精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายน้ำเงิน หมู่ · วิชาพลังงาน (PvE)","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":149,"job":3,"branch":0,"starter":false,"level":10,"names":["สายน้ำเงิน หมู่ · วิชาพลังงาน (PvE)","Blue AoE · Energy Mastery (PvE)","能量精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายน้ำเงิน เดี่ยว · วิชาโจมตี (PvE)","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":150,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · วิชาโจมตี (PvE)","Blue Single · Attack Mastery (PvE)","攻击精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายน้ำเงิน เดี่ยว · วิชาป้องกัน (PvE)","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":151,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · วิชาป้องกัน (PvE)","Blue Single · Defense Mastery (PvE)","防御精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายน้ำเงิน เดี่ยว · วิชาชีวิต (PvE)","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":152,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · วิชาชีวิต (PvE)","Blue Single · Life Mastery (PvE)","生命精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"สายน้ำเงิน เดี่ยว · วิชาพลังงาน (PvE)","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":7,"power":0,"radius":0,"id":153,"job":3,"branch":1,"starter":false,"level":10,"names":["สายน้ำเงิน เดี่ยว · วิชาพลังงาน (PvE)","Blue Single · Energy Mastery (PvE)","能量精通 (PvE)"],"point_type":"SP","effect_scope":"pve"},{"name":"วิชาพลังโจมตี (PvE)","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":154,"job":4,"branch":0,"starter":false,"level":10,"names":["วิชาพลังโจมตี (PvE)","Attack Mastery (PvE)","攻击精通 (PvE)"],"prototype":true,"point_type":"SP","effect_scope":"pve"},{"name":"วิชาป้องกัน (PvE)","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":155,"job":4,"branch":0,"starter":false,"level":10,"names":["วิชาป้องกัน (PvE)","Defense Mastery (PvE)","防御精通 (PvE)"],"prototype":true,"point_type":"SP","effect_scope":"pve"},{"name":"วิชาชีวิต (PvE)","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":156,"job":4,"branch":0,"starter":false,"level":10,"names":["วิชาชีวิต (PvE)","Life Mastery (PvE)","生命精通 (PvE)"],"prototype":true,"point_type":"SP","effect_scope":"pve"},{"name":"วิชาพลังงาน (PvE)","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":157,"job":4,"branch":0,"starter":false,"level":10,"names":["วิชาพลังงาน (PvE)","Energy Mastery (PvE)","能量精通 (PvE)"],"prototype":true,"point_type":"SP","effect_scope":"pve"},{"name":"วิชาพลังโจมตี (PvE)","tier":"initial","role":"passive_attack","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":158,"job":4,"branch":1,"starter":false,"level":10,"names":["วิชาพลังโจมตี (PvE)","Attack Mastery (PvE)","攻击精通 (PvE)"],"prototype":true,"point_type":"SP","effect_scope":"pve"},{"name":"วิชาป้องกัน (PvE)","tier":"initial","role":"passive_defense","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":159,"job":4,"branch":1,"starter":false,"level":10,"names":["วิชาป้องกัน (PvE)","Defense Mastery (PvE)","防御精通 (PvE)"],"prototype":true,"point_type":"SP","effect_scope":"pve"},{"name":"วิชาชีวิต (PvE)","tier":"initial","role":"passive_hp","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":160,"job":4,"branch":1,"starter":false,"level":10,"names":["วิชาชีวิต (PvE)","Life Mastery (PvE)","生命精通 (PvE)"],"prototype":true,"point_type":"SP","effect_scope":"pve"},{"name":"วิชาพลังงาน (PvE)","tier":"initial","role":"passive_stamina","cost":0,"cooldown":0,"range":3,"power":0,"radius":0,"id":161,"job":4,"branch":1,"starter":false,"level":10,"names":["วิชาพลังงาน (PvE)","Energy Mastery (PvE)","能量精通 (PvE)"],"prototype":true,"point_type":"SP","effect_scope":"pve"}]

var fashion := false
var fashion_equipped := {}
var storage_items := {}
var storage_selected := -1
var storage_page := 0
var gold := 0
var stored_gold := 0
var bag_content: Control
var storage_grid: GridContainer
var bag_status: Label
var bag_labels := {
	"Right weapon":["อาวุธขวา","Right weapon","右手武器"],
	"Left weapon":["อาวุธซ้าย","Left weapon","左手武器"],
	"Mask":["หน้ากาก","Mask","面具"],
	"Cloak":["ผ้าคลุม","Cloak","披风"],
	"Loot robot":["หุ่นเก็บของ","Robot","拾取机器人"],
	"Helmet":["หมวก","Helmet","头盔"],
	"Shirt":["เสื้อ","Shirt","上衣"],
	"Gloves":["ถุงมือ","Gloves","手套"],
	"Pants":["กางเกง","Pants","裤子"],
	"Boots":["รองเท้า","Boots","靴子"],
	"Buff pet":["สัตว์บัฟ","Buff pet","增益宠物"],
	"Mount":["สัตว์ขี่","Mount","坐骑"],
	"Other buff":["บัฟอื่นๆ","Buff","其他增益"],
	"Ring":["แหวน","Ring","戒指"],
	"Necklace":["สร้อย","Necklace","项链"],
	"Bracelet":["กำไล","Bracelet","手镯"],
	"Combat Core":["แกนพลัง","Core","核心"]
}
var bag_items := {0:"Starter sword",1:"Survivor shirt",2:{"item":REVIVE_SCROLL,"count":3,"stackable":true}}
var equipped := {}
var equip_buttons := {}
var stick: ColorRect
var knob: ColorRect
var walk_phase := 0.0
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var model_test_mode := 0
var model_test_root: Node3D
var avatar_skeleton: Skeleton3D
var avatar_anatomical_frame := Quaternion.IDENTITY
var avatar_bones: Dictionary = {}
var avatar_rest: Dictionary = {}
var avatar_clock := 0.0
var avatar_stride := 0.0
var avatar_action_job := 0
var avatar_pose_state := "idle"
const MALE_ANIMATION_FILES := {"idle":"Male_Idle1.fbx","idle2":"Male_Idle2.fbx","idle3":"Male_Idle3.fbx","walk":"Male_Walk.fbx","run":"Male_Run.fbx","backwalk":"Male_Walking Backwards.fbx","dash":"Male_Dash.fbx","death":"Male_Death.fbx","rise":"Male_Revive.fbx","revive":"Male_ReviveAdministering Cpr.fbx","cast":"Male_Cast.fbx","attack":"Male_atkcombat.fbx"}
var uploaded_clips: Dictionary = {}
var uploaded_clip_key := ""
var uploaded_clip_time := 0.0
var uploaded_idle_index := 0
var uploaded_rise_left := 0.0
var uploaded_hip_rest := Vector3.ZERO
var uploaded_hip_index := -1
var model_test_placeholder: Array[Node3D] = []
const MODEL_TEST_PATHS := ["", "modular"]
const MODEL_TEST_NAMES := ["", "Modular character"]
# Staging paths for the next fitted and rigged asset batch; not auto-activated.
const READY_CHARACTER_ROOT := "res://Assets/Characters/Ready/"
const MODULAR_COLORS := ["Starter","Red","Blue","Green","Yellow"]
const MODULAR_TIER_LEVEL := 10
const ARMORY_TIER_NAMES := ["นักรบฝึกหัด","นักรบเหล็ก","นักรบพิทักษ์","นักรบแนวหน้า","นักรบชั้นยอด","นักรบจู่โจม","นักรบราชัน","จอมทัพ","นักรบมหากาพย์","เทพสงคราม"]
const ARMORY_JOB_NAMES_TH := ["","ดาบ","ปืน","เคมี","ซัพ"]
const ARMORY_ICON_LIMIT := 96
var armory_material_cache: Dictionary = {}
var modular_icon_cache: Dictionary = {}
var armor_photo_cache: Dictionary = {}
var armor_photo_queue: Array[String] = []
var armor_photo_waiters: Dictionary = {}
var armor_photo_busy := false
var modular_size_cache: Dictionary = {}
const NEW_MALE_ANIMATION_FILES := {"idle":"Idle.fbx","walk":"Walking.fbx","run":"Running.fbx","attack":"Standing Melee Combo Attack Ver. 3.fbx"}

func _ready():
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var root_theme := Theme.new()
	if ResourceLoader.exists("res://fonts/ui_font.tres"):
		root_theme.default_font = load("res://fonts/ui_font.tres") as Font
	root_theme.default_font_size = 18
	ui.theme = root_theme
	load_device_settings()
	setup_game_audio()
	get_window().size_changed.connect(refresh_responsive_layout)
	refresh_responsive_layout()
	loading("CORPSE WAR", login)

func reset_ui():
	profile_preview_motion.clear()
	inventory_preview_motion.clear()
	hud_editing=false
	hud_edit_overlay=null
	hud_edit_controls.clear()
	hud_edit_defaults.clear()
	hud_edit_proxies.clear()
	hud_edit_touches.clear()
	hud_edit_mouse=false
	profile_layout_root = null
	responsive_size = Vector2.ZERO
	hud_menu_expanded = false
	hud_menu_kind = -1
	hud_tracker_tab = 0
	tracker_focus=false
	quest_sections=[true,false,false,false,false]
	quest_page_tab=0
	quest_tracker_headers.clear()
	quest_tracker_rows.clear()
	quest_tracker_labels.clear()
	quest_tracker_go.clear()
	quest_tracker_list=null
	tracker_detail_button=null
	floating_numbers.clear()
	hud_social_tab = 0
	clear_trade_request()
	cancel_pointer_move()
	mouse_world_pending = false
	mouse_orbit_active = false
	target_touch_start.clear()
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	touches.clear()
	move_id = -1
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	pinch = 0.0

func screen(title: String) -> VBoxContainer:
	reset_ui()
	var bg := ColorRect.new()
	bg.color = Color("#20282c")
	ui.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	bg.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 460
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)
	var label := Label.new()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 36)
	box.add_child(label)
	return box

func button(parent: Node, title: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(90,44)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func loading(title: String, next: Callable):
	var box := screen(title)
	var bar := ProgressBar.new()
	box.add_child(bar)
	var tween := create_tween()
	tween.tween_property(bar,"value",100.0,0.7)
	tween.tween_callback(next)

func login(draft: Variant = null):
	legacy_field_fixture = false
	gm_sandbox_mode = false
	progression_debug_override = false
	var config := ConfigFile.new()
	if config.load(PROFILE_PATH) == OK:
		var stored: Variant = config.get_value("profiles","accounts",{})
		if stored is Dictionary:
			local_accounts = stored
	var box := screen(tr3("CORPSE WAR | เข้าสู่เกม","CORPSE WAR | Login","CORPSE WAR | 登录"))
	var field := LineEdit.new()
	field.placeholder_text = tr3("ไอดีผู้เล่น (ทดสอบ)","Player ID (local test)","玩家ID（本地测试）")
	field.text = str(draft) if draft != null else ("" if current_account=="guest" else current_account)
	field.virtual_keyboard_enabled = true
	box.add_child(field)
	var languages := HBoxContainer.new()
	languages.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(languages)
	for i in range(3):
		var lang_button := button(languages,["TH","EN","CN"][i],func():
			bag_lang = i
			login(field.text)
		)
		lang_button.disabled = bag_lang == i
	button(box,tr3("เข้าสู่เกม / ผู้เยี่ยมชม","Login / Guest","登录 / 游客"),func():
		current_account = field.text.strip_edges().to_lower()
		if current_account.is_empty():
			current_account = "guest"
		character_selection()
	)
	var gm_entry := button(box,tr3("เข้าโหมด GM (ทดสอบ)","Enter GM Sandbox (test)","进入GM测试模式"),enter_gm_sandbox)
	button(box,tr3("GM สนามทดสอบเดิม","GM legacy test field","GM旧测试场"),func():
		legacy_field_fixture = true
		enter_gm_sandbox()
	)
	gm_entry.custom_minimum_size.y = 58
	gm_entry.add_theme_stylebox_override("normal",flat(Color("#875e36")))
	var sandbox_note := Label.new()
	sandbox_note.text = tr3("โหมด GM แยกจากตัวละครปกติ · ไม่บันทึกความคืบหน้า","GM sandbox · separate, unsaved session","GM沙盒 · 独立且不保存进度")
	sandbox_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sandbox_note.add_theme_font_size_override("font_size",14)
	box.add_child(sandbox_note)
	var note := Label.new()
	note.text = tr3("ระบบโปรไฟล์ทดสอบในเครื่องเท่านั้น","Local profile test only","仅本地资料测试")
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)

func prepare_gm_sandbox():
	load_character({"name":"GM Test","level":1,"exp":0,"job":0,"gender":0,"gold":0})
	gm_sandbox_mode = true
	progression_debug_override = true
	hair = 0 # GM male starts bald; keep all hairstyle assets.

func enter_gm_sandbox():
	if active:
		return
	prepare_gm_sandbox()
	loading(tr3("กำลังเข้าโหมด GM","Entering GM sandbox","进入GM沙盒"),gameplay)

func account_characters() -> Array:
	var records: Array = local_accounts.get(current_account,[])
	return records

func profile_screen(title: String) -> Control:
	reset_ui()
	var bg := ColorRect.new()
	bg.color = Color("#20282c")
	ui.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	profile_layout_root = Control.new()
	profile_layout_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(bg,profile_layout_root,Vector2.ZERO,Vector2(1280,720))
	var heading := label_at(profile_layout_root,title,Vector2(35,24),Vector2(1210,52))
	heading.add_theme_color_override("font_color",Color.WHITE)
	heading.add_theme_font_size_override("font_size",32)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fit_centered(profile_layout_root,Vector2(1280,720),get_viewport().get_visible_rect().size)
	return profile_layout_root

func profile_languages(parent: Control, redraw: Callable):
	for i in range(3):
		var b := fixed_button(parent,["TH","EN","CN"][i],Vector2(1010+i*70,30),Vector2(64,42),func():
			bag_lang = i
			redraw.call()
		)
		b.disabled = bag_lang == i

func profile_text(parent: Control, text: String, pos: Vector2, extent: Vector2) -> Label:
	var l := label_at(parent,text,pos,extent)
	l.add_theme_color_override("font_color",Color("#e9edef"))
	l.add_theme_font_size_override("font_size",20)
	return l

func profile_button(parent: Control, text: String, pos: Vector2, extent: Vector2, tint: Color, action: Callable) -> Button:
	var b := fixed_button(parent,text,pos,extent,action)
	b.add_theme_font_size_override("font_size",24)
	b.add_theme_stylebox_override("normal",flat(tint))
	b.add_theme_stylebox_override("hover",flat(tint.lightened(0.13)))
	b.add_theme_stylebox_override("pressed",flat(tint.darkened(0.2)))
	b.add_theme_color_override("font_color",Color("#161a1c") if tint.get_luminance()>0.42 else Color.WHITE)
	return b

func profile_preview(parent: Control, pos: Vector2, extent: Vector2):
	var container := SubViewportContainer.new()
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(parent,container,pos,extent)
	var vp := SubViewport.new()
	vp.size = Vector2i(extent)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	container.add_child(vp)
	var stage := Node3D.new()
	vp.add_child(stage)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 0.85
	env.environment = e
	stage.add_child(env)
	var light := DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees = Vector3(-40,-30,0)
	light.light_energy = 0.9
	creation_model = Node3D.new()
	stage.add_child(creation_model)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.current = true
	profile_camera=cam
	profile_preview_aspect=extent.x/maxf(1.0,extent.y)
	refresh_profile_preview()

func refresh_profile_preview():
	profile_preview_motion.clear()
	if not is_instance_valid(creation_model):
		return
	for child in creation_model.get_children():
		creation_model.remove_child(child)
		child.queue_free()
	creation_model.scale=Vector3.ONE*stature
	if attach_character_asset(creation_model,MODEL_TEST_PATHS[1])!=null:
		fit_profile_camera()
		profile_preview_motion=bind_preview_motion(creation_model)
		return
	human(creation_model,false)
	fit_profile_camera()
	profile_preview_motion=bind_preview_motion(creation_model)

# Independent animation state for each displayed model. The live actor is never modified.
func bind_preview_motion(model: Node3D) -> Dictionary:
	var rig: Skeleton3D
	for child in model.find_children("*","Skeleton3D",true,false):
		rig=child as Skeleton3D
		break
	if not is_instance_valid(rig):
		return {"model":model,"clock":0.0,"base_scale":model.scale}
	var bones: Dictionary={}
	var rest: Dictionary={}
	var global_rest: Dictionary={}
	for i in range(rig.get_bone_count()):
		bones[animation_bone_key(str(rig.get_bone_name(i)))]=i
		rest[i]=rig.get_bone_pose_rotation(i)
		global_rest[i]=rig.get_bone_global_rest(i).basis.orthonormalized().get_rotation_quaternion()
	var keys: Array[String]=[]
	for key in ["idle"]:
		var data := read_uploaded_clip(key)
		if data.is_empty():
			continue
		var matches := 0
		for bone_name in bones:
			if data["tracks"].has(bone_name):
				matches+=1
		if matches>=12:
			keys.append(key)
	var state := {"model":model,"rig":rig,"bones":bones,"rest":rest,"global_rest":global_rest,"anatomical_frame":anatomical_frame(rig),"keys":keys,"key":"","time":0.0,"action":false}
	pick_preview_idle(state)
	update_preview_motion(state,0.0,true)
	return state

func pick_preview_idle(state: Dictionary):
	var choices: Array=state.get("keys",[]).duplicate()
	if choices.size()>1:
		choices.erase(state.get("key",""))
	if choices.is_empty():
		return
	state["key"]=choices[randi_range(0,choices.size()-1)]
	state["time"]=0.0
	state["action"]=false

func preview_action(state: Dictionary,key: String) -> bool:
	if not state.has("rig") or not is_instance_valid(state["rig"]):
		return false
	var data := read_uploaded_clip(key)
	if data.is_empty():
		return false
	var matches := 0
	for bone_name in state["bones"]:
		if data["tracks"].has(bone_name):
			matches+=1
	if matches<12:
		return false
	state["key"]=key
	state["time"]=0.0
	state["action"]=true
	return true

func update_preview_motion(state: Dictionary, delta: float, instant: bool=false):
	if state.is_empty():
		return
	var model: Node3D=state.get("model")
	if not is_instance_valid(model) or not model.is_inside_tree():
		return
	var rig: Skeleton3D=state.get("rig")
	if not is_instance_valid(rig):
		# Female placeholder has no uploaded rig: subtle idle only.
		state["clock"]=float(state.get("clock",0.0))+delta
		var base: Vector3=state.get("base_scale",Vector3.ONE)
		model.scale=base*Vector3(1,1.0+sin(float(state["clock"])*2.0)*0.006,1)
		return
	var key := str(state.get("key",""))
	if key.is_empty():
		return
	var data := read_uploaded_clip(key)
	if data.is_empty():
		return
	var clip: Animation=data["clip"]
	state["time"]=float(state["time"])+delta
	if float(state["time"])>=maxf(0.01,clip.length):
		pick_preview_idle(state)
		data=read_uploaded_clip(str(state["key"]))
		if data.is_empty():
			return
		clip=data["clip"]
	var time := minf(float(state["time"]),clip.length)
	var blend := 1.0 if instant else clampf(delta*12.0,0.0,1.0)
	var tracks: Dictionary=data["tracks"]
	for name_value in state["bones"]:
		var bone := int(state["bones"][name_value])
		var goal: Quaternion=state["rest"][bone]
		if tracks.has(name_value):
			var info: Dictionary=tracks[name_value]
			var source_rest: Quaternion=info["rest"]
			var source_global: Quaternion=info["global"]
			var target_global: Quaternion=state["global_rest"][bone]
			var frame: Quaternion=state["anatomical_frame"]
			var source_frame: Quaternion=data["anatomical_frame"]
			var axes := target_global.inverse()*frame*source_frame.inverse()*source_global
			var sample := clip.rotation_track_interpolate(int(info["track"]),time)
			goal=(goal*axes*(source_rest.inverse()*sample)*axes.inverse()).normalized()
		var previous := rig.get_bone_pose_rotation(bone)
		rig.set_bone_pose_rotation(bone,previous.slerp(goal,blend))
	# No root motion in UI previews; keep the model centered.
	rig.force_update_all_bone_transforms()
	if state.has("combat_pose"):
		state.combat_pose.apply(delta)

func fit_profile_camera():
	if not is_instance_valid(profile_camera):
		return
	var bounds := character_visual_bounds(creation_model)
	if bounds.size.y<0.001:
		bounds=AABB(Vector3(-0.8,0,-0.4),Vector3(1.6,2.1,0.8))
	var center := bounds.get_center()*stature
	profile_camera.position=center+Vector3(0,0,5)
	profile_camera.look_at(center)
	profile_camera.size=maxf(bounds.size.y*stature, bounds.size.x*stature/maxf(0.1,profile_preview_aspect))*1.30

func load_character(record: Dictionary):
	growth_points = clampi(int(record.get("growth_points",0)),0,GROWTH_ADULT)
	character_level = clampi(int(record.get("level",1)),1,OPEN_LEVEL_CAP)
	character_job = clampi(int(record.get("job",0)),0,4) if character_level>=10 else 0
	character_branch=clampi(int(record.get("branch",-1)),-1,1) if character_job>0 else -1
	quest_preview_job=0
	quest_preview_branch=-1
	character_exp = clampi(int(record.get("exp",0)),0,maxi(0,required_exp(character_level)-1)) if character_level<OPEN_LEVEL_CAP else 0
	progression_debug_override = false
	paid_skill_slots = clampi(int(record.get("paid_skill_slots",0)),0,3)
	skill_slots.fill(-1)
	var saved_slots: Array = record.get("skill_slots",[])
	for i in range(mini(saved_slots.size(),8)):
		skill_slots[i] = int(saved_slots[i])
	skill_slot_selected = 0
	story_chapter = clampi(int(record.get("story_chapter",0)),0,STORY_CHAPTERS.size())
	story_kills = clampi(int(record.get("story_kills",0)),0,int(STORY_CHAPTERS[story_chapter][1]) if story_chapter<STORY_CHAPTERS.size() else 0)
	progression_guides=record.get("progression_guides",{}).duplicate(true)
	side_claimed=record.get("side_claimed",{}).duplicate(true)
	side_level=clampi(int(record.get("side_level",0)),0,character_level)
	side_kills=clampi(int(record.get("side_kills",0)),0,side_goal(side_level)) if side_level>0 else 0
	if side_claimed.has(str(side_level)):
		side_level=0
		side_kills=0
	hunt_data=record.get("hunt_data",{}).duplicate(true)
	character_faction = str(record.get("faction",""))
	if not character_faction in ["Eden","Hades"]:
		character_faction=""
	character_name = str(record.get("name","Survivor"))
	character_profile_id = str(record.get("profile_id",""))
	gender = clampi(int(record.get("gender",0)),0,1)
	hair = validated_hair_style(int(record.get("hair",1)),gender)
	hair_color=Color.from_string(str(record.get("hair_color","#211d1b")),Color("#211d1b"))
	hair_color.a=1.0
	face = clampi(int(record.get("face",0)),0,2)
	skin = clampi(int(record.get("skin",0)),0,2)
	stature = clampf(float(record.get("height",1.0)),0.85,1.15)
	bag_items = record.get("bag",{0:"Starter sword",1:"Survivor shirt",2:{"item":REVIVE_SCROLL,"count":3,"stackable":true}}).duplicate(true)
	equipped = record.get("equipment",{}).duplicate(true)
	fashion_equipped = record.get("fashion_equipment",{}).duplicate(true)
	storage_items = record.get("storage",{}).duplicate(true)
	gold = maxi(0,int(record.get("gold",0)))
	stored_gold = maxi(0,int(record.get("stored_gold",0)))
	core_quest_kills = clampi(int(record.get("core_quest_kills",0)),0,CORE_QUEST_KILLS)
	core_quest_claimed = bool(record.get("core_quest_claimed",false))
	test_weapons_claimed = bool(record.get("test_weapons_claimed",false))
	core_combo = 0
	core_status = ""
	target_friend_names.assign(record.get("friends",[]))
	blocked_names.assign(record.get("blocked",[]))
	incoming_friends.assign(record.get("incoming_friends",[]))
	outgoing_friends.assign(record.get("outgoing_friends",[]))
	local_guild = record.get("guild",{}).duplicate(true)
	market_listings = record.get("market_listings",[]).duplicate(true)
	market_receipts = record.get("market_receipts",[]).duplicate(true)
	market_history = record.get("market_history",[]).duplicate(true)
	vip_test=false
	survival=record.get("survival",{}).duplicate(true)
	test_cash=int(record.get("test_cash",100))
	riding=false
	storage_remote=false

func character_selection(index: int = -1):
	var bg := profile_screen(tr3("เลือกตัวละคร","Character Selection","选择角色"))
	var records := account_characters()
	profile_text(bg,"ID: "+current_account,Vector2(36,82),Vector2(520,32))
	if not records.is_empty():
		index = clampi(index if index>=0 else records.size()-1,0,records.size()-1)
		var record: Dictionary = records[index]
		load_character(record)
		profile_preview(bg,Vector2(410,95),Vector2(440,535))
		profile_text(bg,character_name+"  |  Lv."+str(character_level),Vector2(870,150),Vector2(370,45))
	else:
		profile_text(bg,tr3("ยังไม่มีตัวละคร","No characters yet","尚无角色"),Vector2(460,300),Vector2(420,50))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	at(bg,scroll,Vector2(35,130),Vector2(350,420))
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",8)
	scroll.add_child(list)
	for i in range(records.size()):
		var record: Dictionary = records[i]
		var entry := button(list,str(record.get("name",""))+"  |  Lv."+str(record.get("level",1)),func(): character_selection(i))
		entry.custom_minimum_size = Vector2(320,62)
		entry.add_theme_font_size_override("font_size",22)
		if i == index:
			entry.add_theme_stylebox_override("normal",flat(Color("#637b64")))
	profile_button(bg,tr3("สร้างตัวละครใหม่","Create character","创建角色"),Vector2(35,570),Vector2(350,62),Color("#d3cbbb"),begin_creation)
	var enter := profile_button(bg,tr3("เข้าเกม","Enter world","进入游戏"),Vector2(870,570),Vector2(350,62),Color("#ffc629"),func(): loading("Entering world",gameplay))
	enter.disabled = records.is_empty()
	var delete_button := profile_button(bg,tr3("ลบตัวละคร","Delete character","删除角色"),Vector2(870,495),Vector2(350,56),Color("#a83a40"),func(): request_character_delete(index))
	delete_button.disabled = records.is_empty()
	profile_button(bg,tr3("กลับ","Back","返回"),Vector2(35,645),Vector2(160,45),Color("#49545b"),login)
	profile_languages(bg,func(): character_selection(index))

func begin_creation():
	gender = 0
	hair = 1
	hair_color=Color("#211d1b")
	face = 0
	skin = 0
	stature = 1.0
	customize()

func select_gender(value: int):
	if gender!=value:
		hair=1
	gender = value
	male_button.text = ("✓ " if gender==0 else "")+tr3("ชาย","Male","男性")
	female_button.text = ("✓ " if gender==1 else "")+tr3("หญิง","Female","女性")
	refresh_hair_options()
	refresh_profile_preview()

func male_hair_path(style: int) -> String:
	return modular_path(0,"Hair","Hair_%02d"%style)

func available_hair_styles(sex: int) -> Array[int]:
	var styles: Array[int]=[]
	for style in range(1,MAX_HAIR_STYLE+1):
		if ResourceLoader.exists(modular_path(sex,"Hair","Hair_%02d"%style)):
			styles.append(style)
	return styles

func validated_hair_style(style: int, sex: int) -> int:
	var styles := available_hair_styles(sex)
	if style in styles:
		return style
	return styles[0] if not styles.is_empty() else 1

func refresh_hair_options():
	if not is_instance_valid(creation_hair_options):
		return
	creation_hair_options.clear()
	var styles := available_hair_styles(gender)
	hair=validated_hair_style(hair,gender)
	for style in styles:
		creation_hair_options.add_item(tr3("ทรงผม ","Hair style ","发型 ")+str(style),style)
	var selected := creation_hair_options.get_item_index(hair)
	if selected>=0:
		creation_hair_options.select(selected)
	creation_hair_options.disabled=styles.is_empty()

func set_creation_hair_color(value: Color):
	hair_color=Color(value.r,value.g,value.b,1.0)
	if is_instance_valid(creation_model):
		tint_character_hair(creation_model,hair_color)
	else:
		refresh_profile_preview()

func customize(draft: String = ""):
	var bg := profile_screen(tr3("สร้างตัวละคร","Character Creation","创建角色"))
	male_button = profile_button(bg,tr3("ชาย","Male","男性"),Vector2(65,128),Vector2(265,86),Color("#eb2027"),func(): select_gender(0))
	female_button = profile_button(bg,tr3("หญิง","Female","女性"),Vector2(65,268),Vector2(265,86),Color("#ffa9c7"),func(): select_gender(1))
	profile_preview(bg,Vector2(345,95),Vector2(480,535))
	profile_text(bg,tr3("ชื่อตัวละคร","Character name","角色名称"),Vector2(850,110),Vector2(365,30))
	creation_name = LineEdit.new()
	creation_name.placeholder_text = tr3("ตั้งชื่อ","Enter name","输入名称")
	creation_name.add_theme_font_size_override("font_size",24)
	creation_name.max_length = 20
	creation_name.virtual_keyboard_enabled = true
	creation_name.text = draft
	at(bg,creation_name,Vector2(850,147),Vector2(365,54))
	creation_status = profile_text(bg,"",Vector2(850,202),Vector2(365,38))
	creation_status.add_theme_font_size_override("font_size",19)
	creation_name.text_changed.connect(func(_value): validate_creation_name())
	var labels := [tr3("ทรงผม","Hair","发型"),tr3("หน้าตา","Face","脸型"),tr3("สีผิว","Skin","肤色")]
	for i in range(3):
		profile_text(bg,labels[i],Vector2(850,254+i*63),Vector2(138,48))
		var choices := OptionButton.new()
		choices.add_theme_font_size_override("font_size",20)
		if i==0:
			creation_hair_options=choices
			refresh_hair_options()
		else:
			for j in range(3):
				choices.add_item(labels[i]+" "+str(j+1))
			choices.select([hair,face,skin][i])
		at(bg,choices,Vector2(990,254+i*63),Vector2(225,48))
		choices.item_selected.connect(func(v): change_appearance(i,choices.get_item_id(v) if i==0 else v))
	profile_text(bg,tr3("สีผม","Hair color","发色"),Vector2(850,506),Vector2(138,48))
	creation_hair_color=ColorPickerButton.new()
	creation_hair_color.color=hair_color
	creation_hair_color.edit_alpha=false
	at(bg,creation_hair_color,Vector2(990,506),Vector2(225,48))
	creation_hair_color.color_changed.connect(set_creation_hair_color)
	profile_text(bg,tr3("ความสูง","Height","身高"),Vector2(850,450),Vector2(138,48))
	var height := HSlider.new()
	height.min_value = 0.85
	height.max_value = 1.15
	height.step = 0.01
	height.value = stature
	at(bg,height,Vector2(990,450),Vector2(225,48))
	height.value_changed.connect(func(v):
		stature = v
		refresh_profile_preview()
	)
	profile_text(bg,tr3("รหัสลบตัวละคร (6–64 ตัว)","Deletion password (6–64)","删除密码（6–64位）"),Vector2(65,366),Vector2(265,28))
	creation_delete_password = LineEdit.new()
	creation_delete_password.secret = true
	creation_delete_password.max_length = 64
	creation_delete_password.placeholder_text = tr3("ตั้งรหัสลบ แยกจากรหัสไอดี","Set separate deletion password","设置独立删除密码")
	at(bg,creation_delete_password,Vector2(65,402),Vector2(265,46))
	creation_delete_repeat = LineEdit.new()
	creation_delete_repeat.secret = true
	creation_delete_repeat.max_length = 64
	creation_delete_repeat.placeholder_text = tr3("ยืนยันรหัสลบอีกครั้ง","Repeat deletion password","再次输入删除密码")
	at(bg,creation_delete_repeat,Vector2(65,458),Vector2(265,46))
	creation_confirm = profile_button(bg,tr3("สร้างตัวละคร","Create character","创建角色"),Vector2(850,570),Vector2(365,65),Color("#ffc629"),confirm_creation)
	creation_name.text_submitted.connect(func(_value):
		creation_name.release_focus()
		validate_creation_name()
	)
	profile_languages(bg,func(): customize(creation_name.text))
	profile_button(bg,tr3("กลับ","Back","返回"),Vector2(65,570),Vector2(265,65),Color("#49545b"),character_selection)
	select_gender(gender)
	validate_creation_name()

func change_appearance(kind: int, value: int):
	match kind:
		0: hair = validated_hair_style(value,gender)
		1: face = value
		2: skin = value
	refresh_profile_preview()

func name_available(candidate: String) -> bool:
	var normalized := candidate.strip_edges().to_lower()
	for account in local_accounts.values():
		if account is Array:
			for record in account:
				if record is Dictionary and str(record.get("name","")).strip_edges().to_lower()==normalized:
					return false
	return true

func validate_creation_name() -> bool:
	var candidate := creation_name.text.strip_edges()
	creation_last_checked = creation_name.text
	var valid := candidate.length()>=2 and candidate.length()<=20
	if not valid:
		creation_status.text = tr3("กรอกชื่อ 2–20 ตัวอักษร","Enter 2–20 characters","请输入2–20个字符")
		creation_status.add_theme_color_override("font_color",Color("#e8e8e8"))
	elif not name_available(candidate):
		valid = false
		creation_status.text = tr3("ชื่อนี้ซ้ำ กรุณาใช้ชื่ออื่น","Name already taken","名称已被使用")
		creation_status.add_theme_color_override("font_color",Color("#ff6666"))
	else:
		creation_status.text = tr3("ใช้ชื่อนี้ได้","Name available","名称可用")
		creation_status.add_theme_color_override("font_color",Color("#66e68b"))
	creation_confirm.disabled = false
	return valid

func confirm_creation():
	creation_name.release_focus()
	if not validate_creation_name():
		return
	var password := creation_delete_password.text
	if password.length()<6 or password.length()>64 or password!=creation_delete_repeat.text:
		creation_status.text=tr3("รหัสลบ 6–64 ตัวและต้องตรงกัน","Deletion passwords must match (6–64)","删除密码须一致（6–64位）")
		creation_status.add_theme_color_override("font_color",Color("#ff6666"))
		return
	var salt := Crypto.new().generate_random_bytes(32).hex_encode()
	if salt.length()!=64:
		creation_status.text=tr3("สร้างรหัสลบไม่สำเร็จ","Could not secure deletion password","无法设置删除密码")
		return
	var records := account_characters().duplicate()
	records.append({"name":creation_name.text.strip_edges(),"gender":gender,"hair":hair,"hair_color":hair_color.to_html(false),"face":face,"skin":skin,"height":stature,"level":1,"exp":0,"job":0,"profile_id":salt,"delete_salt":salt,"delete_hash":character_delete_hash(password,salt)})
	var next_accounts := local_accounts.duplicate()
	next_accounts[current_account] = records
	var config := ConfigFile.new()
	config.set_value("profiles","accounts",next_accounts)
	if config.save(PROFILE_PATH) != OK:
		creation_status.text = tr3("บันทึกไม่สำเร็จ","Save failed","保存失败")
		creation_status.add_theme_color_override("font_color",Color("#ff6666"))
		return
	local_accounts = next_accounts
	creation_delete_password.clear()
	creation_delete_repeat.clear()
	character_selection(records.size()-1)

# Local prototype only. Production deletion must be authorized by the account server.
func character_delete_hash(password: String, salt: String) -> String:
	var digest := (salt+":"+password).sha256_text()
	for i in range(10000):
		digest=(salt+":"+digest).sha256_text()
	return digest

func character_delete_matches(record: Dictionary, password: String) -> bool:
	var salt := str(record.get("delete_salt",""))
	var expected := str(record.get("delete_hash",""))
	if salt.length()!=64 or expected.length()!=64 or password.length()<6 or password.length()>64:
		return false
	return character_delete_hash(password,salt)==expected

func request_character_delete(index: int):
	if active or index<0 or index>=account_characters().size():
		return
	var record: Dictionary=account_characters()[index]
	var name_value := str(record.get("name",""))
	var dialog := ConfirmationDialog.new()
	dialog.title=tr3("ยืนยันลบตัวละคร","Confirm character deletion","确认删除角色")
	ui.add_child(dialog)
	if str(record.get("delete_hash","")).is_empty():
		if not ALLOW_LEGACY_CHARACTER_DELETE:
			dialog.dialog_text=tr3("ตัวละครเก่ายังไม่มีรหัสลบ จึงล็อกการลบไว้","Legacy character has no deletion password. Deletion is locked.","旧角色未设置删除密码，删除已锁定。")
			dialog.get_ok_button().hide()
		else:
			dialog.dialog_text=name_value+"\n"+tr3("ตัวละครเก่ายังไม่มีรหัสลบ อนุญาตให้ลบเฉพาะช่วงทดสอบ ข้อมูลจะหายถาวร","Legacy test character has no deletion password. Deletion is permanent.","旧测试角色没有删除密码。删除后不可恢复。")
			dialog.get_ok_button().text=tr3("ดำเนินการต่อ","Continue","继续")
			var account := current_account
			dialog.confirmed.connect(func():
				dialog.queue_free()
				confirm_legacy_delete.call_deferred(account,index,name_value)
			)
	else:
		dialog.dialog_text=tr3("ลบตัวละคร ","Delete character ","删除角色 ")+name_value+"?\n"+tr3("ตัวละครและไอเทมจะหายถาวร","Character and items will be permanently lost.","角色及物品将永久删除。")
		dialog.get_ok_button().text=tr3("ดำเนินการต่อ","Continue","继续")
		dialog.confirmed.connect(func():
			dialog.queue_free()
			open_delete_password.call_deferred(current_account,index,name_value)
		)
	dialog.get_cancel_button().text=tr3("ยกเลิก","Cancel","取消")
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(460,200))

func confirm_legacy_delete(account: String,index: int,name_value: String):
	if active or account!=current_account or index<0 or index>=account_characters().size() or not ALLOW_LEGACY_CHARACTER_DELETE:
		return
	var record: Dictionary=account_characters()[index]
	if str(record.get("name",""))!=name_value or not str(record.get("delete_hash","")).is_empty() or record.has("delete_salt") or record.has("profile_id"):
		return
	var dialog := ConfirmationDialog.new()
	dialog.title=tr3("ยืนยันครั้งสุดท้าย","Final confirmation","最后确认")
	dialog.dialog_text=tr3("ลบถาวร: ","Permanently delete: ","永久删除：")+name_value
	dialog.dialog_hide_on_ok=false
	ui.add_child(dialog)
	dialog.get_ok_button().text=tr3("ลบถาวร","Delete permanently","永久删除")
	dialog.get_cancel_button().text=tr3("ยกเลิก","Cancel","取消")
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(func():
		if delete_character_record(account,index,name_value,"",true)==0:
			dialog.hide()
			dialog.queue_free()
			character_selection.call_deferred()
		else:
			dialog.dialog_text=tr3("ลบไม่สำเร็จ ข้อมูลยังไม่ถูกลบ","Deletion failed; character retained","删除失败，角色仍保留")
	)
	dialog.popup_centered(Vector2i(460,200))

func open_delete_password(account: String,index: int,name_value: String):
	if active or account!=current_account or index<0 or index>=account_characters().size() or str(account_characters()[index].get("name",""))!=name_value:
		return
	var dialog := ConfirmationDialog.new()
	dialog.title=tr3("กรอกรหัสลบตัวละคร","Enter deletion password","输入删除密码")
	dialog.dialog_hide_on_ok=false
	ui.add_child(dialog)
	var fields := VBoxContainer.new()
	fields.custom_minimum_size=Vector2(400,120)
	dialog.add_child(fields)
	var label := Label.new()
	label.text=name_value+" · "+tr3("ยืนยันการลบถาวร","Confirm permanent deletion","确认永久删除")
	fields.add_child(label)
	var password := LineEdit.new()
	password.secret=true
	password.max_length=64
	password.placeholder_text=tr3("รหัสที่ตั้งตอนสร้างตัวละคร","Password set at creation","创建角色时设置的密码")
	fields.add_child(password)
	var status := Label.new()
	fields.add_child(status)
	dialog.get_ok_button().text=tr3("ลบถาวร","Delete permanently","永久删除")
	dialog.get_cancel_button().text=tr3("ยกเลิก","Cancel","取消")
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(func():
		var result := delete_character_record(account,index,name_value,password.text)
		password.clear()
		if result==0:
			dialog.hide()
			dialog.queue_free()
			character_selection.call_deferred()
		elif result==2:
			status.text=tr3("ลองผิดหลายครั้ง รอ 30 วินาที","Too many attempts; wait 30 seconds","尝试过多，请等待30秒")
		elif result==3:
			status.text=tr3("บันทึกไม่สำเร็จ ไม่ได้ลบตัวละคร","Save failed; character not deleted","保存失败，角色未删除")
		else:
			status.text=tr3("รหัสลบไม่ถูกต้อง","Incorrect deletion password","删除密码错误")
	)
	dialog.popup_centered(Vector2i(460,220))
	password.grab_focus()

func delete_character_record(account: String,index: int,name_value: String,password: String,legacy_confirmed: bool = false) -> int:
	if active or account!=current_account or index<0 or index>=account_characters().size():
		return 1
	var records := account_characters().duplicate(true)
	var record: Dictionary=records[index]
	if str(record.get("name",""))!=name_value:
		return 1
	var legacy := ALLOW_LEGACY_CHARACTER_DELETE and legacy_confirmed and password.is_empty() and not record.has("delete_hash") and not record.has("delete_salt") and not record.has("profile_id")
	if not legacy and str(record.get("delete_hash","")).is_empty():
		return 1
	var key := account+"|"+str(record.get("profile_id",name_value))
	var attempt: Dictionary=delete_failures.get(key,{"count":0,"until":0})
	var now := Time.get_ticks_msec()
	if int(attempt["until"])>now:
		return 2
	if int(attempt["until"])>0:
		attempt={"count":0,"until":0}
	if not legacy and not character_delete_matches(record,password):
		attempt["count"]=int(attempt["count"])+1
		if int(attempt["count"])>=3:
			attempt["until"]=now+30000
		delete_failures[key]=attempt
		return 1
	records.remove_at(index)
	var next_accounts := local_accounts.duplicate(true)
	next_accounts[account]=records
	var config := ConfigFile.new()
	config.set_value("profiles","accounts",next_accounts)
	if config.save(PROFILE_PATH)!=OK:
		return 3
	local_accounts=next_accounts
	delete_failures.erase(key)
	return 0

func required_exp(level: int) -> int:
	if level < 1 or level >= MAX_CHARACTER_LEVEL:
		return 0
	return int(EXP_TABLE[level-1])

func mob_exp_reward(mob: Node3D) -> int:
	if not is_instance_valid(mob) or bool(mob.get_meta("practice",false)):
		return 0
	var level := clampi(int(mob.get_meta("level",1)),1,MAX_CHARACTER_LEVEL)
	var base := 25+5*level
	if bool(mob.get_meta("is_boss",false)):
		return base*2
	return base*3 if bool(mob.get_meta("is_elite",false)) else base

func save_character_progress() -> bool:
	if gm_sandbox_mode or progression_debug_override:
		return true
	var records := account_characters().duplicate(true)
	for i in range(records.size()):
		var record: Dictionary = records[i]
		if str(record.get("name","")) != character_name:
			continue
		record["growth_points"] = growth_points
		record["paid_skill_slots"] = paid_skill_slots
		record["skill_slots"] = skill_slots.duplicate()
		record["story_chapter"] = story_chapter
		record["story_kills"] = story_kills
		record["progression_guides"] = progression_guides.duplicate(true)
		record["side_level"] = side_level
		record["side_kills"] = side_kills
		record["side_claimed"] = side_claimed.duplicate(true)
		record["hunt_data"]=hunt_data.duplicate(true)
		record["faction"]=character_faction
		record["hair"]=hair
		record["hair_color"]=hair_color.to_html(false)
		record["level"] = character_level
		record["exp"] = character_exp
		record["job"] = character_job
		record["branch"] = character_branch
		record["bag"] = bag_items.duplicate(true)
		record["equipment"] = equipped.duplicate(true)
		record["fashion_equipment"] = fashion_equipped.duplicate(true)
		record["storage"] = storage_items.duplicate(true)
		record["gold"] = gold
		record["stored_gold"] = stored_gold
		record["core_quest_kills"] = core_quest_kills
		record["core_quest_claimed"] = core_quest_claimed
		record["test_weapons_claimed"] = test_weapons_claimed
		record["friends"] = target_friend_names.duplicate()
		record["blocked"] = blocked_names.duplicate()
		record["incoming_friends"] = incoming_friends.duplicate()
		record["outgoing_friends"] = outgoing_friends.duplicate()
		record["guild"] = local_guild.duplicate(true)
		record["survival"] = survival.duplicate(true)
		record["test_cash"] = test_cash
		record["market_listings"] = market_listings.duplicate(true)
		record["market_receipts"] = market_receipts.duplicate(true)
		record["market_history"] = market_history.duplicate(true)
		records[i] = record
		var next_accounts := local_accounts.duplicate()
		next_accounts[current_account] = records
		var config := ConfigFile.new()
		config.set_value("profiles","accounts",next_accounts)
		local_accounts = next_accounts
		return config.save(PROFILE_PATH) == OK
	return true

func core_item_name(job: int, tier: int) -> String:
	if job<1 or job>4 or not CORE_LEVELS.has(tier):
		return ""
	return str(CORE_JOB_NAMES[job])+" Core "+str(tier)+(" MAX" if tier==25 else "")

func core_item_data(item: String) -> Dictionary:
	for job in range(1,5):
		for tier in CORE_LEVELS:
			if item==core_item_name(job,int(tier)):
				return {"job":job,"tier":int(tier)}
	return {}

func core_multiplier(tier: int) -> float:
	var index := CORE_LEVELS.find(tier)
	return float(CORE_MULTIPLIERS[index]) if index>=0 else 1.0

func core_rank_required_level(rank: int) -> int:
	return CORE_REQUIRED_LEVEL+ceili(float(clampi(rank,1,CORE_SKILL_MAX)-1)*float(CORE_SKILL_MAX_AT_LEVEL-CORE_REQUIRED_LEVEL)/float(CORE_SKILL_MAX-1))

func core_skill_effective_rank() -> int:
	if character_job==0:
		return 0
	var unlocked := 0
	for rank in range(1,CORE_SKILL_MAX+1):
		if character_level>=core_rank_required_level(rank):
			unlocked = rank
	return mini(core_skill_rank,unlocked)

func core_effective_multiplier(tier: int, rank: int = -1) -> float:
	var lv := core_skill_effective_rank() if rank<0 else clampi(rank,0,CORE_SKILL_MAX)
	return core_multiplier(tier) if CORE_LEVELS.has(tier) and tier<=CORE_PATCH_MAX and lv>=tier else 1.0

func can_upgrade_core_skill() -> bool:
	return character_job>0 and core_skill_rank<CORE_SKILL_MAX and support_sp>0 and character_level>=core_rank_required_level(core_skill_rank+1)

func upgrade_core_skill() -> bool:
	if not can_upgrade_core_skill():
		return false
	core_skill_rank += 1
	support_sp -= 1
	core_combo = 0
	if not progression_debug_override:
		save_support_progress()
	refresh_core_hud()
	if is_instance_valid(bag) and bag.visible:
		draw_bag()
	return true

func core_access() -> bool:
	return active and not player_dead and is_instance_valid(player) and in_safe_zone(player.position) and not trade_active

func can_equip_core(item: String) -> bool:
	var data := core_item_data(item)
	return not data.is_empty() and character_level>=CORE_REQUIRED_LEVEL and character_job==int(data.get("job",0)) and int(data.get("tier",99))<=CORE_PATCH_MAX and core_skill_effective_rank()>=int(data.get("tier",99))

func equipped_core_tier() -> int:
	var item := item_name(equipped.get("Combat Core",""))
	return int(core_item_data(item).get("tier",0)) if can_equip_core(item) else 0

func next_core_multiplier() -> float:
	var tier := equipped_core_tier()
	if tier==0 or core_skill_effective_rank()==0:
		core_combo = 0
		refresh_core_hud()
		return 1.0
	core_combo += 1
	if core_combo>=4:
		core_combo = 0
		refresh_core_hud()
		return core_effective_multiplier(tier)
	refresh_core_hud()
	return 1.0

func refresh_core_hud():
	if is_instance_valid(core_hud_label):
		var tier := equipped_core_tier()
		var stored_tier := int(core_item_data(item_name(equipped.get("Combat Core",""))).get("tier",0))
		core_hud_label.visible = stored_tier>0
		core_hud_label.text = "CORE "+str(stored_tier)+"  •  "+(str(core_combo)+"/3"+("  ⚡" if core_combo==3 else "") if tier>0 else tr3("สกิลไม่พอ","Rank too low","技能等级不足"))

func core_feedback(message: String):
	core_status = message
	combat_message(message)
	if hud_menu_open():
		draw_hud_menu()
	refresh_hud_tracker()

func claim_test_weapons() -> bool:
	if not core_access() or character_level<10 or character_job==0 or test_weapons_claimed:
		return false
	var next_bag := bag_items.duplicate(true)
	for item in TEST_WEAPONS:
		if int(TEST_WEAPONS[item]["job"])==character_job and (character_branch<0 or int(TEST_WEAPONS[item]["branch"])==character_branch) and not add_item_count(next_bag,item,1):
			core_feedback(tr3("กระเป๋าเต็ม","Bag full","背包已满"))
			return false
	bag_items = next_bag
	test_weapons_claimed = true
	save_character_progress()
	core_feedback(tr3("รับอาวุธทดลอง 2 ชนิดแล้ว","Two test weapons received","已领取两种测试武器"))
	return true

func equipment_slot_for(item: String) -> String:
	if not core_item_data(item).is_empty():
		return "Combat Core"
	if TEST_WEAPONS.has(item):
		return "Right weapon"
	return str(normal_equipment_data(item).get("slot",""))

func can_equip_item(item: String) -> bool:
	if not core_item_data(item).is_empty():
		return can_equip_core(item)
	if TEST_WEAPONS.has(item) or item=="Starter sword" or is_special_weapon(item) or not normal_weapon_data(item).is_empty():
		return can_equip_weapon(item)
	var data: Dictionary = normal_equipment_data(item)
	return not str(data.get("slot","")).is_empty() and (int(data.get("job",0))==0 or int(data.get("job"))==character_job) and character_level>=int(data.get("level",1))

func can_equip_weapon(item: String) -> bool:
	if item=="Starter sword":
		return true
	var data := weapon_data(item)
	return not data.is_empty() and character_level>=int(data.get("level",10)) and int(data["job"])==character_job and (character_branch<0 or int(data.get("branch",-1))==character_branch)

func active_weapon() -> Dictionary:
	var item := item_name(equipped.get("Right weapon",""))
	return weapon_data(item) if can_equip_weapon(item) else {}

func normal_attack_range() -> float:
	return float(active_weapon().get("range",SOURCE_BASIC_ATTACK["range"]))

func normal_attack_cooldown() -> float:
	return float(active_weapon().get("cooldown",SOURCE_BASIC_ATTACK["cooldown"]))/(1.0+attack_speed_bonus()/100.0)

# A slow weapon receives a larger damage budget per swing, not extra DPS.
# Real attack-speed bonuses still improve DPS by reducing the effective interval.
func weapon_dps_factor(job: int, branch: int) -> float:
	return float(CLASS_DPS_FACTOR[clampi(job,0,4)])*float(BRANCH_DPS_FACTOR[clampi(branch,0,1)])

func normal_attack_raw(pvp: bool = false) -> int:
	var weapon := active_weapon()
	if weapon.is_empty():
		return base_damage(pvp)
	var job := int(weapon["job"])
	var raw := raw_attack_value(job==3,pvp)
	return maxi(1,roundi(raw*float(weapon["cooldown"])/REFERENCE_ATTACK_INTERVAL*weapon_dps_factor(job,int(weapon["branch"]))))

func normal_attack_dps() -> float:
	return float(normal_attack_raw())/maxf(0.01,normal_attack_cooldown())

func attack_skill_raw(id: int, power: float) -> int:
	var item: Dictionary=SKILLS[id]
	var job := int(item["job"])
	# Skill coefficients are already normalized in attack_skill_power.
	return skill_damage(power,job)

func can_use_weapon_branch(id: int) -> bool:
	if id<0:
		return true
	var data: Dictionary=SKILLS[id]
	var weapon := active_weapon()
	# Specialist's hammer and fists are separate melee damage paths.
	if int(data["job"])==4 and float(data.get("power",0.0))>0.0:
		return not weapon.is_empty() and int(weapon["job"])==4 and int(weapon["branch"])==int(data["branch"])
	return true

func choose_character_job(job: int, branch: int) -> bool:
	if not core_access() or character_level<10 or character_job!=0 or job<1 or job>4 or branch<0 or branch>1:
		return false
	var item := quest_weapon_key(job,branch)
	if item.is_empty():
		return false
	var next_bag := bag_items.duplicate(true)
	var old_weapon: Variant=equipped.get("Right weapon","")
	if not item_name(old_weapon).is_empty() and not add_item_count(next_bag,old_weapon,1):
		core_feedback(tr3("กระเป๋าเต็ม","Bag full","背包已满"))
		return false
	bag_items=next_bag
	equipped["Right weapon"]=item
	character_job=job
	character_branch=branch
	test_weapons_claimed=true
	quest_preview_job=0
	quest_preview_branch=-1
	sync_class_skills()
	core_combo=0
	combat_health=minf(combat_health,max_health())
	combat_energy=minf(combat_energy,max_mana())
	refresh_weapon_model()
	refresh_exp_ui()
	refresh_core_hud()
	save_character_progress()
	core_feedback(tr3("เปลี่ยนอาชีพสำเร็จ! เก็บเลเวลต่อได้","Class selected! Continue leveling","转职成功！继续升级"))
	return true

func buy_core(tier: int) -> bool:
	if not core_access() or character_level<CORE_REQUIRED_LEVEL or character_job==0 or not CORE_PRICES.has(tier) or tier>CORE_PATCH_MAX:
		return false
	var price := int(CORE_PRICES[tier])
	if gold<price or not add_item_count(bag_items,core_item_name(character_job,tier),1):
		core_feedback(tr3("เงินไม่พอหรือกระเป๋าเต็ม","Not enough gold or bag full","金币不足或背包已满"))
		return false
	gold -= price
	save_character_progress()
	core_feedback(tr3("ซื้อสำเร็จ","Purchase complete","购买成功"))
	return true

func claim_core_quest() -> bool:
	if not core_access() or character_level<CORE_REQUIRED_LEVEL or character_job==0 or core_quest_claimed or core_quest_kills<CORE_QUEST_KILLS:
		return false
	if not add_item_count(bag_items,core_item_name(character_job,1),1):
		core_feedback(tr3("กระเป๋าเต็ม","Bag full","背包已满"))
		return false
	core_quest_claimed = true
	save_character_progress()
	core_feedback(tr3("รับ Core 1 แล้ว","Core 1 received","已领取核心 1"))
	return true

func core_drop_tier(mob: Node3D, roll: float) -> int:
	if not is_instance_valid(mob) or bool(mob.get_meta("practice",false)) or int(mob.get_meta("level",0))<CORE_REQUIRED_LEVEL:
		return 0
	if bool(mob.get_meta("is_boss",false)):
		return 9 if roll<CORE_BOSS_CHANCE else 0
	if bool(mob.get_meta("is_elite",false)):
		return 7 if roll<CORE_ELITE_CHANCE else 0
	return 0

func core_kill_rewards(mob: Node3D):
	if bool(mob.get_meta("practice",false)):
		return
	var level := int(mob.get_meta("level",1))
	gold += 10+2*level
	survival_drop(mob,level)
	forge_drop(mob,level)
	if character_level>=CORE_REQUIRED_LEVEL and character_job>0 and not core_quest_claimed and not bool(mob.get_meta("is_boss",false)) and not bool(mob.get_meta("is_elite",false)):
		core_quest_kills = mini(CORE_QUEST_KILLS,core_quest_kills+1)
	var tier := core_drop_tier(mob,randf())
	if tier>0:
		var item := core_item_name(randi_range(1,4),tier)
		if add_item_count(bag_items,item,1):
			core_feedback(tr3("ได้รับ ","Received ","获得 ")+item)
		else:
			core_feedback(tr3("กระเป๋าเต็ม: ไม่ได้รับ ","Bag full: missed ","背包已满：未获得 ")+item)

func grant_exp(amount: int, multiply: bool = true) -> int:
	if in_training_map or amount <= 0 or character_level >= OPEN_LEVEL_CAP:
		return 0
	var old_level := character_level
	if multiply and float(survival.get("exp_remaining",0.0))>0.0 and not bool(survival.get("exp_paused",false)):
		amount*=clampi(int(survival.get("exp_multiplier",1)),1,5)
	var old_hp_max := max_health()
	var old_mp_max := max_mana()
	character_exp += amount
	while character_level < (10 if character_job==0 else OPEN_LEVEL_CAP) and character_exp >= required_exp(character_level):
		character_exp -= required_exp(character_level)
		character_level += 1
	if character_level >= OPEN_LEVEL_CAP:
		character_exp = 0
	elif character_job==0 and character_level>=10:
		character_exp=mini(character_exp,required_exp(10)-1)
	if character_level>old_level:
		combat_health = minf(max_health(),combat_health+maxf(0.0,max_health()-old_hp_max))
		combat_energy = minf(max_mana(),combat_energy+maxf(0.0,max_mana()-old_mp_max))
	var saved := save_character_progress()
	if saved:
		award_level_sp()
	refresh_exp_ui()
	refresh_core_hud()
	if is_instance_valid(exp_notice):
		exp_notice.text = "+"+str(amount)+" EXP"
		if character_level > old_level:
			exp_notice.text += "  |  "+tr3("เลเวลอัป!","Level up!","升级！")+" Lv."+str(character_level)
		if not saved:
			exp_notice.text += "  |  "+tr3("บันทึกไม่สำเร็จ","Save failed","保存失败")
		exp_notice_time = 3.0
		exp_notice.show()
	if is_instance_valid(bag) and bag.visible and bag_tab==2:
		draw_bag()
	return character_level-old_level

func refresh_exp_ui():
	refresh_hud_profile()
	if not is_instance_valid(exp_bar) or not is_instance_valid(exp_label):
		return
	var capped := character_level >= OPEN_LEVEL_CAP
	var needed := required_exp(character_level)
	exp_bar.max_value = float(maxi(1,needed))
	exp_bar.value = exp_bar.max_value if capped else float(character_exp)
	exp_label.text = "EXP  "+(tr3("ถึงเลเวลสูงสุดของแพตช์","Patch level cap","当前版本等级上限") if capped else str(character_exp)+" / "+str(needed)+"  ("+str(snappedf(100.0*float(character_exp)/maxi(1,needed),0.1))+"%)")

func mesh(parent: Node3D, size: Vector3, pos: Vector3, color: Color, sphere := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	if sphere:
		var s := SphereMesh.new()
		s.radius = 0.5
		s.height = 1.0
		s.radial_segments = 12
		s.rings = 6
		m.mesh = s
		m.scale = size
	else:
		var b := BoxMesh.new()
		b.size = size
		m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	parent.add_child(m)
	m.position = pos
	return m

const BOSS_TEST_VISUAL = preload("res://Maps/BossDungeon/boss_test_visual.gd")

func refresh_weapon_model():
	if not is_instance_valid(player) or arms.size()<2:
		return
	if is_instance_valid(avatar_skeleton):
		for socket in avatar_skeleton.find_children("ImportedWeaponSocket*","BoneAttachment3D",false,false):
			avatar_skeleton.remove_child(socket)
			socket.queue_free()
	for arm in arms:
		var old := arm.get_node_or_null("HeldWeapon")
		if old!=null:
			arm.remove_child(old)
			old.queue_free()
	if in_tiger_dungeon and gm_sandbox_mode:
		var holder:=Node3D.new()
		holder.name="HeldWeapon"
		arms[0].add_child(holder)
		var sword: Node3D=BOSS_TEST_VISUAL.red_sword()
		if sword!=null:
			holder.add_child(sword)
			BOSS_TEST_VISUAL.fit_sword(sword)
			if is_instance_valid(avatar_skeleton):
				attach_imported_weapon(holder,0)
			return
		holder.queue_free()
	var item := item_name(equipped.get("Right weapon",""))
	if item.is_empty() or not can_equip_weapon(item):
		return
	var data := active_weapon()
	var job := int(data.get("job",0))
	var branch := int(data.get("branch",1))
	var paired := branch==1 and job in [1,4]
	for i in range(2 if paired else 1):
		var holder := Node3D.new()
		holder.name = "HeldWeapon"
		arms[i].add_child(holder)
		holder.position = Vector3(0,-0.56,0.09)
		holder.add_child(preload("res://combat_armory.gd").instance(job,branch,weapon_tier(int(data.get("level",10)))))
		if is_instance_valid(avatar_skeleton):
			attach_imported_weapon(holder,i)

# Keep the legacy hidden weapon nodes for existing gameplay logic; render a copy on the actual hand.
func attach_imported_weapon(original: Node3D, side: int):
	var hand_key := "righthand" if side==0 else "lefthand"
	var hand := -1
	for i in range(avatar_skeleton.get_bone_count()):
		if animation_bone_key(str(avatar_skeleton.get_bone_name(i)))==hand_key:
			hand=i
			break
	if hand<0:
		return
	var socket := BoneAttachment3D.new()
	socket.name="ImportedWeaponSocket"+str(side)
	avatar_skeleton.add_child(socket)
	socket.bone_name=avatar_skeleton.get_bone_name(hand)
	avatar_skeleton.force_update_all_bone_transforms()
	socket.transform=avatar_skeleton.get_bone_global_pose(hand)
	var copy := original.duplicate() as Node3D
	socket.add_child(copy)
	copy.position=Vector3.ZERO
	var relative_scale := (player.global_transform.affine_inverse()*socket.global_transform).basis.get_scale().abs()
	copy.scale=Vector3(1.0/maxf(relative_scale.x,0.00001),1.0/maxf(relative_scale.y,0.00001),1.0/maxf(relative_scale.z,0.00001))
	copy.show()

func human(parent: Node3D, track_animation := true):
	var body_color := Color("#455e70") if gender == 0 else Color("#795772")
	var skin_color: Color = [Color("#f4c9a7"),Color("#c99168"),Color("#805338")][skin]
	mesh(parent,Vector3(0.65,0.7,0.38),Vector3(0,1.12,0),body_color)
	mesh(parent,Vector3(0.48+face*0.035,0.53,0.45),Vector3(0,1.75,0),skin_color,true)
	for side in [-1,1]:
		mesh(parent,Vector3(0.055+face*0.012,0.05,0.035),Vector3(side*0.10,1.79,0.222),Color("#27272a"),true)
	if hair > 0:
		mesh(parent,Vector3(0.49,0.18+hair*0.07,0.46),Vector3(0,1.99,0),hair_color,true)
		if hair == 2:
			mesh(parent,Vector3(0.35,0.36,0.21),Vector3(0,1.75,-0.19),hair_color,true)
	for side in [-1,1]:
		var leg := Node3D.new()
		parent.add_child(leg)
		leg.position = Vector3(side*0.17,0.78,0)
		mesh(leg,Vector3(0.24,0.68,0.25),Vector3(0,-0.33,0),Color("#363d43"))
		if track_animation:
			legs.append(leg)
		var arm := Node3D.new()
		parent.add_child(arm)
		arm.position = Vector3(side*0.43,1.42,0)
		mesh(arm,Vector3(0.2,0.62,0.22),Vector3(0,-0.26,0),skin_color)
		if track_animation:
			arms.append(arm)
	parent.scale = Vector3.ONE*stature

# Calculate the actual posed surface bounds, not the skeleton's joint extents.
# CPU skinning uses the same bind matrices and bone weights as the renderer.
func character_visual_bounds(node: Node3D, head_only: bool = false) -> AABB:
	var inverse := node.global_transform.affine_inverse()
	var bounds := AABB()
	var found := false
	for child in node.find_children("*","MeshInstance3D",true,false):
		var part := child as MeshInstance3D
		if part.mesh==null or not part.visible or (head_only and not str(part.name).to_lower().contains("head")):
			continue
		var local := inverse*part.global_transform
		var skin_resource := part.skin
		var skeleton := part.get_node_or_null(part.skeleton) as Skeleton3D
		var transforms: Array[Transform3D] = []
		if skin_resource!=null and skeleton!=null:
			skeleton.force_update_all_bone_transforms()
			for bind in range(skin_resource.get_bind_count()):
				var bone := skin_resource.get_bind_bone(bind)
				var bind_name := skin_resource.get_bind_name(bind)
				if not bind_name.is_empty():
					bone=skeleton.find_bone(bind_name)
				var transform := Transform3D.IDENTITY
				if bone>=0 and bone<skeleton.get_bone_count():
					transform=skeleton.get_bone_global_pose(bone)*skin_resource.get_bind_pose(bind)
				transforms.append(transform)
		var part_found := false
		for surface in range(part.mesh.get_surface_count()):
			var arrays := part.mesh.surface_get_arrays(surface)
			if arrays.size()!=Mesh.ARRAY_MAX or arrays[Mesh.ARRAY_VERTEX]==null:
				continue
			var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			var indices: Variant=arrays[Mesh.ARRAY_BONES]
			var weights: Variant=arrays[Mesh.ARRAY_WEIGHTS]
			var influence_count := 0
			if not transforms.is_empty() and indices!=null and weights!=null and not vertices.is_empty():
				influence_count=roundi(float(indices.size())/float(vertices.size()))
				if influence_count!=4 and influence_count!=8:
					influence_count=0
				elif weights.size()!=indices.size():
					influence_count=0
			for v in range(vertices.size()):
				var point := vertices[v]
				if influence_count>0:
					var posed := Vector3.ZERO
					var total := 0.0
					for j in range(influence_count):
						var slot := v*influence_count+j
						var bind := int(indices[slot])
						var weight := float(weights[slot])
						if weight>0.0 and bind>=0 and bind<transforms.size():
							posed+=(transforms[bind]*point)*weight
							total+=weight
					if total>0.00001:
						point=posed
				point=local*point
				if not point.is_finite():
					continue
				bounds=bounds.expand(point) if found else AABB(point,Vector3.ZERO)
				found=true
				part_found=true
		if not part_found:
			# Static primitives or headless import fallback.
			var box := local*part.get_aabb()
			if box.size.y>0.00001:
				bounds=bounds.merge(box) if found else box
				found=true
	return bounds

# Scale the common parent of skeleton and meshes, keeping the original imported
# GLB transforms, skin bind matrices and bone hierarchy unchanged.
# Hair is an independent rigid accessory. Color belongs to the character,
# not to a shared imported material or to the original hairstyle file.
func tint_character_hair(root_node: Node3D, value: Color):
	for child in root_node.find_children("*","MeshInstance3D",true,false):
		var part := child as MeshInstance3D
		if not part.has_meta("modular_hair"):
			continue
		var mat := StandardMaterial3D.new()
		mat.albedo_color=Color(value.r,value.g,value.b,1.0)
		mat.roughness=0.8
		part.material_override=mat

func attach_male_hair(visual: Node3D, body_bounds: AABB) -> Node3D:
	if gender!=0 or hair==0:
		return null
	var path := male_hair_path(validated_hair_style(hair,0))
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	if packed==null:
		return null
	var skeleton: Skeleton3D
	var head_index := -1
	for child in visual.find_children("*","Skeleton3D",true,false):
		var candidate := child as Skeleton3D
		for i in range(candidate.get_bone_count()):
			if animation_bone_key(str(candidate.get_bone_name(i)))=="head":
				skeleton=candidate
				head_index=i
				break
		if head_index>=0:
			break
	if head_index<0:
		return null
	var head_box := character_visual_bounds(visual,true)
	if head_box.size.x<body_bounds.size.y*0.04 or head_box.size.x>body_bounds.size.y*0.35 or head_box.size.y>body_bounds.size.y*0.45:
		var head_point := visual.to_local(skeleton.to_global(skeleton.get_bone_global_pose(head_index).origin))
		var width := body_bounds.size.y*0.13
		head_box=AABB(Vector3(head_point.x-width*0.5,body_bounds.end.y-body_bounds.size.y*0.17,head_point.z-width*0.5),Vector3(width,body_bounds.size.y*0.17,width))
	var hair_root := Node3D.new()
	hair_root.name="ModularHair"
	var asset := packed.instantiate() as Node3D
	if asset==null:
		hair_root.free()
		return null
	visual.add_child(hair_root)
	hair_root.add_child(asset)
	var hb := character_visual_bounds(hair_root)
	if hb.size.x<0.000001 or hb.size.y<0.000001:
		hair_root.queue_free()
		return null
	# Preserve authored coordinates when the source was fitted to the same head.
	# Otherwise compensate for Blender/export unit differences uniformly.
	var ratio := hb.size.x/maxf(head_box.size.x,0.000001)
	var delta := hb.get_center()-head_box.get_center()
	if ratio<0.85 or ratio>1.8 or absf(delta.x)>head_box.size.x*0.35 or absf(delta.z)>head_box.size.z*0.7 or absf(hb.end.y-head_box.end.y)>head_box.size.y*0.4:
		var factor := head_box.size.x*1.15/hb.size.x
		hair_root.scale=Vector3.ONE*factor
		var target := Vector3(head_box.get_center().x,head_box.end.y+head_box.size.y*0.025,head_box.get_center().z)
		hair_root.position=target-Vector3(hb.get_center().x,hb.end.y,hb.get_center().z)*factor
	for child in hair_root.find_children("*","MeshInstance3D",true,false):
		child.set_meta("modular_hair",true)
	tint_character_hair(hair_root,hair_color)
	var socket := BoneAttachment3D.new()
	socket.name="HairHeadSocket"
	skeleton.add_child(socket)
	socket.bone_name=skeleton.get_bone_name(head_index)
	skeleton.force_update_all_bone_transforms()
	socket.transform=skeleton.get_bone_global_pose(head_index)
	hair_root.reparent(socket,true)
	return hair_root

# The outfit GLBs contain a rigid mask, but no skin/head mesh. Reuse the
# original rigid Master Male head, with its authored bone-local transform.
func find_male_head_mesh(root_node: Node3D) -> MeshInstance3D:
	for child in root_node.find_children("*","MeshInstance3D",true,false):
		var part := child as MeshInstance3D
		if part.mesh!=null and str(part.name).to_lower().begins_with("male_head"):
			return part
	return null

func find_character_head_rig(root_node: Node3D) -> Skeleton3D:
	for child in root_node.find_children("*","Skeleton3D",true,false):
		var rig := child as Skeleton3D
		if find_character_head_bone(rig)>=0:
			return rig
	return null

func find_character_head_bone(rig: Skeleton3D) -> int:
	for i in range(rig.get_bone_count()):
		if animation_bone_key(str(rig.get_bone_name(i)))=="head":
			return i
	return -1

func ensure_male_head(visual: Node3D) -> bool:
	if is_instance_valid(find_male_head_mesh(visual)):
		return true
	var target_rig := find_character_head_rig(visual)
	if target_rig==null:
		return false
	var target_index := find_character_head_bone(target_rig)
	var packed := ResourceLoader.load(MODEL_TEST_PATHS[1]) as PackedScene
	if packed==null:
		return false
	var source := packed.instantiate() as Node3D
	if source==null:
		return false
	# Both imported assets must be in the same tree to resolve rigid bone
	# attachments and their world transforms. The source is never rendered.
	visual.add_child(source)
	source.hide()
	var source_rig := find_character_head_rig(source)
	var source_head := find_male_head_mesh(source)
	if source_rig==null or source_head==null or source_head.skin!=null:
		source.free()
		return false
	var source_index := find_character_head_bone(source_rig)
	source_rig.force_update_all_bone_transforms()
	target_rig.force_update_all_bone_transforms()
	var source_bone_world := source_rig.global_transform*source_rig.get_bone_global_pose(source_index)
	var relative := source_bone_world.affine_inverse()*source_head.global_transform
	# Only the real head is copied; no second skeleton, body, or mask.
	var head := MeshInstance3D.new()
	head.name="Male_Head"
	head.mesh=source_head.mesh
	head.material_override=source_head.material_override
	head.material_overlay=source_head.material_overlay
	head.cast_shadow=source_head.cast_shadow
	for i in range(head.mesh.get_surface_count()):
		head.set_surface_override_material(i,source_head.get_surface_override_material(i))
	source.free()
	var socket := BoneAttachment3D.new()
	socket.name="MasterHeadSocket"
	target_rig.add_child(socket)
	socket.bone_name=target_rig.get_bone_name(target_index)
	target_rig.force_update_all_bone_transforms()
	socket.transform=target_rig.get_bone_global_pose(target_index)
	socket.add_child(head)
	head.transform=relative
	head.set_meta("modular_master_head",true)
	return true

func ready_base_path(sex: int) -> String:
	if sex<0 or sex>1:
		return ""
	var sex_name := "Male" if sex==0 else "Female"
	return READY_CHARACTER_ROOT+sex_name+"/Master_"+sex_name+".glb"

func ready_outfit_path(job: int, sex: int, tier: int) -> String:
	if job<1 or job>4 or sex<0 or sex>1 or tier<1 or tier>10:
		return ""
	var sex_name := "Male" if sex==0 else "Female"
	return READY_CHARACTER_ROOT+sex_name+"/"+str(CORE_JOB_NAMES[job])+"_"+sex_name+"_Mk%02d.glb"%tier

const FREESET_ROOT := "res://CorpseWar_FreeSet_Armor_Only/"
const FREESET_JOBS := ["", "Striker", "Ranger", "Catalyst", "Specialist"]

func modular_path(sex: int, folder: String, suffix: String) -> String:
	var prefix := "Male" if sex==0 else "Female"
	if folder=="Master":
		return "res://"+prefix+"_slip/"+prefix+"_Head.glb"
	if folder=="Starter":
		var base_files := {"Starter_Shirt":"shirt","Starter_Gloves":"hand","Starter_Pants":"pant","Starter_Boots":"boot"}
		return "res://"+prefix+"_slip/"+prefix+"_"+str(base_files.get(suffix,""))+".glb"
	return "res://"+folder+"/"+prefix+"_"+suffix+".glb"

func armory_sex_name(sex: int) -> String:
	return "Male" if sex==0 else "Female"

func armory_tier(level: int) -> int:
	return clampi(floori(float(level-1)/25.0)+1,1,4)

func armory_texture_root(job: int, tier: int, mask: bool) -> String:
	return "res://Atlas/%s_T%02d%s" % [CORE_JOB_NAMES[job],tier,"_Mask" if mask else ""]

func armory_available(job: int, sex: int, slot: String, tier: int) -> bool:
	if job<1 or job>4 or sex<0 or sex>1 or tier<1 or tier>10 or not slot in ARMOR_PARTS:
		return false
	var prefix := "res://"+armory_sex_name(sex)
	if not ResourceLoader.exists(prefix+"_Base.glb") or not ResourceLoader.exists(prefix+"_Parts.glb"):
		return false
	var path := armory_texture_root(job,tier,slot=="Mask")
	for suffix in ["_Color.webp","_Normal.webp","_ORM.webp"]:
		if not ResourceLoader.exists(path+suffix):
			return false
	return true

func modular_armor_path(job: int, sex: int, part: String, tier: int=1) -> String:
	if not armory_available(job,sex,part,tier):
		return ""
	return "res://"+armory_sex_name(sex)+("_Parts.glb" if part=="Mask" else "_Base.glb")

func armory_is_base(path: String) -> bool:
	return path in ["res://Male_Base.glb","res://Female_Base.glb"]

func armory_is_parts(path: String) -> bool:
	return path in ["res://Male_Parts.glb","res://Female_Parts.glb"]

func armory_extra_name(slot: String, tier: int) -> String:
	match slot:
		"Mask": return "Mask"+str(ceili(float(tier)/2.0))
		"Shirt": return "Pauldrons"+str(tier) if tier>=7 else ""
		"Pants": return "Drape"+str(tier) if tier>=4 else ""
	return ""

func armory_slot_contains(path: String, part: MeshInstance3D, slot: String, tier: int) -> bool:
	var key := str(part.name)
	if armory_is_parts(path):
		return key==armory_extra_name(slot,tier)
	if not armory_is_base(path):
		return false
	match slot:
		"Shirt": return key in ["Chest","Shoulders"]
		"Gloves": return key=="Gloves"
		"Pants": return key in ["Lower","Girdle"]
		"Boots": return key in ["Boots","Knees","Cuffs"]
	return false

func armory_material(job: int, tier: int, mask: bool=false) -> StandardMaterial3D:
	var path := armory_texture_root(job,tier,mask)
	if armory_material_cache.has(path):
		var cached := armory_material_cache[path].get_ref() as StandardMaterial3D
		if cached!=null:
			return cached
	var mat := StandardMaterial3D.new()
	mat.resource_name=path.get_file()
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture=load(path+"_Color.webp") as Texture2D
	mat.normal_enabled=true
	mat.normal_texture=load(path+"_Normal.webp") as Texture2D
	var orm := load(path+"_ORM.webp") as Texture2D
	mat.metallic=1.0
	mat.roughness=1.0
	mat.metallic_texture=orm
	mat.roughness_texture=orm
	mat.metallic_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	armory_material_cache[path]=weakref(mat)
	return mat

func armory_surface_is_armor(mesh: Mesh, index: int) -> bool:
	var mat := mesh.surface_get_material(index)
	return mat!=null and str(mat.resource_name) in ["CW_Armor","CW_Mask"]

func armory_apply_material(part: MeshInstance3D, material: StandardMaterial3D):
	# Preserve the visible skin material in each prepared modular part.
	for index in range(part.mesh.get_surface_count()):
		if armory_surface_is_armor(part.mesh,index):
			part.set_surface_override_material(index,material)

func visual_armor_data(item: String) -> Dictionary:
	var data := normal_armor_data(item)
	if not data.is_empty():
		return data
	var special := special_data(item)
	if int(special.get("category",-1))==1:
		return normal_armor_data(str(special["base"]))
	return {}

func freeset_piece_slot(part: MeshInstance3D) -> String:
	# GLB manifest names; importer can append a numeric suffix.
	for raw in [str(part.name),str(part.mesh.resource_name) if part.mesh!=null else ""]:
		var key: String = str(raw).to_lower().replace("_","").replace(" ","").replace("-","")
		if key.begins_with("mask"):
			return "Mask"
		if key.begins_with("boot"):
			return "Boots"
		if key.begins_with("glove") or key.begins_with("bracer"):
			return "Gloves"
		if key.begins_with("pants") or key.begins_with("skirt") or key.begins_with("waistcloth"):
			return "Pants"
		if key.begins_with("chest") or key.begins_with("shoulder"):
			return "Shirt"
	return ""

func freeset_material(job: int) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	var root := FREESET_ROOT+"Textures/"
	var name_prefix: String=str(FREESET_JOBS[job])
	mat.albedo_texture=load(root+name_prefix+"_BaseColor.jpg") as Texture2D
	mat.normal_enabled=true
	mat.normal_texture=load(root+"Shared_Normal.png") as Texture2D
	mat.normal_scale=0.57
	var packed := load(root+name_prefix+"_MetalRough.png") as Texture2D
	mat.metallic=1.0
	mat.metallic_texture=packed
	mat.metallic_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	mat.roughness=1.0
	mat.roughness_texture=packed
	mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	return mat

func modular_part_path(sex: int, slot: String, gear: Dictionary) -> String:
	var data := visual_armor_data(item_name(gear.get(slot,"")))
	if not data.is_empty() and int(data.get("level",0))<=100:
		var path := modular_armor_path(int(data["job"]),sex,slot,armory_tier(int(data["level"])))
		if not path.is_empty():
			return path
	if slot=="Mask":
		return ""
	return modular_path(sex,"Starter","Starter_"+slot)

func modular_find_skeleton(node: Node3D) -> Skeleton3D:
	for child in node.find_children("*","Skeleton3D",true,false):
		return child as Skeleton3D
	return null

# Preserve the original mesh transform, UVs, materials, weights and bind data.
# Map each skin bind by bone name rather than index (some exports have an extra neutral joint).
func modular_attach_part(visual: Node3D, target: Skeleton3D, path: String, slot: String, job: int=0, tier: int=1) -> bool:
	if path.is_empty() or not ResourceLoader.exists(path):
		return false
	var packed := load(path) as PackedScene
	if packed==null:
		return false
	var source := packed.instantiate() as Node3D
	if source==null:
		return false
	visual.add_child(source)
	var source_rig := modular_find_skeleton(source)
	if source_rig==null:
		source.free()
		return false
	var mapping: Dictionary={}
	for i in range(target.get_bone_count()):
		mapping[animation_bone_key(str(target.get_bone_name(i)))]=i
	var pieces: Array[MeshInstance3D]=[]
	var shared_armor := path.begins_with(FREESET_ROOT+"FreeSet_")
	var new_armory := armory_is_base(path) or armory_is_parts(path)
	var armor_material: StandardMaterial3D
	if new_armory and job>=1 and job<=4:
		armor_material=armory_material(job,tier,slot=="Mask")
	elif shared_armor and job>=1 and job<=4:
		armor_material=freeset_material(job)
	for node in source.find_children("*","MeshInstance3D",true,false):
		var part := node as MeshInstance3D
		if part.mesh==null or part.skin==null:
			continue
		if shared_armor and freeset_piece_slot(part)!=slot:
			continue
		if new_armory and not armory_slot_contains(path,part,slot,tier):
			continue
		if armor_material!=null:
			if new_armory:
				armory_apply_material(part,armor_material)
			else:
				part.material_override=armor_material
		var new_skin := part.skin.duplicate() as Skin
		var valid := true
		for b in range(new_skin.get_bind_count()):
			var old_id := new_skin.get_bind_bone(b)
			var old_name := new_skin.get_bind_name(b)
			if not old_name.is_empty():
				old_id=source_rig.find_bone(old_name)
			if old_id<0 or old_id>=source_rig.get_bone_count():
				valid=false
				break
			var old_key := animation_bone_key(str(source_rig.get_bone_name(old_id)))
			var new_id := target.find_bone(source_rig.get_bone_name(old_id))
			if new_id<0:
				new_id=int(mapping.get(old_key,-1))
			# Masks are rigid head accessories. The source mask has a male
			# rig including finger joints absent from the female rig.
			# Preserve each bind's rest transform but follow the target head.
			if slot=="Mask" and path.begins_with(FREESET_ROOT) and gender==1:
				new_id=int(mapping.get("head",-1))
			elif new_id<0 and old_key.begins_with("neutral"):
				new_id=int(mapping.get("neutralbone",0))
			if new_id<0:
				valid=false
				break
			var old_rest := source_rig.get_bone_global_rest(old_id)
			var new_rest := target.get_bone_global_rest(new_id)
			new_skin.set_bind_pose(b,new_rest.affine_inverse()*old_rest*new_skin.get_bind_pose(b))
			new_skin.set_bind_bone(b,new_id)
			new_skin.set_bind_name(b,target.get_bone_name(new_id))
		if not valid:
			for piece in pieces:
				piece.free()
			source.free()
			push_warning("Modular bind mismatch: "+path)
			return false
		part.skin=new_skin
		part.reparent(target,true)
		part.skeleton=part.get_path_to(target)
		part.name="Modular_"+slot+"_"+str(pieces.size())
		part.set_meta("modular_slot",slot)
		if slot=="Hair":
			part.set_meta("modular_hair",true)
		pieces.append(part)
	source.free()
	return not pieces.is_empty()

func attach_character_asset(parent: Node3D, _path: String) -> Node3D:
	var path := modular_path(gender,"Master","Master_Head")
	var packed := load(path) as PackedScene
	if packed==null:
		return null
	var asset := packed.instantiate() as Node3D
	if asset==null:
		return null
	var visual := Node3D.new()
	visual.name="ImportedCharacter"
	parent.add_child(visual)
	visual.add_child(asset)
	var target := modular_find_skeleton(asset)
	if target==null:
		visual.free()
		return null
	for node in asset.find_children("*","MeshInstance3D",true,false):
		node.name=("Male_Head" if gender==0 else "Female_Head")
		node.set_meta("modular_slot","Head")
	# Build starter first to obtain stable character proportions; swap individual
	# slots only after normalizing the entire character, never each garment.
	for slot in ["Shirt","Gloves","Pants","Boots"]:
		if not modular_attach_part(visual,target,modular_path(gender,"Starter","Starter_"+slot),slot):
			visual.free()
			return null
	var cache_key := str(gender)
	var bounds: AABB
	if modular_size_cache.has(cache_key):
		bounds=modular_size_cache[cache_key]
	else:
		bounds=character_visual_bounds(visual)
		modular_size_cache[cache_key]=bounds
	if bounds.size.y<0.00001 or not bounds.size.is_finite():
		visual.free()
		return null
	for slot in ["Mask","Shirt","Gloves","Pants","Boots"]:
		var free_job := int(fashion_equipped.get(slot,0)) if character_job>0 and str(fashion_equipped.get(slot,"")).is_valid_int() else 0
		if free_job!=character_job:
			free_job=0
		var wanted := modular_part_path(gender,slot,equipped)
		if free_job>0:
			wanted=FREESET_ROOT+(str(FREESET_JOBS[free_job])+"_Mask.glb" if slot=="Mask" else "FreeSet_"+armory_sex_name(gender)+".glb")
		if wanted.is_empty() or (slot!="Mask" and wanted==modular_path(gender,"Starter","Starter_"+slot)):
			continue
		var old: Array[Node]=[]
		for child in target.get_children():
			if child.has_meta("modular_slot") and child.get_meta("modular_slot")==slot:
				old.append(child)
		var armor_data := visual_armor_data(item_name(equipped.get(slot,"")))
		var armor_job := free_job if free_job>0 else int(armor_data.get("job",0))
		var armor_level := armory_tier(int(armor_data.get("level",10)))
		var attached := modular_attach_part(visual,target,wanted,slot,armor_job,armor_level)
		if attached and armory_is_base(wanted) and not armory_extra_name(slot,armor_level).is_empty():
			attached=modular_attach_part(visual,target,"res://"+armory_sex_name(gender)+"_Parts.glb",slot,armor_job,armor_level)
		if attached:
			for child in old:
				child.free()
		else:
			visual.free()
			return null
	var unit_scale := 1.9/bounds.size.y
	visual.scale=Vector3.ONE*unit_scale
	visual.position=-Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)*unit_scale
	if not (gender==0 and hair==0):
		modular_attach_part(visual,target,modular_path(gender,"Hair","Hair_%02d"%validated_hair_style(hair,gender)),"Hair")
	tint_character_hair(visual,hair_color)
	return visual

# Procedural animation for the imported skeleton, in gameplay-space directions.
func animation_bone_key(value: String) -> String:
	var key := value.to_lower().replace("mixamorig","").replace("_","").replace(":","").replace(" ","")
	while not key.is_empty() and key.substr(0,1).is_valid_int():
		key=key.substr(1)
	return key

# Infer a common anatomical coordinate frame from the actual bind pose.
# Blender GLB and Mixamo FBX can use different skeleton-space up axes.
func anatomical_frame(rig: Skeleton3D) -> Quaternion:
	var indices: Dictionary={}
	for i in range(rig.get_bone_count()):
		indices[animation_bone_key(str(rig.get_bone_name(i)))]=i
	for key in ["hips","neck","leftarm","rightarm"]:
		if not indices.has(key):
			return Quaternion.IDENTITY
	var up := (rig.get_bone_global_rest(int(indices["neck"])).origin-rig.get_bone_global_rest(int(indices["hips"])).origin).normalized()
	var across := rig.get_bone_global_rest(int(indices["leftarm"])).origin-rig.get_bone_global_rest(int(indices["rightarm"])).origin
	var right := (across-up*across.dot(up)).normalized()
	if right.length_squared()<0.5 or up.length_squared()<0.5:
		return Quaternion.IDENTITY
	return Basis(right,up,right.cross(up).normalized()).orthonormalized().get_rotation_quaternion()

func anatomical_hip_up(rig: Skeleton3D, bone: int) -> Vector3:
	var up := anatomical_frame(rig)*Vector3.UP
	var parent := rig.get_bone_parent(bone)
	if parent>=0:
		up=rig.get_bone_global_rest(parent).basis.inverse()*up
	return up.normalized()

func male_animation_path(key: String) -> String:
	if NEW_MALE_ANIMATION_FILES.has(key):
		return "res://Assets/Characters/Animations/Male/"+str(NEW_MALE_ANIMATION_FILES[key])
	return "res://Animations/Male/"+str(MALE_ANIMATION_FILES.get(key,""))

func read_uploaded_clip(key: String) -> Dictionary:
	if uploaded_clips.has(key):
		return uploaded_clips[key]
	if not MALE_ANIMATION_FILES.has(key):
		return {}
	var path := male_animation_path(key)
	if not ResourceLoader.exists(path):
		uploaded_clips[key]={}
		return {}
	var packed := load(path) as PackedScene
	if packed==null:
		uploaded_clips[key]={}
		return {}
	var source := packed.instantiate()
	var skeleton: Skeleton3D
	for node in source.find_children("*","Skeleton3D",true,false):
		skeleton=node as Skeleton3D
		break
	var clip: Animation
	if is_instance_valid(skeleton):
		for node in source.find_children("*","AnimationPlayer",true,false):
			var ap := node as AnimationPlayer
			for name_value in ap.get_animation_list():
				if name_value=="RESET":
					continue
				var candidate := ap.get_animation(name_value)
				if candidate!=null and (clip==null or candidate.length>clip.length):
					clip=candidate
	if clip==null or not is_instance_valid(skeleton):
		source.free()
		uploaded_clips[key]={}
		return {}
	var source_bones: Dictionary={}
	for i in range(skeleton.get_bone_count()):
		source_bones[animation_bone_key(str(skeleton.get_bone_name(i)))]=i
	var tracks: Dictionary={}
	var hip_track := -1
	var hip_rest := Vector3.ZERO
	var hip_up := Vector3.UP
	for i in range(clip.get_track_count()):
		var path_value := clip.track_get_path(i)
		if path_value.get_subname_count()==0:
			continue
		var name_value := animation_bone_key(str(path_value.get_subname(0)))
		if not source_bones.has(name_value):
			continue
		var bone := int(source_bones[name_value])
		if clip.track_get_type(i)==Animation.TYPE_ROTATION_3D and clip.track_get_key_count(i)>0:
			tracks[name_value]={"track":i,"rest":skeleton.get_bone_rest(bone).basis.orthonormalized().get_rotation_quaternion(),"global":skeleton.get_bone_global_rest(bone).basis.orthonormalized().get_rotation_quaternion()}
		elif name_value=="hips" and clip.track_get_type(i)==Animation.TYPE_POSITION_3D and clip.track_get_key_count(i)>0:
			hip_track=i
			hip_rest=skeleton.get_bone_rest(bone).origin
			hip_up=anatomical_hip_up(skeleton,bone)
	var data := {}
	if tracks.size()>=12:
		data={"clip":clip,"tracks":tracks,"hip_track":hip_track,"hip_rest":hip_rest,"hip_up":hip_up,"anatomical_frame":anatomical_frame(skeleton)}
		print("MALE ANIMATION ",key," duration=",clip.length," rotation_tracks=",tracks.size())
	source.free()
	uploaded_clips[key]=data
	return data

func uploaded_attack_remaining() -> bool:
	var data := read_uploaded_clip("attack")
	var clip := data.get("clip") as Animation
	return clip!=null and uploaded_clip_time<clip.length

func avatar_play_uploaded(delta: float, strength: float, instant: bool) -> bool:
	var state := "run" if strength>0.65 else ("walk" if strength>0.05 else "idle")
	if player_dead:
		state="death"
	elif uploaded_rise_left>0.0:
		state="rise"
	elif motion_duration>0.0:
		state="dash" if dash_left>0.0 else "leap"
	elif revive_remaining>0.0:
		state="revive"
	elif has_control("stun"):
		state="idle"
	elif attack_pose>0.0 or combat_performance.remaining>0.0 or (avatar_action_job<=1 and strength<=0.05 and uploaded_clip_key=="attack" and uploaded_attack_remaining()):
		state="cast" if avatar_action_job==3 or avatar_action_job==4 else "attack"
	var key := state
	if key=="leap":
		key="dash"
	# Keep the legs grounded during authored upper-body actions. Moving attacks
	# retain the locomotion clip. The full-body dash and revive keep priority.
	if state in ["attack","cast"] and combat_performance.remaining>0.0:
		key="run" if strength>.65 else ("walk" if strength>.05 else "idle")
	var data := read_uploaded_clip(key)
	if data.is_empty() and state=="idle":
		key="idle"
		data=read_uploaded_clip(key)
	if data.is_empty():
		return false
	var clip: Animation=data["clip"]
	var changed := uploaded_clip_key!=key
	if changed:
		uploaded_clip_key=key
		uploaded_clip_time=0.0
	var looping := state in ["idle","walk","run","revive"]
	var length := maxf(0.01,clip.length)
	var speed := 1.0
	if key in ["idle","walk","run"]:
		speed=1.0
	elif state=="attack" and avatar_action_job<=1:
		# Play the full sword combo at authored speed, not compressed into a 0.3s hit flash.
		speed=1.0
	elif state in ["attack","cast"]:
		speed=length/maxf(0.01,attack_pose_span)
	elif state in ["dash","leap"]:
		speed=length/maxf(0.01,motion_duration)
	uploaded_clip_time+=delta*speed
	var time := fposmod(uploaded_clip_time,length) if looping else minf(uploaded_clip_time,length)
	# CPR loops for the full existing cast; death holds its final frame.
	# Horizontal root motion is ignored because gameplay already moves the actor.
	var blend := 1.0 if instant else clampf(delta*18.0,0.0,1.0)
	var tracks: Dictionary=data["tracks"]
	var matched := 0
	for name_value in avatar_bones:
		var bone := int(avatar_bones[name_value])
		var canonical := animation_bone_key(str(name_value))
		var goal: Quaternion=avatar_rest[bone]
		if tracks.has(canonical):
			var info: Dictionary=tracks[canonical]
			var source_rest: Quaternion=info["rest"]
			var source_global: Quaternion=info["global"]
			var target_global := avatar_skeleton.get_bone_global_rest(bone).basis.orthonormalized().get_rotation_quaternion()
			var source_frame: Quaternion=data["anatomical_frame"]
			var axes := target_global.inverse()*avatar_anatomical_frame*source_frame.inverse()*source_global
			var sample := clip.rotation_track_interpolate(int(info["track"]),time)
			var relative := source_rest.inverse()*sample
			goal=(goal*axes*relative*axes.inverse()).normalized()
			matched+=1
		var previous := avatar_skeleton.get_bone_pose_rotation(bone)
		avatar_skeleton.set_bone_pose_rotation(bone,previous.slerp(goal,blend))
	if matched<12:
		return false
	if uploaded_hip_index>=0:
		var pos := uploaded_hip_rest
		var hip_track := int(data["hip_track"])
		var source_hip: Vector3=data["hip_rest"]
		var source_up: Vector3=data["hip_up"]
		var target_up := anatomical_hip_up(avatar_skeleton,uploaded_hip_index)
		var source_height := absf(source_hip.dot(source_up))
		if hip_track>=0 and source_height>0.00001:
			var sampled := clip.position_track_interpolate(hip_track,time)
			var offset := (sampled-source_hip).dot(source_up)/source_height
			pos+=target_up*clampf(offset,-0.85,0.35)*absf(uploaded_hip_rest.dot(target_up))
		avatar_skeleton.set_bone_pose_position(uploaded_hip_index,pos)
	avatar_skeleton.force_update_all_bone_transforms()
	avatar_pose_state=state
	if state=="death":
		player.rotation.z=0.0
	if state=="rise":
		uploaded_rise_left=maxf(0.0,uploaded_rise_left-delta)
	if state=="idle" and uploaded_clip_time>=length:
		uploaded_idle_index=0
		uploaded_clip_time=0.0
	return true

func avatar_bind_rig():
	combat_performance.remaining=0
	avatar_skeleton=null
	avatar_bones.clear()
	avatar_rest.clear()
	avatar_clock=0.0
	avatar_stride=0.0
	uploaded_clip_key=""
	uploaded_clip_time=0.0
	uploaded_idle_index=0
	uploaded_rise_left=0.0
	uploaded_hip_index=-1
	if not is_instance_valid(model_test_root):
		return
	for node in model_test_root.find_children("*","Skeleton3D",true,false):
		avatar_skeleton=node as Skeleton3D
		break
	if not is_instance_valid(avatar_skeleton):
		return
	avatar_anatomical_frame=anatomical_frame(avatar_skeleton)
	for i in range(avatar_skeleton.get_bone_count()):
		var bone_name := String(avatar_skeleton.get_bone_name(i)).replace("mixamorig_","").replace("mixamorig:","")
		avatar_bones[bone_name]=i
		avatar_rest[i]=avatar_skeleton.get_bone_pose_rotation(i)
		if animation_bone_key(bone_name)=="hips":
			uploaded_hip_index=i
			uploaded_hip_rest=avatar_skeleton.get_bone_pose_position(i)

	combat_performance.bind(player,avatar_skeleton,avatar_bones)

func avatar_aim_bone(name_value: String, child_name: String, direction: Vector3):
	if not avatar_bones.has(name_value) or not avatar_bones.has(child_name) or direction.length_squared()<0.00001:
		return
	var bone := int(avatar_bones[name_value])
	var child := int(avatar_bones[child_name])
	avatar_skeleton.force_update_all_bone_transforms()
	var pose := avatar_skeleton.get_bone_global_pose(bone)
	var origin_direction := avatar_skeleton.get_bone_global_pose(child).origin-pose.origin
	if origin_direction.length_squared()<0.00000001:
		return
	var target := avatar_skeleton.global_transform.basis.inverse()*(player.global_transform.basis*direction)
	if target.length_squared()<0.00000001:
		return
	var current := pose.basis.orthonormalized().get_rotation_quaternion()
	var turn := Quaternion(origin_direction.normalized(),target.normalized())
	var relative := current.inverse()*turn*current
	avatar_skeleton.set_bone_pose_rotation(bone,(avatar_skeleton.get_bone_pose_rotation(bone)*relative).normalized())

var combat_performance = preload("res://combat_choreography.gd").new()

func start_combat_performance(id:int, job:int, span:float):
	var item:Dictionary=SKILLS[id] if id>=0 else {}
	var branch:=int(item.get("branch",active_weapon().get("branch",0)))
	if branch<0:
		branch=int(active_weapon().get("branch",0))
	combat_performance.begin(job,branch,item,span)

func avatar_update_animation(delta: float, move_strength: float, instant: bool = false):
	if not is_instance_valid(avatar_skeleton) or not is_instance_valid(player):
		return
	if player_dead or revive_remaining>0 or uploaded_rise_left>0 or has_control("stun"):
		combat_performance.remaining=0
	avatar_clock+=delta
	if avatar_play_uploaded(delta,move_strength,instant):
		combat_performance.apply(delta)
		return
	if uploaded_hip_index>=0:
		avatar_skeleton.set_bone_pose_position(uploaded_hip_index,uploaded_hip_rest)
	var speed := clampf(move_strength,0.0,1.0)
	var moving := speed>0.05
	avatar_stride+=delta*lerpf(5.0,11.0,speed) if moving else 0.0
	var wave := sin(avatar_stride)
	var swing := lerpf(0.24,0.72,speed) if moving else 0.0
	var breathing := sin(avatar_clock*2.0)*0.025
	var side_sign := 1.0
	if avatar_bones.has("LeftArm") and avatar_bones.has("RightArm"):
		var lp := avatar_skeleton.get_bone_global_pose(int(avatar_bones["LeftArm"])).origin
		var rp := avatar_skeleton.get_bone_global_pose(int(avatar_bones["RightArm"])).origin
		var axis := player.global_transform.basis.inverse()*(avatar_skeleton.global_transform.basis*(lp-rp))
		side_sign=1.0 if axis.x>=0.0 else -1.0
	var la := Vector3(0.12*side_sign,-1.0,-wave*swing*0.7)
	var ra := Vector3(-0.12*side_sign,-1.0,wave*swing*0.7)
	var lf := la+Vector3(0,0,0.12+absf(wave)*swing*0.35)
	var rf := ra+Vector3(0,0,0.12+absf(wave)*swing*0.35)
	var ll := Vector3(0,-1.0,wave*swing)
	var rl := Vector3(0,-1.0,-wave*swing)
	var ls := Vector3(0,-1.0,wave*swing-maxf(0.0,-wave)*swing*0.9)
	var rs := Vector3(0,-1.0,-wave*swing-maxf(0.0,wave)*swing*0.9)
	var lean := 0.10*speed
	avatar_pose_state="run" if speed>0.65 else ("walk" if moving else "idle")
	if player_dead:
		avatar_pose_state="death"
		la=Vector3(la.x*3,-1,0.10)
		ra=Vector3(ra.x*3,-1,-0.10)
		lf=la
		rf=ra
		ll=Vector3(0,-1,0.05)
		rl=Vector3(0,-1,-0.05)
		ls=ll
		rs=rl
		lean=0.0
	elif motion_duration>0.0:
		avatar_pose_state="dash" if dash_left>0.0 else "leap"
		lean=0.45
		ll=Vector3(0,-0.65,0.55)
		rl=Vector3(0,-0.65,-0.55)
		ls=Vector3(0,-0.9,-0.65)
		rs=Vector3(0,-0.9,-0.85)
		la=Vector3(la.x,-0.65,-0.65)
		ra=Vector3(ra.x,-0.65,-0.65)
		lf=Vector3(la.x,-0.3,0.65)
		rf=Vector3(ra.x,-0.3,0.65)
	elif revive_remaining>0.0:
		avatar_pose_state="revive"
		la=Vector3(la.x,-0.20,0.75)
		ra=Vector3(ra.x,-0.20,0.75)
		lf=Vector3(-la.x,0.45+breathing,0.75)
		rf=Vector3(-ra.x,0.45+breathing,0.75)
	elif has_control("stun"):
		avatar_pose_state="stun"
		lean=-0.12
		la=Vector3(la.x*2,-1,-0.15)
		ra=Vector3(ra.x*2,-1,-0.15)
		lf=la
		rf=ra
	elif attack_pose>0.0:
		var strike := sin(clampf(attack_pose/maxf(0.01,attack_pose_span),0.0,1.0)*PI)
		avatar_pose_state="attack"
		lean=0.12*strike
		match avatar_action_job:
			2:
				avatar_pose_state="shoot"
				la=Vector3(la.x,-0.30,0.85)
				ra=Vector3(ra.x,-0.30,0.85)
				lf=Vector3(-la.x,0.15,1.0)
				rf=Vector3(-ra.x,0.15,1.0)
			3,4:
				avatar_pose_state="cast" if avatar_action_job==3 or character_branch!=1 else "punch"
				la=Vector3(la.x,-0.65,0.55+strike)
				ra=Vector3(ra.x,-0.65,0.55+strike)
				lf=Vector3(0,0.20,1.0)
				rf=Vector3(0,0.20,1.0)
			_:
				ra=Vector3(ra.x*(1.0+strike*4),-0.75+strike*0.65,0.15+strike)
				rf=Vector3(ra.x,-0.15,0.55+strike)
				la=Vector3(la.x,-0.85,0.4*strike)
				lf=la
	var previous: Dictionary={}
	for bone in avatar_rest:
		previous[bone]=avatar_skeleton.get_bone_pose_rotation(int(bone))
		avatar_skeleton.set_bone_pose_rotation(int(bone),avatar_rest[bone])
	avatar_aim_bone("Spine","Spine1",Vector3(0,1,lean+breathing))
	avatar_aim_bone("LeftUpLeg","LeftLeg",ll)
	avatar_aim_bone("RightUpLeg","RightLeg",rl)
	avatar_aim_bone("LeftLeg","LeftFoot",ls)
	avatar_aim_bone("RightLeg","RightFoot",rs)
	avatar_aim_bone("LeftArm","LeftForeArm",la)
	avatar_aim_bone("RightArm","RightForeArm",ra)
	avatar_aim_bone("LeftForeArm","LeftHand",lf)
	avatar_aim_bone("RightForeArm","RightHand",rf)
	var blend := 1.0 if instant else clampf(delta*16.0,0.0,1.0)
	for bone in avatar_rest:
		var goal := avatar_skeleton.get_bone_pose_rotation(int(bone))
		var old: Quaternion=previous[bone]
		avatar_skeleton.set_bone_pose_rotation(int(bone),old.slerp(goal,blend))
	avatar_skeleton.force_update_all_bone_transforms()
	combat_performance.apply(delta)

func set_model_test_mode(mode: int) -> bool:
	if not is_instance_valid(player) or mode!=1:
		return false
	var next_model := attach_character_asset(player,"modular")
	if next_model==null:
		combat_message(tr3("โหลดโมเดลไม่สำเร็จ","Model load failed","模型加载失败"))
		return false
	if is_instance_valid(model_test_root):
		player.remove_child(model_test_root)
		model_test_root.queue_free()
	model_test_root=next_model
	model_test_mode=1
	avatar_bind_rig()
	for part in model_test_placeholder:
		if is_instance_valid(part):
			part.hide()
	avatar_update_animation(0.0,0.0,true)
	refresh_weapon_model()
	return true

func refresh_modular_equipment(slot: String):
	if slot in ARMOR_PARTS and is_instance_valid(player):
		set_model_test_mode(1)

func cycle_model_test():
	set_model_test_mode(1+model_test_mode%(MODEL_TEST_PATHS.size()-1))

func gameplay():
	reset_ui()
	in_training_map = false
	in_obsidian_arena = false
	in_tiger_dungeon = false
	tiger_dungeon = null
	in_leveling_preview = false
	in_japanese_city = false
	leveling_preview = null
	field_environment = null
	field_map = null
	main_city_ground = null
	main_city_dressing = null
	training_map = null
	field_mobs = []
	field_allies = []
	if gm_sandbox_mode:
		progression_debug_override = true
	trade_active = false
	trade_review = false
	trade_other_items = {0:"Survivor shirt",1:{"item":REVIVE_SCROLL,"count":10,"stackable":true},2:"Starter sword"}
	trade_other_balance = 100
	if bag_tab<0 or bag_tab>3:
		bag_tab = 0
	core_combo = 0
	combat_mobs.clear()
	hunt_bosses.clear()
	hunt_clock=0.0
	combat_target = null
	locked_player = null
	follow_player = null
	target_touch_start.clear()
	shop_mode=-1
	shop_session=0
	shop_cash=false
	city_destination=-1
	city_choice=-1
	storage_remote=false
	recent_combat=0.0
	party_leader = character_name
	party_invites.clear()
	social_selected = ""
	friend_filter = 0
	party_filter = 0
	guild_filter = 0
	target_party_names.clear()
	target_whispers.clear()
	combat_energy = 100.0
	combat_cooldowns.clear()
	basic_cooldown = 0.0
	attack_pose = 0.0
	attack_animation_arm=0
	attack_pose_span=0.30
	fist_next_arm=0
	dash_cooldown = 0.0
	dash_left = 0.0
	dash_speed_remaining = 0.0
	perfect_dodge_count = 0
	player_statuses.clear()
	control_immunity.clear()
	motion_duration = 0.0
	motion_attack.clear()
	player_buffs.clear()
	load_support_progress()
	sync_class_skills()
	support_cooldowns.clear()
	support_queue.clear()
	support_allies.clear()
	support_cast_timer = 0.0
	revive_remaining = 0.0
	revive_target = null
	revive_item.clear()
	combat_health = max_health()
	combat_energy = max_mana()
	player_dead = false
	death_remaining = 0.0
	mob_tick_accumulator = 0.0
	load_death_preference()
	riding=false
	survival_elapsed=0.0
	death_gold_lost=0
	world = Node3D.new()
	add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#829aa5")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 0.7
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation_degrees = Vector3(-55,-30,0)
	if legacy_field_fixture:
		mesh(world,Vector3(450,0.2,450),Vector3(0,-0.11,0),Color("#65744c"))
		mesh(world,Vector3(30,0.08,30),Vector3(0,0,0),Color("#a8b7ae"))
		for side in [-1,1]:
			mesh(world,Vector3(30,0.1,0.2),Vector3(0,0.08,side*15),Color("#e5ebc6"))
			mesh(world,Vector3(0.2,0.1,30),Vector3(side*15,0.08,0),Color("#e5ebc6"))
		var rng := RandomNumberGenerator.new()
		rng.seed = 45030
		for kind in range(10):
			var angle := TAU*kind/10.0
			var center := Vector3(cos(angle)*125,0,sin(angle)*125)
			for i in range(11):
				var p := center+Vector3(rng.randf_range(-25,25),0,rng.randf_range(-25,25))
				spawn_mob(p,kind,1.8 if i == 10 else 1.0)
		spawn_mob(Vector3(0,0,-200),10,4.5)
		# Stationary practice targets outside the 30x30 safe zone. Keep the original south target.
		mesh(world,Vector3(8,0.06,24),Vector3(-21,0.02,0),Color("#817b60"))
		spawn_training_dummy(Vector3(-19,0,-9),"AoE Dummy A",0.0,0.0,false)
		spawn_training_dummy(Vector3(-21,0,-9),"AoE Dummy B",0.0,0.0,false)
		spawn_training_dummy(Vector3(-19,0,0),"Armor Dummy",100.0,100.0,false)
		spawn_training_dummy(Vector3(-19,0,9),"Boss Dummy",250.0,250.0,true)
		spawn_training_dummy(Vector3(0,0,19),"Training dummy",0.0,0.0,false)
		spawn_mob(Vector3(12,0,27),0,1.0)
	else:
		main_city_ground = MAIN_CITY.new()
		main_city_ground.name = "MainCityGroundLocked"
		world.add_child(main_city_ground)
		main_city_dressing=MAIN_CITY_DRESSING.new()
		main_city_dressing.name="SafeCityDressingReview"
		main_city_dressing.ground=main_city_ground
		world.add_child(main_city_dressing)
		env.environment = main_city_ground.call("make_environment")
		sun.light_color = Color("#b7c6d2")
		sun.light_energy = 0.55
	legs.clear()
	arms.clear()
	player = Node3D.new()
	world.add_child(player)
	human(player)
	model_test_root=null
	avatar_skeleton=null
	model_test_mode=0
	model_test_placeholder.clear()
	for child in player.get_children():
		if child is Node3D:
			model_test_placeholder.append(child)
	refresh_weapon_model()
	set_model_test_mode(1)
	if legacy_field_fixture:
		spawn_support_ally("Test ally",Vector3(4,0,3),45.0)
		spawn_support_ally("Fallen test ally",Vector3(-4,0,3),0.0)
		spawn_city_shops()
	else:
		player.position = main_city_ground.call("spawn_point")
		player.rotation.y = PI
		yaw = 0.0
		pitch = 0.45
	var map_children := world.get_children()
	field_map = Node3D.new()
	field_map.name = "FieldMap"
	world.add_child(field_map)
	for child in map_children:
		if child is Node3D and child!=player and child!=sun:
			child.reparent(field_map)
	rig = Node3D.new()
	world.add_child(rig)
	camera = Camera3D.new()
	rig.add_child(camera)
	camera.current = true
	camera.far = 500
	active = true
	hud()
	apply_device_graphics()
	if is_instance_valid(game_music) and not game_music.playing:
		game_music.play()
	update_camera()

func switch_training_map(enter: bool, arena: bool = false, frontier: bool = false, japanese: bool = false, tiger: bool = false) -> bool:
	if (arena or frontier or japanese or tiger) and not gm_sandbox_mode:
		return false
	if not active or player_dead or trade_active or trade_request_seconds>0.0 or motion_duration>0.0 or revive_remaining>0.0 or enter==in_training_map or not is_instance_valid(field_map):
		return false
	if enter and (not in_safe_zone(player.position) or recent_combat>0.0):
		combat_message(tr3("เข้าแมพฝึกจากเซฟโซนเมื่อพ้นต่อสู้","Enter from safe zone out of combat","脱战后从安全区进入"))
		return false
	close_hud_menu()
	bag.hide()
	shop_mode = -1
	cancel_pointer_move()
	follow_player = null
	locked_player = null
	combat_target = null
	support_recipient = null
	support_queue.clear()
	core_combo = 0
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	move_id = -1
	touches.clear()
	target_touch_start.clear()
	if is_instance_valid(target_marker):
		target_marker.hide()
	if enter:
		field_mobs = combat_mobs
		field_allies = support_allies
		combat_mobs = []
		support_allies = []
		field_map.hide()
		in_training_map = true
		in_obsidian_arena = arena or tiger
		in_tiger_dungeon = tiger
		in_leveling_preview = frontier or japanese
		in_japanese_city = japanese
		training_map = Node3D.new()
		training_map.name = "SkillTrainingMap"
		world.add_child(training_map)
		var old_world := world
		world = training_map
		if japanese:
			leveling_preview = preload("res://Maps/JapaneseCity/japanese_city_preview.gd").new()
			leveling_preview.name = "JapaneseCityPreview"
			training_map.add_child(leveling_preview)
			for child in old_world.get_children():
				if child is WorldEnvironment:
					field_environment = child.environment
					child.environment = leveling_preview.call("make_environment")
			yaw = 0.0
			pitch = 0.20
		elif frontier:
			leveling_preview = preload("res://ruined_frontier.gd").new()
			leveling_preview.name = "RuinedFrontier"
			training_map.add_child(leveling_preview)
			for kind in range(10):
				for slot in range(11):
					spawn_mob(leveling_preview.call("spawn_point",kind,slot),kind,1.8 if slot==10 else 1.0)
			spawn_mob(leveling_preview.call("surface",0,-190,0.075),10,4.5)
			for child in old_world.get_children():
				if child is WorldEnvironment:
					field_environment = child.environment
					child.environment = leveling_preview.call("make_environment")
			yaw = 0.0
			pitch = 0.20
		elif tiger:
			tiger_dungeon=preload("res://Maps/BossDungeon/tiger_temple_dungeon.gd").new()
			tiger_dungeon.name="TigerTempleDungeon"
			training_map.add_child(tiger_dungeon)
			spawn_tiger_test_bosses()
			for child in old_world.get_children():
				if child is WorldEnvironment:
					field_environment=child.environment
					child.environment=tiger_dungeon.call("make_environment")
			yaw=0.0
			pitch=0.38
		elif arena:
			var arena_scene = preload("res://obsidian_arena.gd").new()
			arena_scene.name = "ObsidianArena"
			training_map.add_child(arena_scene)
		else:
			mesh(world,Vector3(60,0.2,60),Vector3(0,-0.11,0),Color("#696d75"))
			for side in [-1,1]:
				mesh(world,Vector3(60,0.15,0.3),Vector3(0,0.05,side*29.8),Color("#c8a45e"))
				mesh(world,Vector3(0.3,0.15,60),Vector3(side*29.8,0.05,0),Color("#c8a45e"))
			for row in range(3):
				for column in range(3):
					spawn_training_dummy(Vector3(-6+column*3,0,5+row*5),"Skill Dummy "+str(row*3+column+1),0.0,0.0,false)
			spawn_training_dummy(Vector3(10,0,9),"Skill Boss Dummy",250.0,250.0,true)
			spawn_support_ally("Support practice",Vector3(5,0,-3),100.0)
			spawn_support_ally("Revive practice",Vector3(-5,0,-3),0.0)
			support_allies.back().set_meta("training_revive",true)
			var sign := Label3D.new()
			sign.text = tr3("ลานฝึกสกิล","Skill EXP Training","技能训练场")
			sign.position = Vector3(0,3,-6)
			sign.font_size = 52
			sign.pixel_size = 0.014
			sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			world.add_child(sign)
			mesh(world,Vector3(3,0.18,3),TRAINING_CITY_PORTAL,Color("#58bcaf"))
			var portal_sign := Label3D.new()
			portal_sign.text=tr3("จุดเชื่อมกลับเมือง","Town portal","城镇传送门")
			portal_sign.position=TRAINING_CITY_PORTAL+Vector3(0,2.0,0)
			portal_sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			portal_sign.font_size=36
			world.add_child(portal_sign)
		world = old_world
		player.position = Vector3(0,0,28) if tiger else (Vector3(0,0,8) if frontier else Vector3(0,0,2))
		if (frontier or japanese) and is_instance_valid(leveling_preview):
			player.position = leveling_preview.call("walk_position",player.position,player.position)
	else:
		if (in_leveling_preview or in_tiger_dungeon) and field_environment != null:
			for child in world.get_children():
				if child is WorldEnvironment:
					child.environment = field_environment
		field_environment = null
		leveling_preview = null
		in_leveling_preview = false
		in_japanese_city = false
		in_training_map = false
		in_obsidian_arena = false
		in_tiger_dungeon = false
		tiger_dungeon = null
		combat_mobs = field_mobs
		support_allies = field_allies
		field_mobs = []
		field_allies = []
		if is_instance_valid(training_map):
			training_map.hide()
			training_map.queue_free()
		training_map = null
		field_map.show()
		player.position = main_city_ground.call("spawn_point") if is_instance_valid(main_city_ground) else Vector3.ZERO
		if is_instance_valid(main_city_ground):
			player.rotation.y = PI
			yaw = 0.0
	recent_combat = 0.0
	refresh_weapon_model()
	refresh_target_panel()
	refresh_target_map()
	apply_device_graphics()
	update_camera()
	if enter and tiger:
		combat_message(tr3("เข้าสู่ดันบอสวิหารพยัคฆ์","Entered Tiger Temple Dungeon","进入白虎神殿"))
	elif enter and japanese:
		combat_message(tr3("เข้าสู่เมืองญี่ปุ่นร้าง","Entered Japanese City","进入日本废城"))
	elif enter and frontier:
		combat_message(tr3("เข้าสู่ชายแดนเมืองร้าง","Entered Ruined Frontier","进入废墟边境"))
	else:
		combat_message(tr3("เข้าสนามประลองออบซิเดียน","Entered Obsidian Arena","进入黑曜石竞技场") if enter and arena else (tr3("เข้าแมพฝึกสกิล","Entered skill training","进入技能训练场") if enter else tr3("กลับเมือง","Returned to town","返回城镇")))
	return true

func map_walk_limit() -> float:
	if not in_training_map and is_instance_valid(main_city_ground):
		return 249.0
	if in_japanese_city:
		return 249.0
	if in_leveling_preview:
		return 225.0
	if in_tiger_dungeon:
		return 30.4
	if in_obsidian_arena:
		return 19.0
	return 29.0 if in_training_map else 224.0

func constrain_obsidian_walk(previous: Vector3 = Vector3.ZERO):
	if not in_obsidian_arena or not is_instance_valid(player):
		return
	if in_tiger_dungeon and is_instance_valid(tiger_dungeon):
		player.position=tiger_dungeon.call("walk_position",player.position,previous)
		return
	var flat_pos := Vector2(player.position.x,player.position.z).limit_length(19.0)
	for i in range(8):
		var a := (i+0.5)*TAU/8.0
		var brazier := Vector2(cos(a),sin(a))*18.45
		var offset := flat_pos-brazier
		if offset.length()<0.9:
			flat_pos = brazier+(offset.normalized() if offset.length()>0.001 else -brazier.normalized())*0.9
	flat_pos = flat_pos.limit_length(19.0)
	player.position.x = flat_pos.x
	player.position.z = flat_pos.y

func spawn_tiger_test_bosses() -> void:
	var positions: Array[Vector3]=[Vector3(-16,0,-8),Vector3(16,0,-8),Vector3(0,0,-21)]
	var names: Array[String]=["บอสพิษเขียว","บอสลาวา","บอสปีก"]
	for i in range(3):
		spawn_mob(positions[i],10,1.0,true)
		var mob: Node3D=combat_mobs.back()
		mob.name="TigerTestBoss%d"%i
		for child in mob.get_children():
			if child is MeshInstance3D and child.name!="AttackWarning":
				mob.remove_child(child)
				child.queue_free()
		var visual:=BOSS_TEST_VISUAL.new()
		visual.name="BossVisual"
		mob.add_child(visual)
		if not visual.setup(i):
			push_warning("Boss model import failed: "+str(i))
			continue
		mob.set_meta("title",names[i])
		mob.set_meta("max_hp",1000000)
		mob.set_meta("hp",1000000)
		mob.set_meta("test_boss_height",float(visual.target_height))
		mob.set_meta("test_boss_kind",i)
		mob.set_meta("attack_damage",8+i*2)
		var label:=mob.get_node("CombatHP") as Label3D
		label.position.y=float(visual.target_height)+0.45
		label.text=names[i]+"  1000000/1000000"
		label.modulate=Color("#ffe3a1")

func spawn_training_dummy(pos: Vector3, title: String, defense: float, chem_def: float, boss: bool):
	spawn_mob(pos,10 if boss else 0,1.35 if boss else 1.0,true)
	var dummy: Node3D = combat_mobs.back()
	var max_hp := 1000000 if boss else 100000
	dummy.set_meta("title",title)
	dummy.set_meta("max_hp",max_hp)
	dummy.set_meta("hp",max_hp)
	dummy.set_meta("base_def",defense)
	dummy.set_meta("chem_def",chem_def)
	dummy.set_meta("practice_reset",0.0)
	var label := dummy.get_node("CombatHP") as Label3D
	label.text = title+"  "+str(max_hp)+"/"+str(max_hp)
	label.modulate = Color("#ffe3a1")
	mesh(dummy,Vector3(1.5,0.18,1.5),Vector3(0,0.08,0),Color("#bb945c"))

func spawn_mob(pos: Vector3, kind: int, size_factor: float, practice := false):
	var mob := Node3D.new()
	world.add_child(mob)
	mob.position = pos
	var c := Color("#b89a61") if practice else Color.from_hsv(float(kind)/11.0,0.6,0.72)
	if in_leveling_preview and is_instance_valid(leveling_preview):
		leveling_preview.call("infected",mob,kind)
	else:
		mesh(mob,Vector3(0.9+kind*0.04,1.2,0.6),Vector3(0,0.7,0),c,kind%2==0)
		mesh(mob,Vector3(0.65,0.65,0.65),Vector3(0,1.65,0),c.lightened(0.15),true)
		for side in [-1,1]:
			mesh(mob,Vector3(0.25,0.85,0.25),Vector3(side*0.5,0.9,0),c)
	mob.scale = Vector3.ONE*size_factor
	var level := 1 if practice else (100 if kind==10 else (kind+1)*10)
	var profile := reference_mob_profile(level,"world_boss" if kind==10 else ("elite" if size_factor>1.0 else "normal"))
	var max_hp := 300 if practice else int(profile["hp"])
	var title := "Training dummy" if practice else ("WORLD BOSS" if kind==10 else ("ELITE "+str(kind+1) if size_factor>1.0 else "Zombie "+str(kind+1)))
	mob.set_meta("hunt_kind",kind)
	mob.set_meta("max_hp",max_hp)
	mob.set_meta("hp",max_hp)
	mob.set_meta("title",title)
	mob.set_meta("level",level)
	mob.set_meta("spawn_pos",pos)
	mob.set_meta("is_boss",kind==10)
	mob.set_meta("is_elite",kind!=10 and size_factor>1.0)
	mob.set_meta("base_def",0.0 if practice else float(profile["def"]))
	mob.set_meta("chem_def",0.0 if practice else float(profile["def"]))
	mob.set_meta("armor_break",{})
	mob.set_meta("practice",practice)
	mob.set_meta("attack_wait",1.2)
	mob.set_meta("windup",0.0)
	mob.set_meta("strike_radius",5.0 if kind==10 else 2.6)
	mob.set_meta("attack_damage",12 if practice else int(profile["damage"]))
	var label := Label3D.new()
	label.name = "CombatHP"
	if in_leveling_preview:
		label.visibility_range_end = 19 if kind!=10 else 55
		label.pixel_size = 0.006
	label.text = title+"  "+str(max_hp)+"/"+str(max_hp)
	label.position.y = 2.4
	label.font_size = 28
	if not in_leveling_preview:
		label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mob.add_child(label)
	var warning := MeshInstance3D.new()
	warning.name = "AttackWarning"
	var disk := CylinderMesh.new()
	disk.top_radius = float(mob.get_meta("strike_radius"))/size_factor
	disk.bottom_radius = disk.top_radius
	disk.height = 0.015/size_factor
	warning.mesh = disk
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0,0.18,0.1,0.32)
	warning.material_override = mat
	warning.position.y = 0.08/size_factor
	warning.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mob.add_child(warning)
	warning.hide()
	combat_mobs.append(mob)

func make_hud_bar(parent: Control, pos: Vector2, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background",flat(Color("#323c43")))
	bar.add_theme_stylebox_override("fill",flat(color))
	at(parent,bar,pos,Vector2(224,18))
	return bar

func hud_overlay_text(parent: Control, pos: Vector2) -> Label:
	var label := label_at(parent,"",pos,Vector2(224,18))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",12)
	label.add_theme_color_override("font_outline_color",Color.BLACK)
	label.add_theme_constant_override("outline_size",4)
	label.clip_text = true
	return label

func refresh_hud_profile():
	if not is_instance_valid(hud_profile_panel):
		return
	combat_health_label.text = character_name+(" · "+character_faction if not character_faction.is_empty() else "")
	hud_job_label.text = (tr3("ผู้เล่นทั่วไป","Survivor","幸存者") if character_job==0 else str(CORE_JOB_NAMES[character_job]))+"   |   Lv."+str(character_level)
	hud_hp_bar.max_value = max_health()
	hud_hp_bar.value = combat_health
	hud_hp_text.text = "HP "+str(roundi(combat_health))+"/"+str(roundi(max_health()))
	hud_mp_bar.max_value = max_mana()
	hud_mp_bar.value = combat_energy
	combat_energy_label.text = "MP "+str(floori(combat_energy))+"/"+str(roundi(max_mana()))

func quest_summary() -> String:
	if character_job==0:
		return tr3("เปลี่ยนอาชีพ Lv.10","Class change at Lv.10","10级转职")+"\nLv."+str(character_level)+"/10"
	if core_quest_claimed:
		return tr3("เควส Core 1 สำเร็จแล้ว","Core 1 quest completed","核心1任务已完成")
	if character_level<CORE_REQUIRED_LEVEL:
		return tr3("ปลดล็อกเควส Core ที่ Lv.35","Core quest unlocks Lv.35","35级解锁核心任务")
	return tr3("กำจัดมอนสเตอร์ปกติ","Defeat normal monsters","击败普通怪物")+" "+str(core_quest_kills)+"/"+str(CORE_QUEST_KILLS)

func roster_text(names: Array[String], empty: String) -> String:
	if names.is_empty():
		return empty
	return "\n".join(PackedStringArray(names))

func refresh_hud_tracker():
	if not is_instance_valid(hud_tracker_text):
		return
	match hud_tracker_tab:
		0: hud_tracker_text.text = quest_summary()
		1: hud_tracker_text.text = str(target_party_names.size()+1)+"/5  ·  "+character_name+"\n"+roster_text(target_party_names,tr3("ยังไม่มีสมาชิกเพิ่ม","No other members","暂无其他队员"))
		2: hud_tracker_text.text = str(local_guild.get("name",tr3("ยังไม่มีกิลด์","No guild","暂无公会")))
		3: hud_tracker_text.text = str(social_online_count())+"/"+str(target_friend_names.size())+" "+tr3("ออนไลน์","Online","在线")+"\n"+roster_text(target_friend_names,tr3("ยังไม่มีเพื่อน","No friends yet","暂无好友"))
	refresh_quick_quests()

func set_hud_tracker(tab: int):
	hud_tracker_tab = clampi(tab,0,3)
	for i in range(hud_tracker_buttons.size()):
		hud_tracker_buttons[i].add_theme_stylebox_override("normal",flat(Color("#52636b") if i==hud_tracker_tab else Color("#303c43")))
	refresh_hud_tracker()

func hud():
	hud_profile_panel = Panel.new()
	hud_profile_panel.add_theme_stylebox_override("panel",flat(Color(0.08,0.12,0.14,0.84)))
	at(ui,hud_profile_panel,Vector2(8,8),Vector2(240,134))
	combat_health_label = label_at(hud_profile_panel,character_name,Vector2(8,4),Vector2(224,28))
	combat_health_label.add_theme_font_size_override("font_size",19)
	combat_health_label.clip_text = true
	hud_job_label = label_at(hud_profile_panel,"",Vector2(8,31),Vector2(224,23))
	hud_job_label.add_theme_font_size_override("font_size",15)
	hud_hp_bar = make_hud_bar(hud_profile_panel,Vector2(8,57),Color("#bd4947"))
	hud_hp_text = hud_overlay_text(hud_profile_panel,Vector2(8,57))
	hud_mp_bar = make_hud_bar(hud_profile_panel,Vector2(8,80),Color("#417dc5"))
	combat_energy_label = hud_overlay_text(hud_profile_panel,Vector2(8,80))
	exp_bar = make_hud_bar(hud_profile_panel,Vector2(8,103),Color("#c59a3f"))
	exp_label = hud_overlay_text(hud_profile_panel,Vector2(8,103))
	exp_notice = label_at(ui,"",Vector2(8,302),Vector2(240,28))
	exp_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	exp_notice.add_theme_color_override("font_color",Color("#ffe078"))
	exp_notice.add_theme_font_size_override("font_size",14)
	exp_notice.hide()
	refresh_hud_profile()
	refresh_exp_ui()
	hud_tracker = Panel.new()
	hud_tracker.add_theme_stylebox_override("panel",flat(Color(0.08,0.12,0.14,0.76)))
	at(ui,hud_tracker,Vector2(8,148),Vector2(240,230))
	hud_tracker_buttons.clear()
	for i in range(4):
		var button := fixed_button(hud_tracker,"",Vector2(4+i*58,6),Vector2(56,32),func(): set_tracker_focus(true); set_hud_tracker(i))
		button.add_theme_font_size_override("font_size",14)
		button.focus_mode = Control.FOCUS_NONE
		hud_tracker_buttons.append(button)
	var scroll := ScrollContainer.new()
	at(hud_tracker,scroll,Vector2(8,44),Vector2(224,146))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hud_tracker_text = Label.new()
	hud_tracker_text.custom_minimum_size.x = 204
	hud_tracker_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_tracker_text.add_theme_font_size_override("font_size",15)
	var quick := VBoxContainer.new()
	quick.custom_minimum_size.x=206
	quick.add_theme_constant_override("separation",3)
	scroll.add_child(quick)
	quick.add_child(hud_tracker_text)
	build_quick_quests(quick)
	tracker_detail_button=fixed_button(hud_tracker,"",Vector2(8,194),Vector2(224,30),open_tracker_details)
	tracker_detail_button.add_theme_font_size_override("font_size",13)
	tracker_detail_button.focus_mode=Control.FOCUS_NONE
	create_hud_menu_launcher()
	create_hud_buff_display()
	hud_trade_button = null
	refresh_hud_menu_labels()
	set_hud_tracker(0)
	stick = ColorRect.new()
	stick.color = Color(1,1,1,0.18)
	stick.size = Vector2(140,140)
	stick.position = Vector2(90,530)
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(stick)
	knob = ColorRect.new()
	knob.color = Color(1,1,1,0.45)
	knob.size = Vector2(48,48)
	knob.position = Vector2(46,46)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.add_child(knob)
	set_tracker_focus(false)
	var hint := Label.new()
	hint.text = tr3("แตะเลือกเป้าหมาย · PC คลิกเดิน / คลิกซ้ำโจมตี","Tap targets · PC click ground / click target again to attack","点击目标 · PC点击地面移动 / 再次点击攻击")
	hud_control_hint = hint
	hint.position = Vector2(350,675)
	ui.add_child(hint)
	create_combat_hud()
	bag = Panel.new()
	ui.add_child(bag)
	bag.position = Vector2(44,35)
	bag.size = Vector2(1192,650)
	var style := flat(Color(0.94,0.90,0.81,0.80))
	bag.add_theme_stylebox_override("panel",style)
	var theme := Theme.new()
	theme.default_font = ui.theme.default_font
	theme.default_font_size = 18
	for state in ["normal","hover","pressed","focus","disabled"]:
		theme.set_color("font_color" if state == "normal" else "font_"+state+"_color","Button",Color("#292923"))
	theme.set_color("font_color","Label",Color("#292923"))
	theme.set_stylebox("normal","Button",flat(Color("#eee5d1")))
	theme.set_stylebox("hover","Button",flat(Color("#ded7c8")))
	theme.set_stylebox("pressed","Button",flat(Color("#aaa9a5")))
	bag.theme = theme
	hud_menu_panel = Panel.new()
	hud_menu_panel.theme = theme
	hud_menu_panel.add_theme_stylebox_override("panel",flat(Color(0.94,0.90,0.81,0.95)))
	at(ui,hud_menu_panel,Vector2(280,160),Vector2(720,400))
	hud_menu_panel.hide()
	draw_bag()
	bag.hide()
	create_gm_ui()
	create_death_ui()
	refresh_responsive_layout(true)

# Layout uses the full game viewport and never crops or splits the 3D world.
# The design canvases keep touch controls at usable proportions in either orientation.
func place_scaled(control: Control, pos: Vector2, factor: float):
	if not is_instance_valid(control):
		return
	control.scale = Vector2.ONE*factor
	control.position = pos

func fit_centered(control: Control, design: Vector2, extent: Vector2):
	if not is_instance_valid(control):
		return
	var factor := minf(1.0,minf((extent.x-16.0)/design.x,(extent.y-16.0)/design.y))
	factor = maxf(0.05,factor)
	place_scaled(control,(extent-design*factor)*0.5,factor)

func refresh_responsive_layout(force := false):
	if not is_instance_valid(ui):
		return
	var win := get_window()
	if DisplayServer.get_name()!="headless" and win.size.x>0 and win.size.y>0:
		var base := Vector2i(720,1280) if win.size.y>win.size.x else Vector2i(1280,720)
		if win.content_scale_size!=base:
			win.content_scale_size = base
	var extent := get_viewport().get_visible_rect().size
	if DisplayServer.get_name()=="headless":
		extent = Vector2(1280,720)
	if extent.x<=0.0 or extent.y<=0.0 or (not force and extent.is_equal_approx(responsive_size)):
		return
	responsive_size = extent
	if is_instance_valid(profile_layout_root) and profile_layout_root.is_inside_tree():
		fit_centered(profile_layout_root,Vector2(1280,720),extent)
	if active and is_instance_valid(bag) and bag.is_inside_tree():
		apply_gameplay_layout(extent)

func layout_trade_prompt(extent: Vector2):
	if not is_instance_valid(trade_request_panel):
		return
	var design := Vector2(440,132) if trade_request_incoming else Vector2(440,204)
	var factor := minf(1.0,minf((extent.x-16.0)/design.x,(extent.y-16.0)/design.y))
	var pos := (extent-design*factor)*0.5
	if not trade_request_incoming and extent.x>=extent.y:
		pos.y = 152.0*minf(extent.x/1280.0,extent.y/720.0)
	place_scaled(trade_request_panel,pos,factor)

func apply_gameplay_layout(extent: Vector2):
	if not is_instance_valid(bag) or extent.x<=0.0 or extent.y<=0.0:
		return
	layout_portrait = extent.y>extent.x
	var w := extent.x
	var h := extent.y
	var k := minf(w/720.0,h/1280.0) if layout_portrait else minf(w/1280.0,h/720.0)
	var left_scale := k*0.95 if layout_portrait else k
	# Cancel gestures when an orientation change moves the controls.
	touches.clear()
	target_touch_start.clear()
	move_id = -1
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	pinch = 0.0
	mouse_world_pending = false
	mouse_orbit_active = false
	inventory_drag_id = -1
	inventory_mouse_drag = false
	combat_hud.size = extent
	place_scaled(hud_profile_panel,Vector2(8,8)*k,left_scale)
	place_scaled(hud_tracker,Vector2(8,148)*k,left_scale)
	place_scaled(exp_notice,Vector2(8,386)*k,k)
	place_scaled(target_panel,Vector2((w-240.0*k)*0.5,8*k),k)
	place_scaled(target_minimap,Vector2(w-158*k,8*k),k)
	for i in range(target_lock_buttons.size()):
		place_scaled(target_lock_buttons[i],Vector2(w-(158.0-i*77.0)*k,158*k),k)
	if layout_portrait:
		place_scaled(hud_menu_toggle,Vector2(w-128*k,230*k),k)
		place_scaled(hud_menu_grid,Vector2(w-248*k,270*k),k)
		var buff_top := hud_tracker.position.y+hud_tracker.size.y*left_scale+8*k
		for i in range(hud_buff_tiles.size()):
			place_scaled(hud_buff_tiles[i],Vector2(8*k+(i%4)*60*left_scale,buff_top+floori(float(i)/4.0)*44*left_scale),left_scale)
		place_scaled(exp_notice,Vector2(8*k,buff_top+180*left_scale),left_scale)
		place_scaled(stick,Vector2(52*k,h-230*k),k*1.12)
		for i in range(combat_buttons.size()):
			place_scaled(combat_buttons[i],Vector2(w-(336-(i%4)*82)*k,h-(180-floori(float(i)/4.0)*90)*k),k)
			place_scaled(combat_slot_labels[i],Vector2(w-(336-(i%4)*82)*k,h-(104-floori(float(i)/4.0)*90)*k),k)
		place_scaled(basic_button,Vector2(w-120*k,h-290*k),k)
		place_scaled(dash_buttons[0],Vector2(w-120*k,h-362*k),k)
		place_scaled(support_toggle,Vector2(w-214*k,h-290*k),k)
		place_scaled(core_hud_label,Vector2(w-310*k,h-330*k),k)
		place_scaled(dash_speed_label,Vector2(w-300*k,h-398*k),k)
		place_scaled(support_status,Vector2(8*k,buff_top+210*left_scale),left_scale)
		hud_control_hint.hide()
		var support_factor := minf(k,(w-16*k)/968.0)
		place_scaled(support_panel,Vector2((w-968*support_factor)*0.5,h-460*k),support_factor)
	else:
		place_scaled(hud_menu_toggle,Vector2(w*0.85-120*k,8*k),k)
		place_scaled(hud_menu_grid,Vector2(w*0.85-248*k,48*k),k)
		for i in range(hud_buff_tiles.size()):
			place_scaled(hud_buff_tiles[i],Vector2(w*0.2+(8+(i%4)*62)*k,(8+floori(float(i)/4.0)*44)*k),k)
		place_scaled(stick,Vector2(90*k,h-190*k),k)
		for i in range(combat_buttons.size()):
			place_scaled(combat_buttons[i],Vector2(w-(340-(i%4)*82)*k,h-(185-floori(float(i)/4.0)*90)*k),k)
			place_scaled(combat_slot_labels[i],Vector2(w-(340-(i%4)*82)*k,h-(109-floori(float(i)/4.0)*90)*k),k)
		place_scaled(basic_button,Vector2(w-150*k,h-296*k),k)
		place_scaled(dash_buttons[0],Vector2(w-150*k,h-370*k),k)
		place_scaled(support_toggle,Vector2(w-404*k,h-185*k),k)
		place_scaled(core_hud_label,Vector2(w-330*k,h-238*k),k)
		place_scaled(dash_speed_label,Vector2(w-330*k,h-402*k),k)
		place_scaled(support_status,Vector2(w*0.2+8*k,200*k),k)
		place_scaled(hud_control_hint,Vector2(350*k,h-45*k),k)
		hud_control_hint.show()
		place_scaled(support_panel,Vector2((w-968*k)*0.5+114*k,152*k),k)
	place_scaled(combat_status,Vector2((w-580*k)*0.5,h-(382 if layout_portrait else 110)*k),k)
	place_scaled(revive_label,Vector2((w-400*k)*0.5,h*0.58),k)
	place_scaled(revive_bar,Vector2((w-400*k)*0.5,h*0.58+32*k),k)
	responsive_size = extent
	var design := Vector2(704,1200) if layout_portrait else Vector2(1192,650)
	bag.size = design
	fit_centered(bag,design,extent)
	if is_instance_valid(bag_content):
		layout_split_bag()
	var menu_design := Vector2(704,1100) if layout_portrait and hud_menu_kind in [1,2,6,7] else Vector2(720,400)
	hud_menu_panel.size = menu_design
	fit_centered(hud_menu_panel,menu_design,extent)
	if hud_menu_open():
		draw_hud_menu()
	if is_instance_valid(gm_panel):
		if layout_portrait:
			fit_centered(gm_panel,Vector2(382,590),extent)
		else:
			place_scaled(gm_panel,Vector2(w-550*k,94*k),k)
	if is_instance_valid(death_overlay):
		death_overlay.size = extent
		place_scaled(death_panel,(extent-Vector2(420,310)*k)*0.5,k)
		if layout_portrait:
			place_scaled(death_chat_panel,Vector2((w-398*k)*0.5,h*0.5+165*k),k)
			place_scaled(death_shop_panel,Vector2((w-400*k)*0.5,h*0.5-475*k),k)
		else:
			place_scaled(death_chat_panel,Vector2(18*k,h-260*k),k)
			place_scaled(death_shop_panel,Vector2(w-416*k,(h-310*k)*0.5),k)
	layout_trade_prompt(extent)
	if is_instance_valid(camera):
		camera.keep_aspect = Camera3D.KEEP_WIDTH if layout_portrait else Camera3D.KEEP_HEIGHT
	register_editable_hud()
	apply_hud_custom()
	if hud_editing:
		hud_edit_touches.clear()
		hud_edit_mouse=false
		hud_edit_last_distance=0.0
		build_hud_editor()

func flat(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_border_width_all(1)
	style.border_color = Color(0.35,0.35,0.32,0.35)
	return style

func tr3(th: String, en: String, cn: String) -> String:
	return [th,en,cn][bag_lang]

func at(parent: Control, child: Control, pos: Vector2, extent: Vector2):
	parent.add_child(child)
	child.position = pos
	child.size = extent

func fixed_button(parent: Control, text: String, pos: Vector2, extent: Vector2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	b.clip_text = true
	at(parent,b,pos,extent)
	return b

func label_at(parent: Control, text: String, pos: Vector2, extent: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	at(parent,l,pos,extent)
	return l

func change_tab(tab: int):
	if tab<0 or tab>3:
		return
	if tab==1 and not can_open_storage():
		open_city_picker(4,true)
		return
	shop_mode=-1
	shop_session=0
	shop_cash=false
	if tab!=1:
		storage_remote=false
	bag_tab = tab
	selected = -1
	selected_equip = ""
	storage_selected = -1
	draw_bag()

func change_lang(lang: int):
	bag_lang = lang
	refresh_hud_menu_labels()
	refresh_hud_profile()
	refresh_hud_tracker()
	refresh_exp_ui()
	if target_lock_buttons.size()==2:
		target_lock_buttons[0].text = tr3("ล็อกมอน","Mob","锁怪")
		target_lock_buttons[1].text = tr3("ล็อกคน","Player","锁人")
	if is_instance_valid(hud_control_hint):
		hud_control_hint.text = tr3("แตะเลือกเป้าหมาย · PC คลิกเดิน / คลิกซ้ำโจมตี","Tap targets · PC click ground / click target again to attack","点击目标 · PC点击地面移动 / 再次点击攻击")
	if target_actions.size() == 5:
		var names := [tr3("เพิ่มเพื่อน","Friend","好友"),tr3("ชวนตี้","Party","组队"),tr3("กระซิบ","Whisper","私聊"),tr3("ขอแลกเปลี่ยน","Trade request","请求交易"),tr3("วิ่งตาม","Follow","跟随")]
		for i in range(5):
			target_actions[i].text = names[i]
	refresh_combat_slots()
	refresh_target_panel()
	draw_bag()
	if hud_menu_open():
		draw_hud_menu()

func draw_bag():
	inventory_preview_motion.clear()
	inventory_model=null
	if skill_demo_tween != null and skill_demo_tween.is_valid():
		skill_demo_tween.kill()
	skill_demo_fx = null
	inventory_drag_id = -1
	inventory_mouse_drag = false
	for child in bag.get_children():
		bag.remove_child(child)
		child.queue_free()
	bag_content = Control.new()
	at(bag,bag_content,Vector2.ZERO,bag.size)
	if trade_active:
		draw_trade()
		layout_split_bag()
		return
	if shop_mode>=0:
		draw_city_service()
		layout_split_bag()
		return
	var tabs := [tr3("กระเป๋า","Bag","背包"),tr3("คลังเก็บของ","Storage","仓库"),tr3("ข้อมูลตัวละคร","Character","角色"),tr3("สกิล","Skills","技能")]
	for i in range(4):
		var b := fixed_button(bag_content,tabs[i],Vector2(18+i*170,14),Vector2(164,46),func(): change_tab(i))
		if bag_tab == i:
			b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	for i in range(3):
		var b := fixed_button(bag_content,["TH","EN","CN"][i],Vector2(895+i*65,14),Vector2(58,46),func(): change_lang(i))
		if bag_lang == i:
			b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	var close := fixed_button(bag_content,"X",Vector2(1102,14),Vector2(70,46),toggle_bag)
	close.add_theme_stylebox_override("normal",flat(Color("#b94141")))
	close.add_theme_color_override("font_color",Color.WHITE)
	if bag_tab == 0:
		draw_inventory()
	elif bag_tab == 1:
		draw_storage()
	elif bag_tab == 2:
		draw_character_info()
	else:
		draw_skills()
	label_at(bag_content,tr3("เงิน: ","Gold: ","金币: ")+str(gold)+"     Cash (Test): "+str(test_cash)+"     Bonus Cash: 0",Vector2(22,600),Vector2(850,38))
	layout_split_bag()

func refresh_hud_menu_labels():
	var names := [tr3("ร้านค้า","Shop","商店"),tr3("เควส","Quest","任务"),tr3("โซเชียล","Social","社交"),tr3("แผนที่","Map","地图"),tr3("จัดอันดับ","Ranking","排行"),tr3("ประกาศ","Notices","公告"),tr3("ตั้งค่า","Settings","设置")]
	for i in range(hud_menu_buttons.size()):
		set_menu_icon_caption(hud_menu_buttons[i],names[i])
	set_menu_icon_caption(hud_bag_button,tr3("กระเป๋า","Bag","背包"))
	if is_instance_valid(hud_menu_toggle):
		hud_menu_toggle.text = "X" if hud_menu_expanded else tr3("≡ เมนู","≡ Menu","≡ 菜单")
	var tracker_names := [tr3("เควส","Quest","任务"),tr3("ปาร์ตี้","Party","队伍"),tr3("กิลด์","Guild","公会"),tr3("เพื่อน","Friends","好友")]
	for i in range(hud_tracker_buttons.size()):
		if is_instance_valid(hud_tracker_buttons[i]):
			hud_tracker_buttons[i].text = tracker_names[i]

# The 20% columns are layout guides only; the 3D world stays full-screen.
func menu_icon_texture(index: int) -> Texture2D:
	var paths := [
		"M7 11h18v16H7z M12 11V7h8v4 M10 16h12",
		"M5 12l4-6h14l4 6v15H5z M5 12h22 M11 27v-9h10v9",
		"M9 5h10l6 6v17H9z M19 5v6h6 M13 15h8 M13 20h8",
		"M11 17a5 5 0 1 0 0-10 5 5 0 1 0 0 10 M3 27v-3q8-10 16 0v3 M22 8a4 4 0 0 1 0 8 M22 19q6 1 7 8",
		"M4 9l8-4 8 4 8-4v20l-8 4-8-4-8 4z M12 5v20 M20 9v20",
		"M5 27V17h6v10 M13 27V5h6v22 M21 27V12h6v15",
		"M5 13h7l12-7v20l-12-7H5z M10 19l3 9 M28 12v8",
		"M16 4l12 5v9q-2 8-12 12Q6 26 4 18V9z M10 16l4 4 8-9",
		"M16 5v5 M16 22v5 M5 16h5 M22 16h5 M8 8l4 4 M20 20l4 4 M24 8l-4 4 M12 20l-4 4 M16 10a6 6 0 1 0 0 12a6 6 0 1 0 0-12"
	]
	var image := Image.new()
	var svg: String = '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32"><path d="'+str(paths[index])+'" fill="none" stroke="#eee3ca" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>'
	if image.load_svg_from_string(svg)==OK:
		return ImageTexture.create_from_image(image)
	return null

func set_menu_icon_caption(button: Button, caption: String):
	if not is_instance_valid(button):
		return
	button.tooltip_text = caption
	var label := button.get_node_or_null("MenuCaption") as Label
	if label!=null:
		label.text = caption

func create_menu_icon(index: int, caption: String, action: Callable) -> Button:
	var button := fixed_button(hud_menu_grid,"",Vector2((index%3)*80,floori(float(index)/3.0)*66),Vector2(76,62),action)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_stylebox_override("normal",flat(Color(0.08,0.13,0.16,0.86)))
	button.add_theme_stylebox_override("hover",flat(Color("#42545c")))
	var picture := TextureRect.new()
	picture.texture = menu_icon_texture(index)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(button,picture,Vector2(22,4),Vector2(32,32))
	var label := label_at(button,caption,Vector2(2,37),Vector2(72,23))
	label.name = "MenuCaption"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.add_theme_font_size_override("font_size",13)
	button.tooltip_text = caption
	return button

func create_hud_menu_launcher():
	hud_menu_expanded = false
	hud_menu_toggle = fixed_button(ui,tr3("≡ เมนู","≡ Menu","≡ 菜单"),Vector2(968,8),Vector2(120,36),toggle_hud_menu_grid)
	hud_menu_toggle.focus_mode = Control.FOCUS_NONE
	hud_menu_toggle.add_theme_stylebox_override("normal",flat(Color(0.08,0.13,0.16,0.9)))
	hud_menu_grid = Control.new()
	hud_menu_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(ui,hud_menu_grid,Vector2(840,48),Vector2(240,198))
	hud_bag_button = create_menu_icon(0,tr3("กระเป๋า","Bag","背包"),toggle_bag)
	hud_menu_buttons.clear()
	for kind in range(7):
		var cell := kind+1 if kind<6 else 8
		hud_menu_buttons.append(create_menu_icon(cell,"",func(): open_hud_menu(kind)))
	hud_menu_grid.hide()

func set_hud_menu_expanded(expanded: bool):
	hud_menu_expanded = expanded
	if is_instance_valid(hud_menu_grid):
		hud_menu_grid.visible = expanded
	if is_instance_valid(hud_menu_toggle):
		hud_menu_toggle.text = "X" if expanded else tr3("≡ เมนู","≡ Menu","≡ 菜单")

func toggle_hud_menu_grid():
	if not active or player_dead or trade_active or trade_request_seconds>0.0:
		return
	if bag.visible or hud_menu_open():
		return
	set_hud_menu_expanded(not hud_menu_expanded)

func create_hud_buff_display():
	hud_buff_tiles.clear()
	hud_buff_labels.clear()
	for i in range(16):
		var tile := Panel.new()
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_theme_stylebox_override("panel",flat(Color(0.14,0.24,0.21,0.86)))
		at(ui,tile,Vector2(264+(i%4)*62,8+floori(float(i)/4.0)*44),Vector2(58,40))
		var l := label_at(tile,"",Vector2(1,1),Vector2(56,38))
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size",12)
		l.clip_text = true
		hud_buff_tiles.append(tile)
		hud_buff_labels.append(l)
		tile.hide()

func refresh_hud_buffs():
	var entries: Array = []
	for key in player_buffs:
		entries.append([str(key),float(player_buffs[key].get("remaining",0.0))])
	for key in player_statuses:
		entries.append([str(key),float(player_statuses[key])])
	if dash_speed_remaining>0.0:
		entries.append(["Dash",dash_speed_remaining])
	for key in survival.get("potions",{}):
		entries.append(["Potion "+str(key),float(survival["potions"][key].get("remaining",0.0))])
	if float(survival.get("exp_remaining",0.0))>0.0:
		entries.append(["EXP x"+str(survival.get("exp_multiplier",1)),float(survival["exp_remaining"])])
	for i in range(hud_buff_tiles.size()):
		if not is_instance_valid(hud_buff_tiles[i]):
			continue
		if i>=entries.size():
			hud_buff_tiles[i].hide()
		else:
			var seconds := ceili(float(entries[i][1]))
			hud_buff_labels[i].text = str(entries[i][0])+"\n"+"%02d:%02d" % [floori(float(seconds)/60.0),seconds%60]
			hud_buff_tiles[i].show()

func hud_menu_open() -> bool:
	return is_instance_valid(hud_menu_panel) and hud_menu_panel.visible

func close_hud_menu():
	hud_menu_kind = -1
	if is_instance_valid(hud_menu_panel):
		hud_menu_panel.hide()

func open_hud_menu(kind: int):
	if not active or player_dead or trade_active or trade_request_seconds>0.0 or kind<0 or kind>7:
		return
	set_hud_menu_expanded(false)
	if kind==0:
		if hud_menu_open() and hud_menu_kind==0:
			close_hud_menu()
		else:
			open_city_picker()
		return
	if hud_menu_open() and hud_menu_kind==kind:
		close_hud_menu()
		return
	if bag.visible:
		bag.hide()
	if is_instance_valid(gm_panel):
		gm_panel.hide()
	if is_instance_valid(support_panel):
		support_panel.hide()
	cancel_revive()
	cancel_pointer_move()
	mouse_world_pending = false
	mouse_orbit_active = false
	touches.clear()
	target_touch_start.clear()
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	move_id = -1
	pinch = 0.0
	hud_menu_kind = kind
	hud_menu_panel.show()
	draw_hud_menu()

func draw_hud_menu():
	if not hud_menu_open():
		return
	for child in hud_menu_panel.get_children():
		hud_menu_panel.remove_child(child)
		child.queue_free()
	hud_menu_content = Control.new()
	at(hud_menu_panel,hud_menu_content,Vector2.ZERO,hud_menu_panel.size)
	var titles := [tr3("ร้านค้า","Shop","商店"),tr3("เควส","Quest","任务"),tr3("โซเชียล","Social","社交"),tr3("แผนที่","Map","地图"),tr3("จัดอันดับ","Ranking","排行"),tr3("ประกาศจากเซิร์ฟเวอร์","Server notices","服务器公告"),tr3("ตั้งค่า","Settings","设置"),tr3("ระบบเอาชีวิตรอด","Survival services","生存服务")]
	var design := Vector2(704,1100) if layout_portrait and hud_menu_kind in [1,2,6,7] else Vector2(720,400)
	hud_menu_panel.size = design
	hud_menu_content.size = design
	fit_centered(hud_menu_panel,design,responsive_size if responsive_size.x>0 else get_viewport().get_visible_rect().size)
	var heading := label_at(hud_menu_content,titles[hud_menu_kind],Vector2(16,10),Vector2(400,38))
	heading.add_theme_font_size_override("font_size",23)
	for i in range(3):
		fixed_button(hud_menu_content,["TH","EN","CN"][i],Vector2(474+i*54,12),Vector2(50,34),func(): change_lang(i))
	var close := fixed_button(hud_menu_content,"X",Vector2(646,10),Vector2(58,38),func():
		if hud_menu_kind==0 and city_choice>=0 and city_prompt_from_bag:
			cancel_city_prompt()
		else:
			close_hud_menu())
	close.add_theme_stylebox_override("normal",flat(Color("#b94141")))
	close.add_theme_color_override("font_color",Color.WHITE)
	match hud_menu_kind:
		0: draw_city_picker(hud_menu_content)
		1: draw_hud_quest()
		2: draw_hud_social()
		3: draw_hud_world_map()
		4: label_at(hud_menu_content,tr3("ระบบจัดอันดับออนไลน์ยังไม่เปิด","Online ranking not yet available","在线排行尚未开放"),Vector2(16,70),Vector2(688,60))
		5: label_at(hud_menu_content,tr3("ยังไม่มีประกาศจากเซิร์ฟเวอร์","No server announcements available","暂无服务器公告"),Vector2(16,70),Vector2(688,60))
		6: draw_hud_settings()
		7: draw_survival()

func draw_hud_world_map():
	if not in_training_map and is_instance_valid(main_city_ground):
		label_at(hud_menu_content,tr3("เมืองหลัก · 500 × 500 · พื้นเมืองอนุมัติแล้ว\nเหนือ: วาร์ป · ตะวันออก: ร้านค้า\nตะวันตก: ตลาด · ใต้: กิลด์","Main city · 500 × 500 · locked ground\nNorth: portals · East: shops\nWest: market · South: guild","主城 · 500 × 500 · 地形已锁定"),Vector2(16,76),Vector2(688,115))
		if gm_sandbox_mode:
			fixed_button(hud_menu_content,tr3("ทดสอบดันบอสวิหารพยัคฆ์","Explore Tiger Temple Dungeon","探索白虎神殿"),Vector2(16,208),Vector2(688,52),func(): switch_training_map(true,false,false,false,true))
		return
	if in_japanese_city:
		label_at(hud_menu_content,tr3("เมืองญี่ปุ่นร้าง · 500 × 500 · สำรวจ GM","Japanese City · 500 × 500 · GM exploration","日本废城 · 500 × 500 · GM探索"),Vector2(16,76),Vector2(688,55))
		fixed_button(hud_menu_content,tr3("กลับเมือง","Return to town","返回城镇"),Vector2(16,150),Vector2(688,60),func(): switch_training_map(false))
		return
	if in_leveling_preview:
		label_at(hud_menu_content,tr3("ชายแดนเมืองร้าง · 450 × 450 เมตร · แมพสำรวจ GM","Ruined Frontier · 450 × 450 m · GM exploration","废墟边境 · 450 × 450 米 · GM探索"),Vector2(16,65),Vector2(688,45))
		var overview := ColorRect.new()
		overview.color = Color("#343b47")
		at(hud_menu_content,overview,Vector2(16,112),Vector2(240,240))
		var safe_dot := ColorRect.new()
		safe_dot.color = Color("#7bcfff")
		at(overview,safe_dot,Vector2(112,112),Vector2(16,16))
		for i in range(10):
			var a := i*TAU/10+PI/10
			var rad := 72.0 if i in [0,1,8,9] else (118.0 if i in [2,3,6,7] else 154.0)
			var region_dot := ColorRect.new()
			region_dot.color = Color("#ccad72")
			at(overview,region_dot,Vector2(116,116)+Vector2(cos(a),sin(a))*rad*240.0/450.0,Vector2(8,8))
		var boss_dot := ColorRect.new()
		boss_dot.color = Color("#e56279")
		at(overview,boss_dot,Vector2(114,13),Vector2(12,12))
		var pos_dot := ColorRect.new()
		pos_dot.color = Color.WHITE
		at(overview,pos_dot,Vector2(117,117)+Vector2(player.position.x,player.position.z)*240.0/450.0,Vector2(6,6))
		label_at(hud_menu_content,tr3("เหนือ: ศูนย์กักกันต้องห้าม (ฉากหลัง)\nจุดทอง: ลานเก็บเลเวล\nจุดฟ้า: Safe Zone","North: forbidden quarantine complex\nGold: leveling courts\nBlue: sanctuary","北方：禁地（远景）\n金色：练级区域\n蓝色：安全区"),Vector2(274,115),Vector2(422,110))
		fixed_button(hud_menu_content,tr3("อัปเดตตำแหน่ง","Refresh map","刷新地图"),Vector2(274,235),Vector2(414,45),draw_hud_menu)
		fixed_button(hud_menu_content,tr3("กลับเมือง","Return to town","返回城镇"),Vector2(274,292),Vector2(414,55),func(): switch_training_map(false))
		return
	if in_tiger_dungeon:
		label_at(hud_menu_content,tr3("ดันบอสวิหารพยัคฆ์ · ลานต่อสู้ 64 เมตร","Tiger Temple Dungeon · 64 m arena","白虎神殿 · 64 米"),Vector2(16,76),Vector2(688,55))
		fixed_button(hud_menu_content,tr3("กลับเมือง","Return to town","返回城镇"),Vector2(16,150),Vector2(688,60),func(): switch_training_map(false))
		return
	if in_obsidian_arena:
		label_at(hud_menu_content,tr3("สนามประลองออบซิเดียน · สำรวจพื้นที่ 38 เมตร","Obsidian Arena · 38 m exploration area","黑曜石竞技场 · 38 米探索区域"),Vector2(16,76),Vector2(688,55))
		fixed_button(hud_menu_content,tr3("กลับเมือง","Return to town","返回城镇"),Vector2(16,150),Vector2(688,60),func(): switch_training_map(false))
		return
	if in_training_map:
		label_at(hud_menu_content,tr3("แมพฝึกสกิล 60 × 60 · ไม่มี EXP ตัวละครหรือของดรอป","Skill Training 60 × 60 · Skill EXP only","技能训练场 60 × 60 · 仅技能经验"),Vector2(16,76),Vector2(688,55))
		fixed_button(hud_menu_content,tr3("กลับเมือง","Return to town","返回城镇"),Vector2(16,150),Vector2(688,60),func(): switch_training_map(false))
		return
	var field := ColorRect.new()
	field.color = Color("#53664c")
	at(hud_menu_content,field,Vector2(16,70),Vector2(300,300))
	field.clip_contents = true
	var safe := ColorRect.new()
	safe.color = Color("#a8b7ae")
	at(field,safe,Vector2(140,140),Vector2(20,20))
	for mob in combat_mobs:
		if not is_live_mob(mob):
			continue
		var dot := ColorRect.new()
		dot.color = Color("#e66a59")
		at(field,dot,Vector2(150,150)+Vector2(mob.position.x,mob.position.z)*(300.0/450.0)-Vector2(2,2),Vector2(4,4))
	var marker := ColorRect.new()
	marker.color = Color("#fff0a0")
	at(field,marker,Vector2(150,150)+Vector2(player.position.x,player.position.z)*(300.0/450.0)-Vector2(4,4),Vector2(8,8))
	label_at(hud_menu_content,"450 × 450 m\nSafe Zone 30 × 30 m\n"+tr3("ตำแหน่งของคุณ: ","Your position: ","你的位置：")+str(roundi(player.position.x))+", "+str(roundi(player.position.z)),Vector2(338,86),Vector2(360,100))
	fixed_button(hud_menu_content,tr3("อัปเดตตำแหน่ง","Refresh map","刷新地图"),Vector2(338,194),Vector2(350,42),draw_hud_menu)
	var training_button := fixed_button(hud_menu_content,tr3("เข้าแมพฝึกสกิล","Enter skill training","进入技能训练场"),Vector2(338,242),Vector2(350,42),func(): switch_training_map(true))
	training_button.disabled = not in_safe_zone(player.position) or recent_combat>0.0
	if gm_sandbox_mode:
		var arena_button := fixed_button(hud_menu_content,tr3("ทดสอบสนามประลอง","Explore Obsidian Arena","探索黑曜石竞技场"),Vector2(338,290),Vector2(350,42),func(): switch_training_map(true,true))
		arena_button.disabled = training_button.disabled
		var frontier_button := fixed_button(hud_menu_content,tr3("ทดสอบแมพเวลเมืองร้าง","Explore Ruined Frontier","探索废墟边境"),Vector2(338,338),Vector2(350,48),func(): switch_training_map(true,false,true))
		frontier_button.disabled = training_button.disabled

func draw_hud_settings():
	draw_device_settings()

func draw_hud_shop():
	var p := hud_menu_content
	label_at(p,"Gold: "+str(gold)+"   |   Combat Core Lv.35+",Vector2(16,56),Vector2(680,30))
	if character_job==0:
		label_at(p,tr3("ร้าน Core เปิดหลังเปลี่ยนอาชีพ","Core shop opens after class change","转职后开放核心商店"),Vector2(16,105),Vector2(680,40))
		return
	for i in range(5):
		var tier := int(CORE_LEVELS[i])
		var y := 91+i*49
		label_at(p,core_item_name(character_job,tier)+"  ·  "+str(roundi(core_multiplier(tier)*100.0))+"%  ·  SP "+str(tier),Vector2(16,y),Vector2(430,42))
		if CORE_PRICES.has(tier):
			var buy := fixed_button(p,tr3("ซื้อ ","Buy ","购买 ")+str(CORE_PRICES[tier]),Vector2(470,y),Vector2(226,42),func(): buy_core(tier))
			buy.disabled = not core_access() or character_level<CORE_REQUIRED_LEVEL or gold<int(CORE_PRICES[tier])
		else:
			label_at(p,tr3("ดรอป Elite","Elite drop","精英掉落") if tier==7 else tr3("ดรอป Boss","Boss drop","首领掉落"),Vector2(470,y),Vector2(226,42))
	label_at(p,core_status if not core_status.is_empty() else tr3("ซื้อได้ในเซฟโซน · ขั้น 13–25 ยังไม่เปิด","Buy in safe zone · Tiers 13–25 locked","安全区购买 · 13–25阶未开放"),Vector2(16,346),Vector2(680,40))

func draw_hud_quest():
	draw_full_quest_page()

func draw_hud_social():
	draw_social_page()

const INVENTORY_SLOT := 64.0

# Equipment retains individual slots; consumables/materials use count-bearing records.
# Legacy string inventory entries remain readable.
func item_name(entry: Variant) -> String:
	if entry is Dictionary:
		return str(entry.get("item",""))
	return str(entry)

func item_stackable(entry: Variant) -> bool:
	if entry is Dictionary and entry.has("stackable"):
		return bool(entry["stackable"])
	var name := item_name(entry).to_lower()
	if name.begins_with("armor salvage t") or name.ends_with(" stone") or name.ends_with(" protection") or name.ends_with(" luck"):
		return true
	if TEST_WEAPONS.has(item_name(entry)) or not normal_equipment_data(item_name(entry)).is_empty() or not core_item_data(item_name(entry)).is_empty():
		return false
	return not name.is_empty() and not (name.contains("sword") or name.contains("shirt") or name.contains("armor") or name.contains("helmet") or name.contains("gloves") or name.contains("boots") or name.contains("pants") or name.contains("weapon") or name.contains("fashion") or name.contains("cloak") or name.contains("mask") or name.contains("ring") or name.contains("bow") or name.contains("gun") or name.contains("hammer") or name.contains("gauntlet"))

func item_bound(entry: Variant) -> bool:
	return entry is Dictionary and (bool(entry.get("bound",false)) or bool(entry.get("locked",false)) or bool(entry.get("character_bound",false)))

func item_count(entry: Variant) -> int:
	if item_name(entry).is_empty():
		return 0
	return clampi(int(entry.get("count",1)),1,STACK_MAX if item_stackable(entry) else 1) if entry is Dictionary else 1

func item_with_count(entry: Variant, amount: int) -> Variant:
	if not item_stackable(entry):
		return entry.duplicate(true) if entry is Dictionary else entry
	var record: Dictionary = entry.duplicate(true) if entry is Dictionary else {"item":item_name(entry),"stackable":true}
	record["count"] = amount
	return record

func item_stack_key(entry: Variant) -> String:
	var record: Dictionary = item_with_count(entry,1) if item_stackable(entry) else {}
	return JSON.stringify(record,"",true)

func same_stack(a: Variant, b: Variant) -> bool:
	return item_stackable(a) and item_stackable(b) and item_stack_key(a)==item_stack_key(b)

func item_total(items: Dictionary, name: String) -> int:
	var total := 0
	for entry in items.values():
		if item_name(entry)==name:
			total += item_count(entry)
	return total

func take_item_count(items: Dictionary, index: int, amount: int) -> bool:
	if not items.has(index) or amount<=0 or item_count(items[index])<amount:
		return false
	var left := item_count(items[index])-amount
	if left==0:
		items.erase(index)
	else:
		items[index] = item_with_count(items[index],left)
	return true

# Preflight capacity, then merge and split; failure never changes target.
func add_item_count(items: Dictionary, entry: Variant, amount: int) -> bool:
	if item_name(entry).is_empty() or amount<=0:
		return false
	var limit := STACK_MAX if item_stackable(entry) else 1
	var space := (400-items.size())*limit
	for index in items:
		if same_stack(items[index],entry):
			space += limit-item_count(items[index])
	if amount>space:
		return false
	var remaining := amount
	for index in items.keys():
		if same_stack(items[index],entry):
			var add := mini(remaining,limit-item_count(items[index]))
			if add>0:
				items[index] = item_with_count(items[index],item_count(items[index])+add)
				remaining -= add
			if remaining==0:
				return true
	for index in range(400):
		if not items.has(index):
			var add := mini(remaining,limit)
			items[index] = item_with_count(entry,add)
			remaining -= add
			if remaining==0:
				return true
	return false

func item_symbol(item: String) -> String:
	if item.is_empty():
		return ""
	if item==REVIVE_SCROLL:
		return tr3("ใบชุบ","Revive","复活券")
	if SKILL_SCROLLS.has(item) or item==SKILL_EXP_ITEM:
		return skill_scroll_label(item)
	if TEST_WEAPONS.has(item):
		return str(TEST_WEAPONS[item]["names"][bag_lang])
	var sp := special_data(item)
	if not sp.is_empty():
		return "R"+str(sp["rank"])+" +"+str(sp["plus"])+"\nLv."+str(sp["level"])
	var normal := normal_armor_data(item)
	if not normal.is_empty():
		return str(CORE_JOB_NAMES[int(normal["job"])]).left(1)+" "+str(normal["slot"]).left(3)+"\nLv."+str(normal["level"])
	var data := core_item_data(item)
	if not data.is_empty():
		return str(CORE_JOB_NAMES[int(data["job"])]).left(1)+" Core "+str(data["tier"])
	if item.contains("sword"):
		return tr3("ดาบ","Sword","剑")
	if item.contains("shirt"):
		return tr3("เสื้อ","Shirt","上衣")
	return item

func stack_badge(parent: Control, count: int, extent: Vector2):
	if count<=0:
		return
	var number := Label.new()
	number.text = str(count)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	number.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	number.add_theme_font_size_override("font_size",12)
	number.add_theme_color_override("font_color",Color("#292923"))
	at(parent,number,Vector2(2,extent.y-20),Vector2(extent.x-5,18))

func modular_class_color(job: int) -> Color:
	return [Color("#b9bec6"),Color("#e4474d"),Color("#a66af0"),Color("#36c78a"),Color("#e9c34e")][clampi(job,0,4)]

func armor_icon(slot: String, job: int) -> Texture2D:
	var key := slot+":"+str(job)+":"+str(gender)
	if modular_icon_cache.has(key):
		return modular_icon_cache[key] as Texture2D
	var outline := ""
	var details := ""
	match slot:
		"Mask":
			outline="M9 22 L20 16 L32 21 L44 16 L55 22 L51 40 L32 52 L13 40 Z"
			details="M13 26 L32 34 L51 26 M32 34 V48 M19 37 L25 43 M45 37 L39 43"
		"Shirt":
			outline="M21 9 L10 13 L3 29 L15 36 L19 28 L19 55 L45 55 L45 28 L49 36 L61 29 L54 13 L43 9 Q32 22 21 9 Z"
			details="M19 18 L32 28 L45 18 M22 33 L32 40 L42 33 M22 45 H42 M32 28 V40"
		"Gloves":
			outline="M15 58 L12 37 L17 24 L15 13 Q15 9 20 9 L24 21 L25 6 Q28 3 31 6 L32 20 L35 5 Q39 4 41 8 L40 22 L44 12 Q48 11 49 15 L46 31 L52 39 L49 58 Z"
			details="M14 39 L32 32 L50 39 M16 47 L32 41 L48 47 M19 53 H45 M25 24 L31 31 L38 24"
		"Pants":
			if gender==1:
				outline="M17 9 H47 L57 48 L32 56 L7 48 Z"
				details="M15 18 H49 M22 20 L16 46 M32 20 V50 M42 20 L48 46"
			else:
				outline="M15 8 H49 L53 56 H36 L32 30 L28 56 H11 Z"
				details="M16 17 H48 M32 18 V30 M20 24 L18 47 M44 24 L46 47"
		"Boots":
			outline="M10 8 H27 L27 39 L31 47 L31 55 H3 V47 L10 40 Z M37 8 H54 L54 40 L61 47 V55 H33 V47 L37 39 Z"
			details="M10 18 H27 M10 29 H27 M37 18 H54 M37 29 H54 M4 49 H30 M34 49 H60"
		_:
			outline="M13 12 H51 V51 H13 Z"
			details="M20 32 H44 M32 20 V44"
	var color := "#"+modular_class_color(job).to_html(false)
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop stop-color="'+color+'"/><stop offset="1" stop-color="#182330"/></linearGradient></defs><path d="'+outline+'" fill="url(#g)" stroke="#f1e1b4" stroke-width="2" stroke-linejoin="round"/><path d="'+details+'" fill="none" stroke="#f1e1b4" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round"/></svg>'
	var image := Image.new()
	if image.load_svg_from_string(svg)!=OK:
		return null
	var texture := ImageTexture.create_from_image(image)
	modular_icon_cache[key]=texture
	return texture

# Render the actual imported garment once, on demand. No 3D viewport per slot.
# Keep the photographic thumbnail in memory and reuse it in bag, equipment and shop.
func request_armor_photo(button: Button, slot: String, job: int, sex: int, tier: int=1):
	if DisplayServer.get_name()=="headless" or not armory_available(job,sex,slot,tier):
		return
	var key := "%d|%s|%d|%d" % [sex,slot,job,tier]
	button.set_meta("armor_photo_key",key)
	if armor_photo_cache.has(key):
		button.icon=armor_photo_cache[key] as Texture2D
		return
	if not armor_photo_waiters.has(key):
		armor_photo_waiters[key]=[]
		armor_photo_queue.append(key)
	var waiters: Array=armor_photo_waiters[key]
	waiters.append(weakref(button))
	if not armor_photo_busy:
		armor_photo_busy=true
		call_deferred("render_armor_photo_queue")

func render_armor_photo_queue():
	while not armor_photo_queue.is_empty() and is_inside_tree():
		var key: String=armor_photo_queue.pop_front()
		var live := false
		for entry in armor_photo_waiters.get(key,[]):
			var candidate := entry.get_ref() as Button
			if is_instance_valid(candidate) and not candidate.is_queued_for_deletion() and candidate.get_meta("armor_photo_key","")==key:
				live=true
				break
		if not live:
			armor_photo_waiters.erase(key)
			continue
		var photo: Texture2D=await render_armor_photo(key)
		if photo!=null:
			if armor_photo_cache.size()>=ARMORY_ICON_LIMIT:
				armor_photo_cache.erase(armor_photo_cache.keys()[0])
			armor_photo_cache[key]=photo
		var waiters: Array=armor_photo_waiters.get(key,[])
		armor_photo_waiters.erase(key)
		for entry in waiters:
			var button := entry.get_ref() as Button
			if is_instance_valid(button) and not button.is_queued_for_deletion() and photo!=null and button.get_meta("armor_photo_key","")==key:
				button.icon=photo
	armor_photo_busy=false

func armory_icon_geometry(stage: Node3D, sex: int, slot: String, job: int, tier: int) -> Dictionary:
	var model := Node3D.new()
	stage.add_child(model)
	var paths: Array[String]=[]
	var base_path := modular_armor_path(job,sex,slot,tier)
	if base_path.is_empty():
		model.free()
		return {}
	paths.append(base_path)
	if armory_is_base(base_path) and not armory_extra_name(slot,tier).is_empty():
		paths.append("res://"+armory_sex_name(sex)+"_Parts.glb")
	var material := armory_material(job,tier,slot=="Mask")
	var bounds := AABB()
	var found := false
	# Build static thumbnail geometry: only armor surfaces, and one glove.
	var orient := Transform3D(Basis(Vector3(0,0,1),PI/2.0),Vector3.ZERO) if slot=="Gloves" else Transform3D.IDENTITY
	for asset_path in paths:
		var packed := load(asset_path) as PackedScene
		if packed==null:
			model.free()
			return {}
		var source := packed.instantiate() as Node3D
		stage.add_child(source)
		for node in source.find_children("*","MeshInstance3D",true,false):
			var part := node as MeshInstance3D
			if part.mesh==null or not armory_slot_contains(asset_path,part,slot,tier):
				continue
			var mesh := ArrayMesh.new()
			var part_transform := stage.global_transform.affine_inverse()*part.global_transform
			var preview_transform := orient*part_transform
			for surface in range(part.mesh.get_surface_count()):
				if not armory_surface_is_armor(part.mesh,surface):
					continue
				var arrays := part.mesh.surface_get_arrays(surface)
				var verts: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
				if verts.is_empty():
					continue
				var old_indices := PackedInt32Array()
				if arrays[Mesh.ARRAY_INDEX]!=null:
					old_indices=arrays[Mesh.ARRAY_INDEX]
				if old_indices.is_empty():
					for i in range(verts.size()):
						old_indices.append(i)
				var keep := PackedInt32Array()
				for i in range(0,old_indices.size()-2,3):
					var ia := old_indices[i]
					var ib := old_indices[i+1]
					var ic := old_indices[i+2]
					if slot=="Gloves":
						var midpoint := part_transform*((verts[ia]+verts[ib]+verts[ic])/3.0)
						if midpoint.x<=0.0:
							continue
					for index in [ia,ib,ic]:
						keep.append(index)
						var point: Vector3=preview_transform*verts[index]
						bounds=bounds.expand(point) if found else AABB(point,Vector3.ZERO)
						found=true
				if keep.is_empty():
					continue
				arrays[Mesh.ARRAY_INDEX]=keep
				arrays[Mesh.ARRAY_BONES]=null
				arrays[Mesh.ARRAY_WEIGHTS]=null
				mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
				mesh.surface_set_material(mesh.get_surface_count()-1,material)
			if mesh.get_surface_count()>0:
				var preview := MeshInstance3D.new()
				preview.mesh=mesh
				preview.transform=preview_transform
				model.add_child(preview)
		source.free()
	if not found or bounds.size.length()<0.00001 or not bounds.size.is_finite():
		model.free()
		return {}
	return {"model":model,"bounds":bounds}

func render_armor_photo(key: String) -> Texture2D:
	var request := key.split("|")
	if request.size()!=4:
		return null
	var viewport := SubViewport.new()
	viewport.size=Vector2i(144,144)
	viewport.own_world_3d=true
	viewport.transparent_bg=true
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	viewport.msaa_3d=Viewport.MSAA_2X
	add_child(viewport)
	var stage := Node3D.new()
	viewport.add_child(stage)
	var geometry := armory_icon_geometry(stage,int(request[0]),str(request[1]),int(request[2]),int(request[3]))
	if geometry.is_empty():
		viewport.queue_free()
		return null
	var model := geometry["model"] as Node3D
	var bounds: AABB=geometry["bounds"]
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode=Environment.BG_COLOR
	environment.background_color=Color(0,0,0,0)
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("#e9efff")
	environment.ambient_light_energy=0.85
	environment_node.environment=environment
	stage.add_child(environment_node)
	var key_light := DirectionalLight3D.new()
	stage.add_child(key_light)
	key_light.rotation_degrees=Vector3(-32,-30,0)
	key_light.light_energy=1.4
	var rim_light := DirectionalLight3D.new()
	stage.add_child(rim_light)
	rim_light.rotation_degrees=Vector3(20,145,0)
	rim_light.light_energy=0.65
	var extent := maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))
	var scale_value := 1.0/maxf(extent,0.00001)
	model.scale=Vector3.ONE*scale_value
	model.position=-bounds.get_center()*scale_value
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=1.18
	camera.near=0.01
	camera.far=20.0
	camera.position=Vector3(0.18,0.12,3.0)
	camera.look_at(Vector3.ZERO)
	camera.current=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	viewport.queue_free()
	if image==null or image.is_empty() or image.get_used_rect().size==Vector2i.ZERO:
		return null
	return ImageTexture.create_from_image(image)

func style_armor_button(button: Button, item: String, chosen: bool, empty_slot: String=""):
	var data := visual_armor_data(item)
	var slot := str(data.get("slot",empty_slot))
	if not slot in ARMOR_PARTS:
		return
	var job := int(data.get("job",0))
	button.text=""
	button.icon=armor_icon(slot,job)
	if not data.is_empty():
		request_armor_photo(button,slot,job,gender,armory_tier(int(data["level"])))
		var st := normal_equipment_data(item)
		button.tooltip_text=item_display_name(item)+"\nDEF "+str(st.get("DEF",0))+" | HP "+str(st.get("HP",0))+" | NP "+str(st.get("MP",0))+" | ATK 0"
	button.expand_icon=true
	button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var rank := int(special_data(item).get("rank",1))
	var color := Color(ARMOR_RARITY_COLORS[clampi(rank,1,5)-1])
	for state in ["normal","hover","pressed","focus","disabled"]:
		var frame := StyleBoxFlat.new()
		frame.bg_color=Color("#253544") if chosen or state=="hover" else Color("#121c29")
		frame.set_border_width_all(2 if chosen or state=="focus" else 1)
		frame.border_color=color.lightened(0.2) if chosen or state=="hover" else color
		if rank>=2 and not item.is_empty():
			frame.shadow_color=Color(color.r,color.g,color.b,0.55 if rank>=4 else 0.22)
			frame.shadow_size=5 if rank>=4 else 2
		frame.set_corner_radius_all(7)
		frame.content_margin_left=3
		frame.content_margin_right=3
		frame.content_margin_top=3
		frame.content_margin_bottom=3
		button.add_theme_stylebox_override(state,frame)
	if item.is_empty():
		button.modulate.a=0.55
	elif rank==5:
		add_red_frame_spark(button)

func add_red_frame_spark(button: Button):
	var spark := ColorRect.new()
	spark.color=Color("#fff0be")
	spark.size=Vector2(7,3)
	spark.mouse_filter=Control.MOUSE_FILTER_IGNORE
	button.add_child(spark)
	var path := [Vector2(2,2),Vector2(maxf(2,button.size.x-9),2),button.size-Vector2(9,5),Vector2(2,maxf(2,button.size.y-5)),Vector2(2,2)]
	spark.position=path[0]
	var tw := spark.create_tween().set_loops()
	for i in range(1,path.size()):
		tw.tween_property(spark,"position",path[i],0.65)

func inventory_slot(parent: Control, item: String, pos: Vector2, chosen: bool, action: Callable, count := 0) -> Button:
	var symbol := item_symbol(item)
	var b := fixed_button(parent,symbol,pos,Vector2(INVENTORY_SLOT,INVENTORY_SLOT),action)
	stack_badge(b,count,Vector2(INVENTORY_SLOT,INVENTORY_SLOT))
	b.tooltip_text = item_display_name(item)
	b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if chosen else Color.WHITE))
	style_armor_button(b,item,chosen)
	return b

func equip_slot(key: String, pos: Vector2, items: Dictionary):
	var caption: String = bag_labels[key][bag_lang]
	var l := label_at(bag_content,caption,pos+Vector2(-8,-22),Vector2(80,22))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",13)
	l.clip_text = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var item := str(items.get(key,""))
	var b := inventory_slot(bag_content,item,pos,selected_equip==key,func():
		selected_equip=key
		selected=-1
		draw_bag()
	)
	b.tooltip_text = caption if item.is_empty() else caption+" : "+item_display_name(item)
	if item.is_empty():
		style_armor_button(b,item,selected_equip==key,key)
	equip_buttons[key] = b

func inventory_preview(pos := Vector2(112,126), extent := Vector2(250,326), demo := false):
	var container := SubViewportContainer.new()
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(bag_content,container,pos,extent)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(extent)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport.gui_disable_input = true
	container.add_child(viewport)
	var stage := Node3D.new()
	viewport.add_child(stage)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 0.85
	env.environment = e
	stage.add_child(env)
	var light := DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees = Vector3(-40,-30,0)
	light.light_energy = 0.9
	if is_instance_valid(player):
		var model := Node3D.new()
		stage.add_child(model)
		model.scale=Vector3.ONE*stature
		if attach_character_asset(model,"modular")==null:
			human(model,false)
		inventory_model = model
		model.rotation = Vector3(0,inventory_yaw,0)
		inventory_preview_motion=bind_preview_motion(model)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.position = Vector3(0,1.5,4.0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 5.6 if demo else 2.85
	if demo:
		cam.position = Vector3(0,3.7,5.5)
	cam.look_at(Vector3(0,1.07*stature,0))
	cam.current = true
	var drag_surface := Control.new()
	drag_surface.mouse_filter = Control.MOUSE_FILTER_STOP
	drag_surface.mouse_default_cursor_shape = Control.CURSOR_DRAG
	at(bag_content,drag_surface,pos,extent)
	drag_surface.gui_input.connect(rotate_inventory_model)

func rotate_inventory_model(event: InputEvent):
	if event is InputEventScreenTouch:
		if event.pressed and inventory_drag_id == -1:
			inventory_drag_id = event.index
		elif not event.pressed and event.index == inventory_drag_id:
			inventory_drag_id = -1
	elif event is InputEventScreenDrag:
		if event.index == inventory_drag_id:
			spin_inventory(event.relative.x)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			inventory_mouse_drag = event.pressed
	elif event is InputEventMouseMotion:
		if inventory_mouse_drag and inventory_drag_id == -1 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			spin_inventory(event.relative.x)

func spin_inventory(dx: float):
	inventory_yaw = fposmod(inventory_yaw+dx*0.018,TAU)
	if is_instance_valid(inventory_model):
		inventory_model.rotation.y = inventory_yaw

func draw_inventory():
	var eq := equipped if not fashion else {}
	if fashion:
		for slot in ARMOR_PARTS:
			if str(fashion_equipped.get(slot,""))==str(character_job) and character_job>0:
				eq[slot]="Free fashion "+str(CORE_JOB_NAMES[character_job])+" "+str(slot)
	var equipment_tab := fixed_button(bag_content,tr3("อุปกรณ์","Equipment","装备"),Vector2(18,74),Vector2(220,40),func(): fashion=false; selected_equip=""; draw_bag())
	var fashion_tab := fixed_button(bag_content,tr3("แฟชั่น","Fashion","时装"),Vector2(246,74),Vector2(220,40),func(): fashion=true; selected_equip=""; draw_bag())
	if fashion:
		fixed_button(bag_content,"สวม / ถอดแฟชั่นฟรี",Vector2(490,42),Vector2(260,40),toggle_free_fashion).disabled=character_job<1
	var active_tab := fashion_tab if fashion else equipment_tab
	active_tab.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	equip_buttons.clear()
	inventory_preview()
	var rotate_hint := label_at(bag_content,tr3("ลากเพื่อหมุน","Drag to rotate","拖动旋转"),Vector2(112,440),Vector2(250,24))
	rotate_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotate_hint.add_theme_font_size_override("font_size",14)
	var left_keys := ["Right weapon","Left weapon","Mask","Cloak","Loot robot"]
	var right_keys := ["Helmet","Shirt","Gloves","Pants","Boots"]
	for i in range(5):
		equip_slot(left_keys[i],Vector2(30,140+i*86),eq)
		equip_slot(right_keys[i],Vector2(380,140+i*86),eq)
	if not fashion:
		var extra_keys := ["Buff pet","Mount","Other buff","Combat Core"]
		for i in range(4):
			equip_slot(extra_keys[i],Vector2(92+i*72,494),eq)
		for i in range(3):
			equip_slot(ACCESSORY_PARTS[i],Vector2(92+i*72,572),eq)
	for i in range(40):
		var index := page*40+i
		var entry: Variant = bag_items.get(index,"")
		var item := item_name(entry)
		var pos := Vector2(490+(i%10)*68,90+floori(float(i)/10.0)*68)
		inventory_slot(bag_content,item,pos,selected==index,func():
			selected=index
			selected_equip=""
			draw_bag()
		,item_count(entry) if item_stackable(entry) else 0)
	fixed_button(bag_content,"‹",Vector2(490,374),Vector2(64,44),func(): page=maxi(0,page-1); selected=-1; draw_bag())
	label_at(bag_content,str(page+1)+"/10   •   "+str(bag_items.size())+"/400",Vector2(570,374),Vector2(240,44))
	fixed_button(bag_content,"›",Vector2(815,374),Vector2(64,44),func(): page=mini(9,page+1); selected=-1; draw_bag())
	var selected_title := label_at(bag_content,item_display_name(item_name(bag_items.get(selected,eq.get(selected_equip,"")))),Vector2(490,430),Vector2(672,65))
	selected_title.add_theme_font_size_override("font_size",16)
	selected_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var selected_name := item_name(bag_items.get(selected,""))
	var use := usable_consumable(selected_name)
	if gm_sandbox_mode and not fashion and character_job>0:
		for rank in range(1,6):
			var rr := rank
			var test_btn := fixed_button(bag_content,"GM "+["ขาว","เขียว","ม่วง","ส้ม","แดง"][rank-1],Vector2(490+(rank-1)*134,570),Vector2(128,30),func(): gm_grant_phase_armor(rr))
			test_btn.add_theme_color_override("font_color",Color(ARMOR_RARITY_COLORS[rank-1]))
	fixed_button(bag_content,tr3("ใช้ไอเทม","Use item","使用物品") if use else tr3("สวมใส่","Equip","穿戴"),Vector2(490,512),Vector2(162,52),func():
		if use:
			use_consumable(selected)
		else:
			equip_selected())
	if float(survival.get("exp_remaining",0.0))>0.0:
		fixed_button(bag_content,tr3("เปิด/พัก EXP","Toggle EXP","切换经验"),Vector2(890,374),Vector2(270,44),func(): survival["exp_paused"]=not bool(survival.get("exp_paused",false)); save_character_progress(); draw_bag())
	fixed_button(bag_content,tr3("ถอดชุดที่เลือก","Unequip","卸下"),Vector2(660,512),Vector2(162,52),func(): unequip(selected_equip))
	fixed_button(bag_content,tr3("จัดเรียง","Sort","整理"),Vector2(830,512),Vector2(162,52),sort_bag)
	fixed_button(bag_content,tr3("ร้านค้า","Shop","商店"),Vector2(1000,512),Vector2(162,52),func(): open_city_picker())

func equipment_stat(key: String) -> float:
	var total := 0.0
	for item in equipped.values():
		var name := item_name(item)
		if not can_equip_item(name):
			continue
		var stats: Dictionary = normal_equipment_data(name)
		if TEST_WEAPONS.has(name) and can_equip_weapon(name):
			stats = TEST_WEAPONS[name]
		total += float(stats.get(key,0.0))
	return total

func core_attribute(key: String, level: int = -1, job: int = -1) -> float:
	var index := ["STR","STA","INT","DEX","AGI"].find(key)
	if index<0:
		return 0.0
	var lv := clampi(character_level if level<0 else level,1,MAX_CHARACTER_LEVEL)
	var cls := clampi(character_job if job<0 else job,0,4)
	var early := mini(lv-1,9)
	var later := maxi(0,lv-10)
	return 10.0+floorf(float(early)*float(ATTRIBUTE_GROWTH[0][index])+float(later)*float(ATTRIBUTE_GROWTH[1 if cls==0 else cls][index]))

func total_attribute(key: String) -> float:
	return core_attribute(key)+equipment_stat(key)+support_value(key)+mutant_stat(key)

# Combat mode is determined by the target, never by a global speed toggle.
func mode_equipment_stat(key: String, pvp: bool = false) -> float:
	return equipment_stat(key)*(PVP_GEAR_FACTOR if pvp else 1.0)+equipment_stat(("PVP_" if pvp else "PVE_")+key)

func mode_support_value(key: String, pvp: bool = false, unit: Node3D = null) -> float:
	var record: Dictionary = support_buffs(unit).get(key,{})
	var value := float(record.get("pvp_amount" if pvp else "amount",record.get("amount",0.0))) if float(record.get("remaining",0.0))>0.0 else 0.0
	return value+(potion_value(key) if unit==null or unit==player else 0.0)

func raw_attack_value(chemical: bool = false, pvp: bool = false) -> float:
	var raw := 5+roundi(mode_equipment_stat("CHEM_ATK" if chemical else "ATK",pvp))+roundi((total_attribute("INT" if chemical else "STR")-10.0)*0.2)
	return maxf(1.0,float(raw)*(1.0+mode_support_value("DMG",pvp)/100.0)*(1.0+mode_support_value("POWER SURGE",pvp)/100.0))

func base_damage(pvp: bool = false) -> int:
	return maxi(1,roundi(raw_attack_value(false,pvp)))

func chemical_damage() -> int:
	return maxi(1,roundi(raw_attack_value(true)))

func skill_damage(power: float, job: int = 0, pvp: bool = false) -> int:
	return maxi(1,roundi(raw_attack_value(job==3,pvp)*power))

func level_bonus_progress(level: int = -1) -> float:
	var lv := clampi(character_level if level<0 else level,1,MAX_CHARACTER_LEVEL)
	var launch_progress := float(OPEN_LEVEL_CAP-1)/float(LEGACY_STAT_CAP_LEVEL-1)
	if lv<=OPEN_LEVEL_CAP:
		return float(lv-1)/float(LEGACY_STAT_CAP_LEVEL-1)
	return lerpf(launch_progress,1.0,float(lv-OPEN_LEVEL_CAP)/float(MAX_CHARACTER_LEVEL-OPEN_LEVEL_CAP))

# The final cap is shared across jobs and levels; gear availability limits early builds.
func combat_stat_cap(key: String, _level: int = -1, _job: int = -1) -> float:
	return float(STAT_HARD.get(key,0.0))

func capped_stat(key: String, raw: float) -> float:
	var soft := float(STAT_SOFT.get(key,0.0))
	var hard := float(STAT_HARD.get(key,0.0))
	return clampf(raw if raw<=soft else soft+(raw-soft)*0.5,0.0,hard)

func critical_rate() -> float:
	var extra := maxf(0.0,core_attribute("DEX")-10.0+equipment_stat("DEX"))
	return capped_stat("CRIT_RATE",5.0+25.0*extra/(100.0+extra)+support_value("DEX")*0.5+equipment_stat("CRIT_RATE")+potion_value("CRIT_RATE"))

func critical_multiplier() -> float:
	return maxf(100.0,capped_stat("CRIT_DMG",150.0+support_value("CRIT DMG")+equipment_stat("CRIT_DMG")))/100.0

func penetration_flat(chemical: bool = false) -> float:
	return maxf(0.0,equipment_stat("CHEM_PEN_FLAT" if chemical else "PEN_FLAT"))

func penetration_percent(chemical: bool = false) -> float:
	return capped_stat("PEN_PCT",equipment_stat("CHEM_PEN_PCT" if chemical else "PEN_PCT"))

func block_rate() -> float:
	return capped_stat("BLOCK_RATE",equipment_stat("BLOCK_RATE"))

func block_reduction() -> float:
	return clampf(30.0+equipment_stat("BLOCK_REDUCTION"),0.0,50.0)

func status_resistance() -> float:
	return capped_stat("RESISTANCE",equipment_stat("RESISTANCE"))

func attack_speed_bonus() -> float:
	var extra := maxf(0.0,core_attribute("AGI")-10.0+equipment_stat("AGI"))
	var dex_extra := maxf(0.0,total_attribute("DEX")-10.0) if character_job==2 else 0.0
	var ranger_speed := 30.0*dex_extra/(100.0+dex_extra)
	return capped_stat("ATK_SPEED",50.0*extra/(100.0+extra)+minf(20.0,support_value("AGI"))+equipment_stat("ATK_SPEED")+ranger_speed+potion_value("ATK_SPEED"))

func cooldown_reduction() -> float:
	return capped_stat("CDR",equipment_stat("CDR")+potion_value("CDR"))

func effective_skill_cooldown(item: Dictionary) -> float:
	# Dash has its own fixed timer; revive retains the existing fixed cooldown.
	var base := float(item.get("cooldown",0.0))
	if str(item.get("support_key",""))=="REVIVE":
		return base
	return base*(1.0-cooldown_reduction()/100.0)

func chemical_defense(pvp: bool = false) -> float:
	return maxf(0.0,(mode_equipment_stat("CHEM_DEF",pvp)+floorf((total_attribute("INT")-10.0)*0.15))*(1.0+support_value("DEF")/100.0))

# Shared deterministic damage formula. Rolls are provided by the caller, not by the UI.
func calculate_damage(raw: float, defense: float, flat_pen: float = 0.0, pct_pen: float = 0.0, variance: float = 1.0, crit_mult: float = 1.0, block_pct: float = 0.0) -> int:
	if raw<=0.0:
		return 0
	var effective := maxf(0.0,maxf(0.0,defense)*(1.0-clampf(pct_pen,0.0,70.0)/100.0)-maxf(0.0,flat_pen))
	return maxi(1,roundi(raw*clampf(variance,0.95,1.05)*clampf(crit_mult,1.0,3.5)*100.0/(100.0+effective)*(1.0-clampf(block_pct,0.0,50.0)/100.0)))

func character_stat_values() -> Dictionary:
	return {"HP":str(roundi(combat_health))+" / "+str(roundi(max_health())),"MP":str(roundi(combat_energy))+" / "+str(roundi(max_mana())),"ATK":str(base_damage()),"DMG":str(normal_attack_raw()),"PvE DMG":str(normal_attack_raw(false)),"PvP DMG":str(normal_attack_raw(true)),"PvP DEF":str(roundi(player_defense(true))),"DPS":str(snappedf(normal_attack_dps(),0.1)),"DEF":str(roundi(player_defense())),"Chem DMG":str(chemical_damage()),"Chem DEF":str(roundi(chemical_defense())),"Crit Rate":str(snappedf(critical_rate(),0.1))+"%","Crit DMG":str(roundi(critical_multiplier()*100.0))+"%","ATK Speed":str(snappedf(1.0/normal_attack_cooldown(),0.01))+" / s","Penetration":str(roundi(penetration_flat()))+" + "+str(roundi(penetration_percent()))+"%","Block":str(roundi(block_rate()))+"%","HP Regen":str(support_value("REGEN"))+" / s","MP Regen":str(6.0+support_mana_regen())+" / s","Walk Speed":str(snappedf(2.5*(1.0+capped_stat("SPEED",support_value("SPEED")+equipment_stat("SPEED"))/100.0),0.1))+" m/s","Run Speed":str(snappedf(7.0*(1.0+run_speed_bonus()/100.0),0.1))+" m/s","Range":str(normal_attack_range())+" m","Resistance":str(roundi(status_resistance()))+"%"}

func stat_card(title: String, rows: Array, pos: Vector2):
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel",flat(Color(1,1,1,0.88)))
	at(bag_content,panel,pos,Vector2(357,238))
	var header := ColorRect.new()
	header.color = Color("#d8d0be")
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(panel,header,Vector2.ZERO,Vector2(357,38))
	var heading := label_at(panel,title,Vector2(12,0),Vector2(333,38))
	heading.add_theme_font_size_override("font_size",20)
	for i in range(rows.size()):
		var record: Array = rows[i]
		var y := 40.0+i*31.0
		if i%2==1:
			var stripe := ColorRect.new()
			stripe.color = Color(0.85,0.82,0.75,0.27)
			stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
			at(panel,stripe,Vector2(1,y),Vector2(355,31))
		var name_label := label_at(panel,str(record[0]),Vector2(12,y),Vector2(221,31))
		name_label.add_theme_font_size_override("font_size",15)
		name_label.clip_text = true
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var value_label := label_at(panel,str(record[1]),Vector2(235,y),Vector2(110,31))
		value_label.add_theme_font_size_override("font_size",17)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func draw_character_info():
	var stats := character_stat_values()
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel",flat(Color(1,1,1,0.32)))
	at(bag_content,frame,Vector2(18,78),Vector2(408,490))
	var heading := label_at(bag_content,character_name,Vector2(30,88),Vector2(384,44))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size",25)
	heading.clip_text = true
	var meta := label_at(bag_content,"Lv."+str(character_level)+"   |   "+(tr3("ชาย","Male","男性") if gender==0 else tr3("หญิง","Female","女性"))+"   |   "+(tr3("ผู้เล่นทั่วไป","Survivor","幸存者") if character_job==0 else str(CORE_JOB_NAMES[character_job])),Vector2(30,132),Vector2(384,32))
	meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meta.add_theme_font_size_override("font_size",17)
	inventory_preview(Vector2(34,171),Vector2(376,340))
	var hint := label_at(bag_content,growth_stage_name()+" | PvE +%.1f%%" % (growth_pve_bonus()*100.0),Vector2(30,520),Vector2(384,36))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",15)
	stat_card(tr3("พลังชีวิตและมานา","Health & Mana","生命与法力"),[
		["HP · "+tr3("พลังชีวิต","Health","生命"),stats["HP"]],
		["MP · "+tr3("มานา","Mana","法力"),stats["MP"]],
		["EXP",str(character_exp)+" / "+str(required_exp(character_level)) if character_level<OPEN_LEVEL_CAP else "MAX"],
		[tr3("ฟื้นฟู HP","HP Regen","生命恢复"),stats["HP Regen"]],
		[tr3("ฟื้นฟู MP","MP Regen","法力恢复"),stats["MP Regen"]]
	],Vector2(438,78))
	stat_card(tr3("พลังโจมตี","Offense","攻击属性"),[
		["ATK · "+tr3("พลังโจมตี","Attack","攻击力"),stats["Chem DMG"] if int(active_weapon().get("job",0))==3 else stats["ATK"]],
		["DMG · "+tr3("ดาเมจต่อครั้ง","Damage per hit","单次伤害"),stats["DMG"]],
		[tr3("DPS โจมตีปกติ","Basic DPS","普攻秒伤"),stats["DPS"]],
		[tr3("โอกาสคริติคอล","Critical Rate","暴击率"),stats["Crit Rate"]],
		[tr3("ความเสียหายคริติคอล","Critical Damage","暴击伤害"),stats["Crit DMG"]],
		[tr3("ความเร็วโจมตี","Attack Speed","攻击速度"),stats["ATK Speed"]]
	],Vector2(807,78))
	stat_card(tr3("พลังป้องกัน","Defense","防御属性"),[
		["DEF · "+tr3("ป้องกันกายภาพ","Physical Defense","物理防御"),stats["DEF"]],
		[tr3("ป้องกันเคมี","Chem Defense","化学防御"),stats["Chem DEF"]],
		[tr3("อัตราป้องกันการโจมตี","Block Rate","格挡率"),stats["Block"]],
		[tr3("ความต้านทานสถานะ","Resistance","状态抗性"),stats["Resistance"]]
	],Vector2(438,330))
	stat_card(tr3("ความสามารถเพิ่มเติม","Utility","辅助属性"),[
		[tr3("ความเร็วเดิน","Walk Speed","步行速度"),stats["Walk Speed"]],
		[tr3("ความเร็ววิ่ง","Run Speed","奔跑速度"),stats["Run Speed"]],
		[tr3("ระยะโจมตี","Attack Range","攻击距离"),stats["Range"]],
		[tr3("เจาะเกราะ","Penetration","护甲穿透"),stats["Penetration"]]
	],Vector2(807,330))
	var attributes := "STR %d   STA %d   INT %d   DEX %d   AGI %d" % [roundi(total_attribute("STR")),roundi(total_attribute("STA")),roundi(total_attribute("INT")),roundi(total_attribute("DEX")),roundi(total_attribute("AGI"))]
	var note := label_at(bag_content,attributes,Vector2(438,574),Vector2(726,25))
	note.add_theme_font_size_override("font_size",13)

func skill_name(id: int) -> String:
	return str(SKILLS[id]["names"][bag_lang])

func skill_point_type(id: int) -> String:
	if id==CORE_SKILL_ID:
		return "SP"
	if id<0 or id>=SKILLS.size():
		return ""
	var record: Dictionary = SKILLS[id]
	return str(record.get("point_type","SP" if skill_group(str(record["role"]))==0 else "PP"))

func set_point_tab(tab: int):
	point_tab = tab
	support_catalog = false
	skill_selected = -1
	draw_bag()

func skill_matches_class(id: int) -> bool:
	return id>=0 and id<SKILLS.size() and int(SKILLS[id]["job"])==character_job and (character_branch<0 or int(SKILLS[id].get("branch",-1))<0 or int(SKILLS[id]["branch"])==character_branch)

func sync_class_skills():
	skill_job = character_job
	skill_selected = -1
	skill_branch = maxi(0,character_branch)
	point_tab = 0
	support_catalog = false
	for i in range(skill_slots.size()):
		if not skill_matches_class(skill_slots[i]):
			skill_slots[i] = -1
	if character_job!=4:
		support_queue.clear()
		if is_instance_valid(support_panel):
			support_panel.hide()
	refresh_combat_slots()

func visible_skill_ids() -> Array[int]:
	var ids: Array[int] = []
	if skill_job!=character_job:
		return ids
	for record in SKILLS:
		if support_catalog and skill_job==4:
			if record.has("support_key") and not record.get("special",false):
				ids.append(int(record["id"]))
		elif int(record["job"])==skill_job and int(record["branch"])==skill_branch:
			if skill_job!=4 or skill_group(str(record["role"]))!=1 or record.get("special",false):
				var id := int(record["id"])
				if (point_tab==0 and skill_point_type(id)=="SP") or (point_tab==1 and skill_point_type(id)=="PP"):
					ids.append(id)
	return ids

func set_skill_job(job: int):
	if job!=character_job:
		return
	skill_job = job
	support_catalog = false
	skill_branch = 0
	skill_selected = -1
	draw_bag()

func set_skill_branch(branch: int):
	skill_branch = branch
	support_catalog = false
	skill_selected = -1
	draw_bag()

func open_support_catalog():
	if character_job!=4:
		return
	point_tab = 1
	support_catalog = true
	skill_selected = -1
	draw_bag()

func select_skill(id: int):
	if id!=DASH_DETAIL_ID and not (id==CORE_SKILL_ID and character_job>0) and not skill_matches_class(id):
		return
	skill_selected = id
	draw_bag()

func available_skill_slots() -> int:
	return 3 if character_level<35 else (4 if character_level<40 else 5+paid_skill_slots)

func unlock_next_skill_slot():
	if character_level<40 or paid_skill_slots>=3 or not consume_named_item(SLOT_UNLOCK_SCROLL):
		return
	paid_skill_slots += 1
	save_character_progress()
	refresh_combat_slots()
	draw_bag()

func choose_skill_slot(index: int):
	if index<0 or index>=available_skill_slots():
		return
	skill_slot_selected = index
	if skill_slots[index]>=0:
		skill_selected = skill_slots[index]
	draw_bag()

func close_skill_details():
	skill_selected = -1
	draw_bag()

func install_skill():
	if not skill_matches_class(skill_selected) or skill_group(str(SKILLS[skill_selected]["role"]))!=0:
		return
	if skill_slot_selected>=available_skill_slots():
		skill_slot_selected=0
	for i in range(skill_slots.size()):
		if skill_slots[i]==skill_selected:
			skill_slots[i]=-1
	skill_slots[skill_slot_selected]=skill_selected
	save_character_progress()
	refresh_combat_slots()
	draw_bag()

func remove_skill(index: int):
	if index<0 or index>=available_skill_slots():
		return
	skill_slots[index]=-1
	save_character_progress()
	refresh_combat_slots()
	draw_bag()

func skill_label(parent: Control, caption: String, pos: Vector2, extent: Vector2, font_size: int) -> Label:
	var l := label_at(parent,caption,pos,extent)
	l.add_theme_font_size_override("font_size",font_size)
	l.clip_text = true
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func skill_short_name(id: int) -> String:
	var full := skill_name(id)
	return full.get_slice(" · ",1) if full.contains(" · ") else full

func skill_group(role: String) -> int:
	if role.begins_with("passive"):
		return 2
	if role.begins_with("buff"):
		return 1
	return 0

func weapon_catalog_text() -> String:
	if skill_job==0 or skill_job==4:
		return ""
	var source_job: String = ["","Red","Purple","Blue",""][skill_job]
	var names: PackedStringArray = []
	for id in SOURCE_WEAPONS:
		var weapon: Dictionary = SOURCE_WEAPONS[id]
		if str(weapon["profession"])==source_job and int(weapon["weapon_type"])==skill_branch+1:
			names.append(str(weapon["name"]) if bag_lang==0 else str(id).replace("_"," "))
	return " / ".join(names)

# Inventory-sized skill tiles: no caption or text, temporary vector pictograms only.
func skill_icon_slot(id: int, pos: Vector2, chosen: bool, action: Callable) -> Button:
	var b := fixed_button(bag_content,"",pos,Vector2(INVENTORY_SLOT,INVENTORY_SLOT),action)
	var locked: bool = id>=0 and not can_upgrade_skill(id)
	var bg := Color("#aaa9a5") if chosen else (Color("#e4e0d7") if locked else Color.WHITE)
	var style := flat(bg)
	if chosen:
		style.border_color = Color("#546b4b")
		style.set_border_width_all(2)
	b.add_theme_stylebox_override("normal",style)
	b.add_theme_stylebox_override("hover",style)
	b.add_theme_stylebox_override("pressed",style)
	if id>=0:
		var image := Image.new()
		var svg := skill_icon_svg(id)
		if image.load_svg_from_string(svg)==OK:
			b.icon = ImageTexture.create_from_image(image)
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.expand_icon = false
		b.add_theme_constant_override("icon_max_width",44)
	return b

func skill_icon_svg(id: int) -> String:
	var record: Dictionary = SKILLS[id]
	var group := skill_group(str(record["role"]))
	if record.has("support_key"):
		if record.get("special",false):
			return '<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 48 48"><path d="M24 5 L40 12 V28 L24 43 L8 28 V12 Z M12 36 L36 12 M24 9 V39" fill="none" stroke="#d69b35" stroke-width="3"/></svg>'
		var paths := [
			"M8 37 L36 9 M12 24 L24 36 M24 12 L36 24",
			"M24 6 L40 12 V24 Q36 36 24 43 Q12 36 8 24 V12 Z",
			"M24 5 L29 18 L43 24 L29 30 L24 43 L19 30 L5 24 L19 18 Z",
			"M24 5 V43 M5 24 H43 M15 15 H33 V33 H15 Z",
			"M7 36 L23 12 L21 26 L41 7",
			"M24 40 L9 25 Q0 10 14 10 Q22 10 24 17 Q27 10 34 10 Q48 10 39 25 Z",
			"M24 5 Q8 22 8 30 Q8 43 24 43 Q40 43 40 30 Q40 22 24 5 Z",
			"M24 5 L41 12 V28 L24 43 L7 28 V12 Z M15 24 L22 31 L34 16",
			"M7 37 L35 9 M18 39 L40 17 M8 20 L20 8",
			"M24 4 L29 18 L44 10 L36 25 L44 39 L29 32 L24 44 L19 32 L4 39 L12 25 L4 10 L19 18 Z",
			"M5 12 L20 24 L5 36 M23 12 L38 24 L23 36",
			"M24 6 V42 M6 24 H42 M9 9 L15 15 M33 33 L39 39",
			"M24 40 V8 M12 20 L24 8 L36 20 M8 39 H40"
		]
		return '<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 48 48"><path d="'+str(paths[id-SUPPORT_FIRST])+'" fill="none" stroke="#26845a" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>'
	var color: String = ["#b48a45","#bd5148","#8155b0","#387ea8","#43875a"][int(record["job"])]
	var shapes := [
		'<path d="M9 35 L33 11 M19 39 L39 19 M10 22 L22 10" />',
		'<path d="M10 37 L36 11 L39 18 L18 39 Z M12 28 L23 39" />',
		'<path d="M24 5 L29 18 L43 24 L29 30 L24 43 L19 30 L5 24 L19 18 Z" />',
		'<path d="M8 13 L25 24 L8 35 M24 13 L41 24 L24 35" />',
		'<path d="M7 30 Q24 6 41 30 M12 38 Q24 20 36 38" />',
		'<path d="M24 5 L28 18 L42 10 L35 24 L43 36 L28 30 L24 43 L19 30 L5 36 L13 24 L6 10 L19 18 Z" />',
		'<path d="M12 8 L24 12 L36 8 V24 Q34 36 24 41 Q14 36 12 24 Z M27 11 L20 24 L28 28 L21 39" />'
	]
	var body: String
	if group==0:
		var index := id if id<3 else (id-3)%14
		body = shapes[index%7]
	elif group==1:
		var index := (id-3)%14
		body = ['<path d="M10 36 L24 10 L38 36 M24 10 V39" />','<path d="M7 32 L21 19 L16 30 L41 12" />','<path d="M24 7 L39 13 V25 Q34 36 24 41 Q14 36 9 25 V13 Z" />'][clampi(index-7,0,2)]
	else:
		var index := (id-3)%14
		body = ['<path d="M10 36 L36 10 M12 12 L36 36" />','<path d="M24 7 L38 14 V28 L24 41 L10 28 V14 Z" />','<path d="M24 39 L8 23 Q3 8 16 10 Q22 10 24 16 Q26 10 32 10 Q45 8 40 23 Z" />','<path d="M28 5 L10 27 H23 L20 43 L38 20 H25 Z" />'][clampi(index-10,0,3)]
	return '<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 48 48"><g fill="none" stroke="'+color+'" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">'+body+'</g></svg>'

func draw_skills():
	if skill_job!=character_job:
		sync_class_skills()
	if skill_selected>=0 and not skill_matches_class(skill_selected):
		skill_selected = -1
	var item: Dictionary = SKILLS[skill_selected] if skill_selected>=0 else {}
	if item.has("support_key"):
		item = support_scaled_item(skill_selected)
	var preview_frame := Panel.new()
	preview_frame.add_theme_stylebox_override("panel",flat(Color(1,1,1,0.44)))
	at(bag_content,preview_frame,Vector2(18,78),Vector2(455,507))
	skill_label(bag_content,tr3("ตัวอย่างสกิล","Skill Preview","技能预览"),Vector2(34,83),Vector2(420,32),21)
	inventory_preview(Vector2(34,118),Vector2(423,218),true)
	if skill_selected==DASH_DETAIL_ID:
		draw_dash_details()
		preview_action(inventory_preview_motion,"dash")
	elif skill_selected==CORE_SKILL_ID:
		draw_core_skill_details()
	elif item.is_empty():
		var hint := tr3("เลือกช่องสกิลเพื่อดูรายละเอียด","Select a skill slot for details","选择技能查看详情")
		skill_label(bag_content,hint,Vector2(34,345),Vector2(423,38),17)
	else:
		var detail_close := fixed_button(bag_content,"X",Vector2(426,86),Vector2(34,34),close_skill_details)
		detail_close.add_theme_stylebox_override("normal",flat(Color("#b94141")))
		detail_close.add_theme_color_override("font_color",Color.WHITE)
		skill_label(bag_content,skill_name(skill_selected)+"  Lv."+str(support_level(skill_selected))+"/"+str(support_max_level(skill_selected)),Vector2(34,339),Vector2(423,30),18)
		var role := str(item.get("role",""))
		var group := skill_group(role)
		var stat_text := tr3("ระยะ","Range","距离")+": "+str(item["range"])+" m   "+tr3("รัศมี","Radius","半径")+": "+str(item["radius"])+" m"
		skill_label(bag_content,tr3("สกิลติดตัว · ไม่ต้องติดตั้ง","Passive · No slot required","被动 · 无需装备") if group==2 else stat_text,Vector2(34,373),Vector2(423,29),16)
		if group==2:
			var scope := tr3("PvE เท่านั้น","PvE only","仅PvE") if skill_point_type(skill_selected)=="SP" else tr3("PvP · ผล PvE ตามกติกา PP","PvP · PvE per PP rules","PvP · PvE按PP规则")
			skill_label(bag_content,scope,Vector2(34,405),Vector2(423,29),15)
		elif item.has("support_key"):
			var next_level := mini(support_max_level(skill_selected),support_level(skill_selected)+1)
			var next_item := support_scaled_item(skill_selected,next_level)
			skill_label(bag_content,tr3("ขั้นถัดไป: ","Next level: ","下一级：")+support_description(next_item),Vector2(34,405),Vector2(423,29),15)
		else:
			skill_label(bag_content,tr3("พลัง","Power","倍率")+": ×"+str(snappedf(attack_skill_power(skill_selected),0.01) if group==0 else float(item["power"]))+"   "+tr3("ใช้พลังงาน","Cost","消耗")+": "+str(item["cost"]),Vector2(34,405),Vector2(423,29),16)
		skill_label(bag_content,tr3("ใช้แต้ม ","Uses points: ","消耗点数：")+skill_point_type(skill_selected) if group==2 else tr3("คูลดาวน์","Cooldown","冷却")+": "+str(snappedf(effective_skill_cooldown(item),0.01))+" s",Vector2(34,436),Vector2(423,29),16)
		if item.has("support_key"):
			skill_label(bag_content,support_description(item),Vector2(34,465),Vector2(423,27),15)
		elif str(item.get("mobility",""))=="charge":
			skill_label(bag_content,tr3("พุ่งโจมตีพื้นที่ ไม่ติดตามเป้าหมาย","Charge to fixed area, no tracking","突进固定区域，不追踪"),Vector2(34,465),Vector2(423,27),15)
		elif str(item.get("mobility",""))=="retreat":
			skill_label(bag_content,tr3("ถอย 4 ม. โจมตีพื้นที่เดิม","Retreat 4 m, strike fixed area","后跃4米，攻击固定区域"),Vector2(34,465),Vector2(423,27),15)
		elif group==0 and float(item["radius"])>0.0:
			var center_text := tr3("วงรอบตัวละคร","Area around player","自身周围") if item.get("center","target")=="self" else tr3("วงรอบเป้าหมาย","Area around target","目标周围")
			skill_label(bag_content,center_text,Vector2(34,465),Vector2(423,27),15)
		elif item.has("duration"):
			skill_label(bag_content,tr3("ระยะเวลาบัฟ","Buff duration","持续时间")+": "+str(item["duration"])+" s",Vector2(34,465),Vector2(423,27),15)
		var id := skill_selected
		if skill_has_exp(id):
			var need := skill_exp_required(id)
			skill_label(bag_content,"EXP "+str(skill_exp_value(id))+"/"+str(need) if need>0 else "EXP MAX",Vector2(34,315),Vector2(423,24),14)
			var boost := fixed_button(bag_content,tr3("ใช้ใบ EXP","Use EXP item","使用经验券")+" ("+str(item_total(bag_items,SKILL_EXP_ITEM))+")",Vector2(34,585),Vector2(423,36),func(): use_skill_exp_item(id))
			boost.disabled = not can_use_skill_exp_item(id)
		var currency := skill_point_type(id)
		var scroll := skill_upgrade_scroll(id)
		var up := fixed_button(bag_content,tr3("อัป +1","Upgrade +1","升级 +1")+" (1 "+currency+")",Vector2(34,500),Vector2(205 if group==0 else 423,52),func(): upgrade_support_skill(id))
		up.tooltip_text = tr3("ต้องใช้ ","Requires ","需要 ")+skill_scroll_label(scroll)+" ×1 · Lv."+str(skill_rank_required_level(id,support_level(id)+1))
		up.disabled = not can_upgrade_skill(id)
		if group==0:
			var play := fixed_button(bag_content,tr3("เล่นตัวอย่าง","Play preview","播放预览"),Vector2(247,500),Vector2(210,52),play_skill_demo)
		if group!=2:
			var action_key := "revive" if str(item.get("support_key",""))=="REVIVE" else ("cast" if item.has("support_key") or skill_job in [3,4] else ("dash" if item.has("mobility") else "attack"))
			preview_action(inventory_preview_motion,action_key)
		skill_label(bag_content,tr3("ถึงขั้นสูงสุด","Maximum rank","已满阶") if scroll.is_empty() else skill_scroll_label(scroll)+" "+str(item_total(bag_items,scroll))+"/1 | "+currency+" "+str(points_available(id))+" | Lv."+str(skill_rank_required_level(id,support_level(id)+1)),Vector2(34,554),Vector2(423,24),13)
	var current_job := skill_label(bag_content,tr3("อาชีพปัจจุบัน: ","Current class: ","当前职业：")+str(SKILL_JOBS[character_job][bag_lang]),Vector2(490,78),Vector2(682,40),22)
	current_job.add_theme_color_override("font_color",Color("#292923"))
	var aoe := fixed_button(bag_content,tr3("AOE · โจมตีหมู่","AOE · Area","AOE · 群攻"),Vector2(490,124),Vector2(218 if skill_job==4 else 333,38),func(): set_skill_branch(0))
	var single := fixed_button(bag_content,tr3("Single · เป้าหมายเดียว","Single · Target","Single · 单体"),Vector2(716 if skill_job==4 else 833,124),Vector2(218 if skill_job==4 else 339,38),func(): set_skill_branch(1))
	var active_branch := aoe if skill_branch==0 else single
	if not support_catalog:
		active_branch.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	if skill_job==4:
		var support_tab := fixed_button(bag_content,tr3("บัฟทีม","Team support","团队增益"),Vector2(942,124),Vector2(230,38),open_support_catalog)
		if support_catalog:
			support_tab.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	var sp_tab := fixed_button(bag_content,"SP  "+str(support_sp)+" · PvE",Vector2(490,165),Vector2(333,30),func(): set_point_tab(0))
	var pp_tab := fixed_button(bag_content,"PP  "+str(skill_pp)+" · "+tr3("PvP · บัฟ/ติดตัว","PvP · Buff/passive","PvP · 增益/被动"),Vector2(833,165),Vector2(339,30),func(): set_point_tab(1))
	var points_button := sp_tab if point_tab==0 else pp_tab
	points_button.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	var weapon_text := str(CLASS_WEAPON_NAMES[skill_job][skill_branch][bag_lang])
	var weapon_line := skill_label(bag_content,tr3("อาวุธ: ","Weapon: ","武器：")+weapon_text if not weapon_text.is_empty() else tr3("เปลี่ยนอาชีพ Lv.10","Job change Lv.10","10级转职"),Vector2(490,195),Vector2(682,26),13)
	weapon_line.tooltip_text = weapon_text
	var ids := visible_skill_ids()
	var group_positions := [219,309,399]
	if point_tab==1:
		group_positions[1] = 230
		group_positions[2] = 330
	var group_titles := [tr3("SP · สกิลโจมตี","SP · Attack skills","SP · 攻击技能"),tr3("PP · สกิลเสริมพลัง","PP · Buff skills","PP · 增益技能"),( "SP" if point_tab==0 else "PP")+tr3(" · สกิลติดตัว"," · Passive skills"," · 被动技能")]
	for group in range(3):
		var entries: Array[int] = []
		for id in ids:
			if skill_group(str(SKILLS[id]["role"]))==group:
				entries.append(id)
		if entries.is_empty():
			continue
		var y: int = group_positions[group]
		skill_label(bag_content,group_titles[group],Vector2(490,y),Vector2(680,24),15)
		for i in range(entries.size()):
			var id: int = entries[i]
			var x := 490.0+(i%9)*(INVENTORY_SLOT+4)
			var row := floori(float(i)/9.0)
			skill_icon_slot(id,Vector2(x,y+24+row*68),skill_selected==id,func(): select_skill(id))
	draw_dash_skill_icon()
	if point_tab==0 and character_job>0 and skill_job==character_job and not support_catalog:
		draw_core_skill_icon()
	if support_catalog:
		skill_label(bag_content,tr3("บัฟทีม 10 นาที • PP ทดสอบ: ","Team buffs 10 min • Test PP: ","团队增益10分钟 • 测试PP：")+str(skill_pp),Vector2(490,488),Vector2(682,20),14)
	elif skill_job!=0:
		skill_label(bag_content,tr3("สกิลเฉพาะอาชีพปัจจุบัน","Current class skills only","仅当前职业技能"),Vector2(490,488),Vector2(682,20),14)
	skill_label(bag_content,tr3("ช่องสกิล ","Skill slots ","技能槽 ")+str(available_skill_slots())+"/8",Vector2(490,509),Vector2(682,20),15)
	for i in range(8):
		var x := 490.0+(i%4)*100.0
		var y := 532.0+floori(float(i)/4.0)*78.0
		var id: int = skill_slots[i]
		var slot := skill_icon_slot(id,Vector2(x,y),skill_slot_selected==i,func(): choose_skill_slot(i))
		slot.disabled = i>=available_skill_slots()
		if slot.disabled:
			slot.text = "Lv.35" if i==3 else ("Lv.40" if i==4 else "LOCK")
		var remove := fixed_button(bag_content,"X",Vector2(x+INVENTORY_SLOT+2,y),Vector2(28,28),func(): remove_skill(i))
		remove.disabled = id<0 or slot.disabled
		remove.add_theme_font_size_override("font_size",15)
		remove.add_theme_stylebox_override("normal",flat(Color("#b94141")))
		remove.add_theme_color_override("font_color",Color.WHITE)
	var install := fixed_button(bag_content,tr3("ติดตั้ง","Assign","装备"),Vector2(1003,532),Vector2(169,64),install_skill)
	install.disabled = not skill_matches_class(skill_selected) or item.is_empty() or skill_group(str(item.get("role","")) )!=0
	var unlock := fixed_button(bag_content,tr3("ใช้ใบปลดช่อง","Use slot scroll","使用解锁券")+" ("+str(item_total(bag_items,SLOT_UNLOCK_SCROLL))+")",Vector2(930,610),Vector2(242,58),unlock_next_skill_slot)
	unlock.disabled = character_level<40 or paid_skill_slots>=3 or item_total(bag_items,SLOT_UNLOCK_SCROLL)<1


func draw_core_skill_icon():
	var b := fixed_button(bag_content,"",Vector2(830,423),Vector2(64,64),func(): select_skill(CORE_SKILL_ID))
	b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if skill_selected==CORE_SKILL_ID else Color.WHITE))
	var img := Image.new()
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48"><rect width="48" height="48" rx="6" fill="#354651"/><path d="M24 4L42 15V33L24 44L6 33V15Z" fill="#b88b43" stroke="#ffe39a" stroke-width="2"/><path d="M27 10L15 26H24L21 38L35 21H26Z" fill="#fff6d3"/></svg>'
	if img.load_svg_from_string(svg)==OK:
		b.icon = ImageTexture.create_from_image(img)
	b.add_theme_constant_override("icon_max_width",44)
	b.tooltip_text = "Combat Core SP "+str(core_skill_effective_rank())+"/25"
	skill_label(bag_content,str(core_skill_effective_rank())+"/25",Vector2(900,443),Vector2(48,26),14)

func draw_core_skill_details():
	var close := fixed_button(bag_content,"X",Vector2(426,86),Vector2(34,34),close_skill_details)
	close.add_theme_stylebox_override("normal",flat(Color("#b94141")))
	close.add_theme_color_override("font_color",Color.WHITE)
	skill_label(bag_content,"Combat Core  "+str(core_skill_effective_rank())+"/25  |  SP "+str(support_sp),Vector2(34,339),Vector2(423,30),18)
	skill_label(bag_content,tr3("สกิลติดตัว · ตีปกติครั้งที่ 4","Passive · Every fourth normal hit","被动 · 每第四次普攻"),Vector2(34,373),Vector2(423,28),16)
	var tier := equipped_core_tier()
	var current := roundi(core_effective_multiplier(tier if tier>0 else 1)*100.0)
	skill_label(bag_content,tr3("พลังปัจจุบัน: ","Current power: ","当前倍率：")+str(current)+"%"+(" · Core "+str(tier) if tier>0 else " · Core 1"),Vector2(34,405),Vector2(423,28),16)
	var usable := 0
	for rank in CORE_LEVELS:
		if int(rank)<=CORE_PATCH_MAX and int(rank)<=core_skill_effective_rank():
			usable = int(rank)
	skill_label(bag_content,tr3("ขั้นไอเทมที่ใช้ได้สูงสุด: ","Highest usable item tier: ","可用最高核心阶数：")+str(usable)+" / "+str(CORE_PATCH_MAX),Vector2(34,436),Vector2(423,27),14)
	skill_label(bag_content,tr3("เรียนเต็มที่ Lv.55","Max rank at Lv.55","55级可满阶") if core_skill_rank>=CORE_SKILL_MAX else tr3("ขั้นถัดไป Lv.","Next rank Lv.","下一阶等级 ")+str(core_rank_required_level(core_skill_rank+1)),Vector2(34,465),Vector2(423,27),15)
	var up := fixed_button(bag_content,tr3("อัป +1 (1 SP)","Upgrade +1 (1 SP)","升级 +1 (1 SP)"),Vector2(34,500),Vector2(423,52),upgrade_core_skill)
	up.disabled = not can_upgrade_core_skill()
	skill_label(bag_content,tr3("สกิลต้องถึงขั้นไอเทม · ไม่ใช้ช่องโจมตี","Skill rank must match/exceed item tier","技能等级须达到核心阶数"),Vector2(34,554),Vector2(423,24),13)

func draw_dash_skill_icon():
	dash_skill_icon = fixed_button(bag_content,"",Vector2(1098,414),Vector2(64,64),func(): select_skill(DASH_DETAIL_ID))
	var style := flat(Color("#aaa9a5") if skill_selected==DASH_DETAIL_ID else Color.WHITE)
	dash_skill_icon.add_theme_stylebox_override("normal",style)
	var image := Image.new()
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48"><rect width="48" height="48" rx="5" fill="#42636d"/><g stroke="#f0f8ff" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round" fill="none"><path d="M7 19h12M4 26h11M10 33h9M23 14l14 10-14 10M33 14l10 10-10 10"/></g></svg>'
	if image.load_svg_from_string(svg)==OK:
		dash_skill_icon.icon = ImageTexture.create_from_image(image)
	dash_skill_icon.add_theme_constant_override("icon_max_width",44)
	dash_skill_icon.tooltip_text = "Dash "+str(dash_rank())+"/5"
	skill_label(bag_content,tr3("สกิลพื้นฐาน","Basic skill","基础技能")+"\nDash "+str(dash_rank())+"/5",Vector2(952,414),Vector2(142,64),14)

func draw_dash_details():
	var detail_close := fixed_button(bag_content,"X",Vector2(426,86),Vector2(34,34),close_skill_details)
	detail_close.add_theme_stylebox_override("normal",flat(Color("#b94141")))
	detail_close.add_theme_color_override("font_color",Color.WHITE)
	skill_label(bag_content,"Dash  "+str(dash_rank())+"/5  |  Lv."+str(character_level),Vector2(34,339),Vector2(423,30),18)
	skill_label(bag_content,tr3("ระยะ","Distance","距离")+": "+str(dash_distance())+" m   |   CD: 7 s",Vector2(34,373),Vector2(423,28),16)
	skill_label(bag_content,tr3("วิ่งเร็ว +20%","Run speed +20%","奔跑速度 +20%")+"  ·  "+str(dash_speed_duration())+" s",Vector2(34,405),Vector2(423,28),16)
	for i in range(5):
		var mark := "✓ " if character_level>=int(DASH_LEVELS[i]) else "🔒 "
		skill_label(bag_content,mark+str(i+1)+" · Lv."+str(DASH_LEVELS[i])+" · "+str(DASH_DISTANCES[i])+" m · "+str(DASH_SPEED_TIMES[i])+" s",Vector2(34,436+i*21),Vector2(423,21),13)
	skill_label(bag_content,tr3("เพิ่มขั้นตามเลเวลเท่านั้น ไม่ใช้ SP/PP","Auto-rank by character level; no SP/PP","随角色等级提升，不消耗SP/PP"),Vector2(34,549),Vector2(423,28),15)

func prepare_demo_weapon(item:Dictionary):
	var rig:=inventory_preview_motion.get("rig") as Skeleton3D
	if not is_instance_valid(rig):
		return
	var branch:=maxi(0,int(item.branch))
	var job:=int(item.job)
	var pose=preload("res://combat_choreography.gd").new()
	var joints:Dictionary={}
	for i in range(rig.get_bone_count()):
		var key:=animation_bone_key(str(rig.get_bone_name(i)))
		if key=="spine2": joints["Spine2"]=i
		for suffix in ["Arm","ForeArm","Hand"]:
			for side in ["Left","Right"]:
				if key==(side+suffix).to_lower():
					joints[side+suffix]=i
	for old in rig.find_children("ImportedWeaponSocket*","BoneAttachment3D",false,false):
		rig.remove_child(old)
		old.queue_free()
	for side in range(2 if branch==1 and job in [1,4] else 1):
		var hand:=-1 if not joints.has("RightHand") else int(joints.get("LeftHand" if side==1 else "RightHand",-1))
		if hand<0: continue
		var socket:=BoneAttachment3D.new()
		socket.name="ImportedWeaponSocket"+str(side)
		rig.add_child(socket)
		socket.bone_name=rig.get_bone_name(hand)
		socket.transform=rig.get_bone_global_pose(hand)
		var prop=preload("res://combat_armory.gd").instance(job,branch,weapon_tier(character_level))
		socket.add_child(prop)
		var scale_factor:Vector3=(inventory_model.global_transform.affine_inverse()*socket.global_transform).basis.get_scale().abs()
		prop.scale=Vector3.ONE/scale_factor
	pose.bind(inventory_model,rig,joints)
	pose.begin(job,branch,item,.70)
	inventory_preview_motion["combat_pose"]=pose

func play_skill_demo():
	if skill_selected<0 or not is_instance_valid(inventory_model):
		return
	if skill_demo_tween != null and skill_demo_tween.is_valid():
		skill_demo_tween.kill()
	if is_instance_valid(skill_demo_fx):
		skill_demo_fx.queue_free()
	var stage := inventory_model.get_parent() as Node3D
	if stage == null:
		return
	var item: Dictionary = SKILLS[skill_selected]
	var aoe := float(item["radius"])>0.0
	if skill_group(str(item["role"]))!=0:
		return
	prepare_demo_weapon(item)
	var uses_clip := preview_action(inventory_preview_motion,"dash" if item.has("mobility") else ("cast" if skill_job in [3,4] else "attack"))
	inventory_model.rotation = Vector3(0,0,0)
	inventory_model.position = Vector3.ZERO
	skill_demo_fx = Node3D.new()
	stage.add_child(skill_demo_fx)
	var effect := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = [Color("#f6aa39"),Color("#dd514a"),Color("#9669d9"),Color("#72ba59"),Color("#e2ad43")][skill_job]
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	effect.material_override = mat
	skill_demo_fx.add_child(effect)
	if aoe:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.88
		ring.outer_radius = 1.0
		ring.rings = 24
		ring.ring_segments = 12
		effect.mesh = ring
		effect.position.y = 0.08
		if item.get("center","target")=="target":
			effect.position.z = minf(float(item["range"])*0.3,2.0)
		effect.scale = Vector3(0.25,0.15,0.25)
	else:
		var target := mesh(skill_demo_fx,Vector3(0.45,1.1,0.45),Vector3(0,0.55,1.65),Color("#52626a"))
		var slash := BoxMesh.new()
		slash.size = Vector3(0.10,0.18,1.1)
		effect.mesh = slash
		effect.position = Vector3(0,1.05,0.65)
		effect.rotation.z = 0.6
		target.visible = true
	skill_demo_tween = inventory_model.create_tween()
	if str(item.get("mobility",""))=="charge":
		skill_demo_tween.tween_property(inventory_model,"position:z",1.3,0.2)
	elif str(item.get("mobility",""))=="retreat":
		skill_demo_tween.tween_property(inventory_model,"position:z",-1.3,0.32)
	if uses_clip:
		if aoe:
			skill_demo_tween.tween_property(effect,"scale",Vector3(float(item["radius"])*0.5,0.15,float(item["radius"])*0.5),0.65)
		else:
			skill_demo_tween.tween_property(effect,"position:z",1.65,0.45)
	elif aoe:
		skill_demo_tween.tween_property(inventory_model,"rotation:y",TAU,0.65)
		skill_demo_tween.parallel().tween_property(effect,"scale",Vector3(float(item["radius"])*0.5,0.15,float(item["radius"])*0.5),0.65)
	else:
		skill_demo_tween.tween_property(inventory_model,"rotation:y",-0.65,0.18)
		skill_demo_tween.tween_property(inventory_model,"rotation:y",0.65,0.18)
		skill_demo_tween.parallel().tween_property(effect,"position:z",1.65,0.18)
		skill_demo_tween.tween_property(inventory_model,"rotation:y",0.0,0.2)
	skill_demo_tween.tween_callback(func():
		if is_instance_valid(skill_demo_fx):
			skill_demo_fx.queue_free()
		if is_instance_valid(inventory_model):
			inventory_model.rotation.y=inventory_yaw
			inventory_model.position=Vector3.ZERO
	)

# Offline test counterpart. Offers reserve bag slots; no assets move until both confirm.
func clear_trade_request():
	trade_request_partner = null
	trade_request_seconds = 0.0
	trade_request_incoming = false
	trade_request_serial += 1
	if is_instance_valid(trade_request_panel):
		trade_request_panel.hide()
		trade_request_panel.queue_free()
	trade_request_panel = null
	trade_request_label = null

func update_trade_request_label():
	if is_instance_valid(trade_request_label) and is_instance_valid(trade_request_partner):
		var name := str(trade_request_partner.get_meta("title",""))
		trade_request_label.text = (name+tr3(" ขอแลกเปลี่ยนกับคุณ"," wants to trade with you"," 请求与你交易") if trade_request_incoming else tr3("รอ ","Waiting for ","等待 ")+name)+" · "+str(ceili(trade_request_seconds))+" s"

# Receiver-side entry point; network delivery will call this with the verified sender.
func receive_trade_request(partner: Node3D) -> bool:
	if in_training_map:
		return false
	if is_instance_valid(partner) and blocked_names.has(str(partner.get_meta("title",""))):
		return false
	if not active or player_dead or trade_active or trade_request_seconds>0.0 or not target_is_player(partner) or float(partner.get_meta("hp",0.0))<=0.0:
		return false
	clear_trade_request()
	trade_request_result = "pending"
	trade_request_incoming = true
	trade_request_partner = partner
	trade_request_seconds = TRADE_REQUEST_TIMEOUT
	var serial := trade_request_serial
	trade_request_panel = Panel.new()
	trade_request_panel.name = "IncomingTradeRequest"
	trade_request_panel.z_index = 20
	trade_request_panel.add_theme_stylebox_override("panel",flat(Color(0.10,0.15,0.18,0.96)))
	at(ui,trade_request_panel,Vector2(420,294),Vector2(440,132))
	layout_trade_prompt(responsive_size if responsive_size.x>0.0 else get_viewport().get_visible_rect().size)
	trade_request_label = label_at(trade_request_panel,"",Vector2(12,10),Vector2(416,52))
	trade_request_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trade_request_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	trade_request_label.clip_text = true
	trade_request_label.add_theme_font_size_override("font_size",17)
	update_trade_request_label()
	var accept := fixed_button(trade_request_panel,tr3("ยอมรับ","Accept","接受"),Vector2(12,72),Vector2(204,48),func(): respond_incoming_trade_request(partner,true,serial))
	accept.name = "AcceptTradeRequest"
	accept.add_theme_stylebox_override("normal",flat(Color("#367a56")))
	var decline := fixed_button(trade_request_panel,tr3("ยกเลิก","Cancel","取消"),Vector2(224,72),Vector2(204,48),func(): respond_incoming_trade_request(partner,false,serial))
	decline.name = "DeclineTradeRequest"
	decline.add_theme_stylebox_override("normal",flat(Color("#a65042")))
	cancel_pointer_move()
	mouse_world_pending = false
	target_touch_start.clear()
	refresh_target_panel()
	return true

func respond_incoming_trade_request(partner: Node3D, accepted: bool, serial: int) -> bool:
	if not trade_request_incoming or serial!=trade_request_serial or trade_request_seconds<=0.0 or not is_instance_valid(partner) or partner!=trade_request_partner:
		return false
	if not accepted:
		trade_request_result = "declined"
		cancel_trade_request(tr3("ปฏิเสธคำขอแลกเปลี่ยนแล้ว","Trade request declined","已拒绝交易请求"))
		return true
	if not active or player_dead or trade_active or not target_is_player(partner) or float(partner.get_meta("hp",0.0))<=0.0:
		trade_request_result = "unavailable"
		cancel_trade_request(tr3("ไม่สามารถเริ่มแลกเปลี่ยนได้","Unable to start trade","无法开始交易"))
		return false
	var name := str(partner.get_meta("title",""))
	clear_trade_request()
	trade_request_result = "accepted"
	_open_trade_session(name,partner)
	return trade_active

func gm_test_incoming_trade():
	if not gm_allowed():
		return
	for ally in support_allies:
		if float(ally.get_meta("hp",0.0))>0.0:
			if receive_trade_request(ally) and is_instance_valid(gm_panel):
				gm_panel.hide()
			return

func request_trade(partner: Node3D) -> bool:
	if in_training_map:
		return false
	if is_instance_valid(partner) and blocked_names.has(str(partner.get_meta("title",""))):
		return false
	if not active or player_dead or trade_active or bag.visible or hud_menu_open() or trade_request_seconds>0.0 or not target_is_player(partner) or locked_player!=partner or float(partner.get_meta("hp",0.0))<=0.0:
		return false
	clear_trade_request()
	trade_request_partner = partner
	trade_request_seconds = TRADE_REQUEST_TIMEOUT
	var serial := trade_request_serial
	trade_request_panel = Panel.new()
	trade_request_panel.add_theme_stylebox_override("panel",flat(Color(0.10,0.15,0.18,0.96)))
	at(ui,trade_request_panel,Vector2(420,152),Vector2(440,204))
	layout_trade_prompt(responsive_size if responsive_size.x>0.0 else get_viewport().get_visible_rect().size)
	trade_request_label = label_at(trade_request_panel,"",Vector2(12,10),Vector2(416,32))
	trade_request_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	trade_request_label.clip_text = true
	update_trade_request_label()
	label_at(trade_request_panel,tr3("ส่งคำขอแล้ว รออีกฝ่ายยืนยัน","Request sent. Awaiting response.","请求已发送，等待对方确认"),Vector2(12,45),Vector2(416,30))
	# Offline prototype: explicit test controls simulate the recipient's decision.
	label_at(trade_request_panel,tr3("จำลองการตอบของผู้เล่นอีกฝ่าย (ทดสอบ)","Simulate recipient response (offline test)","模拟对方回应（离线测试）"),Vector2(12,80),Vector2(416,28))
	var accept := fixed_button(trade_request_panel,tr3("ทดสอบ: ตอบรับ","Test: Accept","测试：接受"),Vector2(12,113),Vector2(204,40),func(): respond_trade_request(partner,true,serial))
	accept.add_theme_stylebox_override("normal",flat(Color("#367a56")))
	var decline := fixed_button(trade_request_panel,tr3("ทดสอบ: ปฏิเสธ","Test: Decline","测试：拒绝"),Vector2(224,113),Vector2(204,40),func(): respond_trade_request(partner,false,serial))
	decline.add_theme_stylebox_override("normal",flat(Color("#a65042")))
	fixed_button(trade_request_panel,tr3("ยกเลิกคำขอของฉัน","Cancel my request","取消我的请求"),Vector2(12,160),Vector2(416,34),func(): cancel_trade_request(tr3("ยกเลิกคำขอแลกเปลี่ยนแล้ว","Trade request cancelled","已取消交易请求")))
	combat_message(tr3("ส่งคำขอแลกเปลี่ยนแล้ว","Trade request sent","交易请求已发送"))
	refresh_target_panel()
	return true

func cancel_trade_request(message: String):
	clear_trade_request()
	if not message.is_empty():
		combat_message(message)
	refresh_target_panel()

func respond_trade_request(partner: Node3D, accepted: bool, serial: int) -> bool:
	if trade_request_incoming or serial!=trade_request_serial or trade_request_seconds<=0.0 or not is_instance_valid(partner) or partner!=trade_request_partner:
		return false
	if not accepted:
		cancel_trade_request(tr3("อีกฝ่ายไม่รับข้อเสนอ","The other player declined your offer","对方拒绝了你的交易请求"))
		return true
	if not active or player_dead or trade_active or not target_is_player(partner) or float(partner.get_meta("hp",0.0))<=0.0 or bag.visible:
		cancel_trade_request(tr3("ไม่สามารถเริ่มแลกเปลี่ยนได้","Unable to start trade","无法开始交易"))
		return false
	var name := str(partner.get_meta("title",""))
	clear_trade_request()
	_open_trade_session(name,partner)
	return trade_active

func tick_trade_request(delta: float):
	if trade_request_seconds<=0.0:
		return
	if not target_is_player(trade_request_partner) or float(trade_request_partner.get_meta("hp",0.0))<=0.0 or player_dead:
		cancel_trade_request(tr3("อีกฝ่ายไม่พร้อมแลกเปลี่ยน","Other player unavailable","对方无法交易"))
		return
	trade_request_seconds = maxf(0.0,trade_request_seconds-delta)
	if trade_request_seconds<=0.0:
		trade_request_result = "timeout"
		cancel_trade_request(tr3("หมดเวลารอการตอบรับ","Trade request timed out","交易请求超时"))
	else:
		update_trade_request_label()

func _open_trade_session(partner_name: String = "Test ally", partner: Node3D = null):
	shop_mode=-1
	set_hud_menu_expanded(false)
	close_hud_menu()
	cancel_pointer_move()
	if player_dead or not active or trade_active:
		return
	cancel_revive()
	follow_player = null
	trade_partner_name = partner_name
	trade_partner_unit = partner
	if target_is_player(partner):
		trade_other_items = partner.get_meta("trade_items",{}).duplicate(true)
		trade_other_balance = int(partner.get_meta("trade_gold",0))
	trade_active = true
	trade_review = false
	trade_offer.clear()
	trade_other_offer.clear()
	trade_gold = 0
	trade_other_gold = 0
	trade_ready = [false,false]
	trade_confirmed = [false,false]
	trade_revision += 1
	trade_review_revision = -1
	trade_notice = ""
	bag_tab = 4
	page = 0
	selected = -1
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	move_id = -1
	touches.clear()
	pinch = 0.0
	if is_instance_valid(support_panel):
		support_panel.hide()
	if is_instance_valid(gm_panel):
		gm_panel.hide()
	bag.show()
	draw_bag()

func trade_changed():
	trade_revision += 1
	trade_ready = [false,false]
	trade_confirmed = [false,false]
	trade_review = false
	trade_review_revision = -1

# Source-index reservations stay independent; visible stacks merge by item identity.
func trade_groups(offer: Dictionary) -> Array:
	var groups := []
	for index in offer:
		var entry: Variant = offer[index]
		var remaining := item_count(entry)
		if item_stackable(entry):
			for group in groups:
				if same_stack(group["entry"],entry):
					var n := mini(remaining,STACK_MAX-item_count(group["entry"]))
					if n>0:
						group["entry"] = item_with_count(entry,item_count(group["entry"])+n)
						remaining -= n
					if remaining==0:
						break
		if remaining>0:
			groups.append({"index":int(index),"entry":item_with_count(entry,remaining)})
	return groups

func trade_available(index: int, other := false) -> int:
	var source := trade_other_items if other else bag_items
	var offer := trade_other_offer if other else trade_offer
	if not source.has(index) or item_bound(source[index]):
		return 0
	return maxi(0,item_count(source[index])-item_count(offer.get(index,"")))

func trade_add(index: int, other := false, amount := 1) -> bool:
	if not trade_active or trade_review or player_dead or index<0 or index>=400:
		return false
	var source := trade_other_items if other else bag_items
	var offer := trade_other_offer if other else trade_offer
	if amount<=0 or amount>trade_available(index,other):
		return false
	var next_offer := offer.duplicate(true)
	next_offer[index] = item_with_count(source[index],item_count(offer.get(index,""))+amount)
	if trade_groups(next_offer).size()>TRADE_LIMIT:
		return false
	offer[index] = next_offer[index]
	trade_changed()
	draw_bag()
	return true

func trade_choose_item(index: int, other := false):
	if not trade_active or trade_review:
		return
	var source := trade_other_items if other else bag_items
	if not source.has(index):
		return
	if item_bound(source[index]):
		trade_notice = tr3("ไอเทมนี้ไม่สามารถแลกเปลี่ยนได้","This item cannot be traded","此物品不可交易")
		update_trade_status()
		return
	var maximum := trade_available(index,other)
	if maximum<=0:
		return
	if not item_stackable(source[index]):
		trade_add(index,other)
		return
	var revision := trade_revision
	var dialog := ConfirmationDialog.new()
	dialog.title = tr3("เลือกจำนวนแลกเปลี่ยน","Trade quantity","选择交易数量")
	dialog.ok_button_text = tr3("ตกลง","OK","确定")
	dialog.cancel_button_text = tr3("ยกเลิก","Cancel","取消")
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(340,120)
	dialog.add_child(box)
	var label := Label.new()
	label.text = item_name(source[index])+"  ·  "+tr3("มี ","Available: ","可用：")+str(maximum)
	box.add_child(label)
	var controls := HBoxContainer.new()
	box.add_child(controls)
	var amount := SpinBox.new()
	amount.min_value = 1
	amount.max_value = maximum
	amount.step = 1
	amount.value = 1
	amount.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(amount)
	button(controls,tr3("สูงสุด","Max","最大"),func(): amount.value=maximum)
	dialog.confirmed.connect(func():
		if trade_active and not trade_review and trade_revision==revision:
			if not trade_add(index,other,int(amount.value)):
				trade_notice = tr3("ช่องเทรดเต็มหรือจำนวนไม่ถูกต้อง","Trade full or invalid quantity","交易栏已满或数量无效")
				update_trade_status()
		dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)
	bag_content.add_child(dialog)
	dialog.popup_centered(Vector2i(420,180))

func trade_remove(index: int, other := false):
	if not trade_active:
		return
	var offer := trade_other_offer if other else trade_offer
	if not offer.has(index):
		return
	cancel_trade(tr3("อีกฝ่ายทำยกเลิกการแลกเปลี่ยน กรุณาเริ่มใหม่","The other player cancelled the trade. Start a new trade.","对方取消交易，请重新发起交易") if other else tr3("นำของออก: ยกเลิกการแลกเปลี่ยน กรุณาเริ่มใหม่","Item removed: trade cancelled. Start a new trade.","移除物品，交易取消，请重新发起"))

func trade_set_gold(amount: int, other := false):
	if not trade_active or trade_review:
		return
	var previous := trade_other_gold if other else trade_gold
	var balance := trade_other_balance if other else gold
	amount = clampi(amount,0,balance)
	if amount==previous:
		return
	if amount<previous:
		cancel_trade(tr3("อีกฝ่ายลดเงินและยกเลิกการแลกเปลี่ยน","The other player reduced gold; trade cancelled.","对方减少金币，交易取消") if other else tr3("ลดจำนวนเงิน: ยกเลิกการแลกเปลี่ยน","Gold reduced: trade cancelled.","减少金币，交易取消"))
		return
	if other:
		trade_other_gold = amount
	else:
		trade_gold = amount
	trade_changed()
	update_trade_status()

func trade_test_add():
	for index in trade_other_items:
		if trade_available(int(index),true)>0:
			trade_choose_item(int(index),true)
			return

func trade_test_remove():
	if not trade_other_offer.is_empty():
		trade_remove(int(trade_other_offer.keys()[0]),true)

func trade_prepare() -> Dictionary:
	if not trade_active or player_dead or trade_gold<0 or trade_other_gold<0 or gold<trade_gold or trade_other_balance<trade_other_gold:
		return {}
	if trade_groups(trade_offer).size()>TRADE_LIMIT or trade_groups(trade_other_offer).size()>TRADE_LIMIT:
		return {}
	if trade_offer.is_empty() and trade_other_offer.is_empty() and trade_gold==0 and trade_other_gold==0:
		return {}
	var next_bag := bag_items.duplicate(true)
	var next_other := trade_other_items.duplicate(true)
	for side in range(2):
		var source := next_bag if side==0 else next_other
		var offer := trade_offer if side==0 else trade_other_offer
		for index in offer:
			if not source.has(index) or item_bound(source[index]):
				return {}
			var entry: Variant = source[index]
			var offered: Variant = offer[index]
			if item_stackable(entry):
				if not same_stack(entry,offered):
					return {}
			elif entry!=offered:
				return {}
			if not take_item_count(source,int(index),item_count(offered)):
				return {}
	for side in range(2):
		var target := next_other if side==0 else next_bag
		var offer := trade_offer if side==0 else trade_other_offer
		for entry in offer.values():
			if not add_item_count(target,entry,item_count(entry)):
				return {}
	return {"bag":next_bag,"other":next_other}

func trade_valid() -> bool:
	return not trade_prepare().is_empty()

func trade_accept(other := false):
	if not trade_active or trade_review:
		return
	if not trade_valid():
		trade_notice = tr3("ตรวจสอบของ เงิน และช่องว่างในกระเป๋า","Check items, gold and bag space","请检查物品、金币和背包空间")
		update_trade_status()
		return
	trade_ready[1 if other else 0] = true
	if trade_ready[0] and trade_ready[1]:
		trade_review = true
		trade_review_revision = trade_revision
		trade_confirmed = [false,false]
		draw_bag()
	else:
		update_trade_status()

func trade_insert(target: Dictionary, item: String):
	for index in range(400):
		if not target.has(index):
			target[index] = item
			return

func trade_confirm(other := false) -> bool:
	if not trade_active or not trade_review:
		return false
	if trade_review_revision!=trade_revision or not trade_valid():
		cancel_trade(tr3("รายการเปลี่ยนแปลงหรือพื้นที่ไม่พอ: ยกเลิก","Offer changed or insufficient space: cancelled","内容变化或空间不足，交易取消"))
		return false
	trade_confirmed[1 if other else 0] = true
	if not trade_confirmed[0] or not trade_confirmed[1]:
		draw_bag()
		return false
	# Commit only a fully validated, count-aware exchange.
	var prepared := trade_prepare()
	if prepared.is_empty():
		cancel_trade(tr3("รายการเปลี่ยนแปลง","Offer changed","交易内容变化"))
		return false
	bag_items = prepared["bag"]
	trade_other_items = prepared["other"]
	gold = gold-trade_gold+trade_other_gold
	trade_other_balance = trade_other_balance-trade_other_gold+trade_gold
	if target_is_player(trade_partner_unit):
		trade_partner_unit.set_meta("trade_items",trade_other_items.duplicate(true))
		trade_partner_unit.set_meta("trade_gold",trade_other_balance)
	save_character_progress()
	finish_trade(tr3("แลกเปลี่ยนสำเร็จ","Trade completed","交易成功"))
	return true

func finish_trade(message: String, show_notice := true):
	trade_active = false
	trade_review = false
	trade_offer.clear()
	trade_other_offer.clear()
	trade_gold = 0
	trade_other_gold = 0
	trade_ready = [false,false]
	trade_confirmed = [false,false]
	trade_revision += 1
	trade_review_revision = -1
	trade_notice = message
	bag_tab = 0
	page = 0
	if is_instance_valid(bag):
		draw_bag()
		if show_notice:
			var popup := AcceptDialog.new()
			popup.title = tr3("แลกเปลี่ยน","Trade","交易")
			popup.dialog_text = message
			popup.confirmed.connect(popup.queue_free)
			popup.canceled.connect(popup.queue_free)
			bag.add_child(popup)
			popup.popup_centered(Vector2i(510,145))

func cancel_trade(message: String, show_notice := true):
	if trade_active:
		finish_trade(message,show_notice)

func trade_heading(parent: Control, title: String, pos: Vector2, size: Vector2, font_size := 18) -> Label:
	var l := skill_label(parent,title,pos,size,font_size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func trade_slot(item: String, pos: Vector2, action: Callable, reserved := false, tile_size := 64.0, count := 0) -> Button:
	# Empty button plus clipped child label avoids theme/text minimum-size expansion.
	var b := Button.new()
	b.text = ""
	b.pressed.connect(action)
	b.tooltip_text = item_display_name(item)
	b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if reserved else Color.WHITE))
	b.add_theme_stylebox_override("disabled",flat(Color("#aaa9a5") if reserved else Color.WHITE))
	b.add_theme_stylebox_override("hover",flat(Color("#eee5d1")))
	b.add_theme_stylebox_override("pressed",flat(Color("#aaa9a5")))
	b.add_theme_stylebox_override("focus",flat(Color(0,0,0,0)))
	b.custom_minimum_size = Vector2(tile_size,tile_size)
	b.disabled = item.is_empty() or trade_review or reserved
	at(bag_content,b,pos,Vector2(tile_size,tile_size))
	if not visual_armor_data(item).is_empty():
		style_armor_button(b,item,reserved)
	elif not item.is_empty():
		var symbol := item_symbol(item)
		var caption := Label.new()
		caption.text = symbol
		caption.clip_text = true
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption.add_theme_font_size_override("font_size",12 if tile_size<50.0 else 15)
		at(b,caption,Vector2.ZERO,Vector2(tile_size,tile_size))
		stack_badge(b,count,Vector2(tile_size,tile_size))
		b.clip_contents = true
	return b

func update_trade_status():
	if not is_instance_valid(trade_status_label):
		return
	var own := tr3("พร้อม","Ready","已准备") if trade_ready[0] else tr3("ยังไม่พร้อม","Not ready","未准备")
	var other := tr3("พร้อม","Ready","已准备") if trade_ready[1] else tr3("ยังไม่พร้อม","Not ready","未准备")
	trade_status_label.text = trade_notice
	for side in range(trade_ready_labels.size()):
		if is_instance_valid(trade_ready_labels[side]):
			trade_ready_labels[side].text = own if side==0 else other
			trade_ready_labels[side].add_theme_color_override("font_color",Color("#356443") if trade_ready[side] else Color("#795642"))

func draw_trade():
	trade_ready_labels.clear()
	trade_heading(bag_content,tr3("แลกเปลี่ยน • คู่ทดสอบออฟไลน์","Trade • Offline test partner","交易 • 离线测试伙伴"),Vector2(12,8),Vector2(340,42),20)
	for i in range(3):
		fixed_button(bag_content,["TH","EN","CN"][i],Vector2(895+i*65,14),Vector2(58,40),func(): change_lang(i))
	var close := fixed_button(bag_content,"X",Vector2(1102,14),Vector2(70,40),func(): cancel_trade(tr3("ยกเลิกการแลกเปลี่ยน","Trade cancelled","交易取消")))
	close.add_theme_stylebox_override("normal",flat(Color("#b94141")))
	close.add_theme_color_override("font_color",Color.WHITE)
	close.name = "TradeClose"
	close.tooltip_text = tr3("ยกเลิกการแลกเปลี่ยน","Cancel trade","取消交易")
	for i in range(3):
		var x := 0.0 if i==0 else 596.0+float(i-1)*298.0
		var w := 596.0 if i==0 else 298.0
		var panel := Panel.new()
		panel.add_theme_stylebox_override("panel",flat(Color(0.99,0.97,0.91,0.70)))
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		at(bag_content,panel,Vector2(x,64),Vector2(w,512))
		panel.name = "TradeColumn"+str(i)
	var bag_heading := trade_heading(bag_content,tr3("กระเป๋าของฉัน","My bag","我的背包"),Vector2(8,72),Vector2(580,32))
	bag_heading.name = "TradeBagName"
	var own_heading := trade_heading(bag_content,character_name,Vector2(604,72),Vector2(282,32))
	own_heading.name = "TradeOwnName"
	own_heading.tooltip_text = character_name
	var other_heading := trade_heading(bag_content,trade_partner_name,Vector2(902,72),Vector2(282,32))
	other_heading.name = "TradePartnerName"
	other_heading.tooltip_text = trade_partner_name
	for i in range(TRADE_BAG_PAGE_SIZE):
		var index := page*TRADE_BAG_PAGE_SIZE+i
		var entry: Variant = bag_items.get(index,"")
		var remaining := trade_available(index)
		var tile := trade_slot(item_name(entry),Vector2(9+(i%10)*58,112+floori(float(i)/10.0)*58),func(): trade_choose_item(index),remaining<=0 and not item_bound(entry),56.0,remaining if item_stackable(entry) else 0)
		tile.name = "TradeBagSlot"+str(i)
	var prev := fixed_button(bag_content,"‹",Vector2(9,420),Vector2(56,36),func(): page=maxi(0,page-1); draw_bag())
	prev.disabled = page==0
	trade_heading(bag_content,str(page+1)+"/8  ·  "+str(bag_items.size())+"/400",Vector2(74,420),Vector2(448,36),14)
	var next := fixed_button(bag_content,"›",Vector2(531,420),Vector2(56,36),func(): page=mini(TRADE_BAG_LAST_PAGE,page+1); draw_bag())
	next.disabled = page==TRADE_BAG_LAST_PAGE
	skill_label(bag_content,tr3("เงินในกระเป๋า: ","Gold in bag: ","背包金币：")+str(gold),Vector2(9,473),Vector2(578,36),16)
	for side in range(2):
		var offer := trade_offer if side==0 else trade_other_offer
		var groups := trade_groups(offer)
		var x := 630.0+float(side)*298.0
		for i in range(TRADE_LIMIT):
			var index := int(groups[i]["index"]) if i<groups.size() else -1
			var entry: Variant = groups[i]["entry"] if i<groups.size() else ""
			var slot := trade_slot(item_name(entry),Vector2(x+(i%4)*58,112+floori(float(i)/4.0)*58),func(): trade_remove(index,side==1),false,56.0,item_count(entry) if item_stackable(entry) else 0)
			slot.name = "TradeOffer"+str(side)+"_"+str(i)
		skill_label(bag_content,tr3("จำนวนเงิน","Gold","金币"),Vector2(x,420),Vector2(88,36),14)
		var amount := SpinBox.new()
		amount.min_value = 0
		amount.max_value = gold if side==0 else trade_other_balance
		amount.step = 1
		amount.value = trade_gold if side==0 else trade_other_gold
		amount.editable = not trade_review
		at(bag_content,amount,Vector2(x+90,420),Vector2(140,36))
		amount.name = "TradeGold"+str(side)
		amount.add_theme_font_size_override("font_size",14)
		amount.value_changed.connect(func(value): trade_set_gold(int(value),side==1))
		var accept := fixed_button(bag_content,tr3("ตกลงแลกเปลี่ยน","Accept trade","同意交易") if side==0 else tr3("ทดสอบ: อีกฝ่ายตกลง","Test: other accepts","测试：对方同意"),Vector2(x,473),Vector2(230,36),func(): trade_accept(side==1))
		accept.name = "TradeAccept"+str(side)
		accept.add_theme_font_size_override("font_size",14)
		accept.size = Vector2(230,36)
		accept.disabled = trade_review
		var ready := trade_heading(bag_content,"",Vector2(x,515),Vector2(230,36),14)
		ready.size = Vector2(230,36)
		ready.name = "TradeReady"+str(side)
		trade_ready_labels.append(ready)
	fixed_button(bag_content,tr3("ทดสอบ: เพิ่มของ","Test: add item","测试：添加"),Vector2(9,598),Vector2(282,36),trade_test_add).disabled = trade_review
	fixed_button(bag_content,tr3("ทดสอบ: ถอนของ","Test: remove item","测试：移除"),Vector2(305,598),Vector2(282,36),trade_test_remove).disabled = trade_other_offer.is_empty() or trade_review
	trade_status_label = skill_label(bag_content,"",Vector2(357,8),Vector2(530,44),13)
	trade_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	update_trade_status()
	if trade_review:
		draw_trade_review()

func draw_trade_review():
	trade_review_panel = Panel.new()
	trade_review_panel.add_theme_stylebox_override("panel",flat(Color("#eee5d1")))
	at(bag_content,trade_review_panel,Vector2(246,80),Vector2(700,480))
	trade_heading(trade_review_panel,tr3("ตรวจสอบก่อนยืนยันครั้งสุดท้าย","Review before final confirmation","最终确认前检查"),Vector2(12,10),Vector2(676,40),22)
	for side in range(2):
		var offer := trade_offer if side==0 else trade_other_offer
		var x := 16.0+float(side)*344.0
		trade_heading(trade_review_panel,(character_name+" · "+tr3("ส่ง","Send","发送")) if side==0 else (trade_partner_name+" · "+tr3("ได้รับ","Receive","接收")),Vector2(x,55),Vector2(328,32))
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		at(trade_review_panel,scroll,Vector2(x,92),Vector2(328,220))
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(list)
		for group in trade_groups(offer):
			var l := Label.new()
			var entry: Variant = group["entry"]
			l.text = item_name(entry)+" × "+str(item_count(entry))
			list.add_child(l)
		if offer.is_empty():
			var l := Label.new()
			l.text = tr3("ไม่มีไอเทม","No items","无物品")
			list.add_child(l)
		trade_heading(trade_review_panel,tr3("เงิน: ","Gold: ","金币：")+str(trade_gold if side==0 else trade_other_gold),Vector2(x,316),Vector2(328,30))
		var confirm := fixed_button(trade_review_panel,tr3("ยืนยันและตกลง","Confirm & trade","确认交易") if side==0 else tr3("ทดสอบ: อีกฝ่ายยืนยัน","Test: other confirms","测试：对方确认"),Vector2(x,357),Vector2(328,50),func(): trade_confirm(side==1))
		confirm.disabled = trade_confirmed[side]
		if trade_confirmed[side]:
			confirm.text = tr3("ยืนยันแล้ว","Confirmed","已确认")
	fixed_button(trade_review_panel,tr3("ยกเลิก","Cancel","取消"),Vector2(180,420),Vector2(340,46),func(): cancel_trade(tr3("ยกเลิกการแลกเปลี่ยน","Trade cancelled","交易取消")))

func draw_storage():
	label_at(bag_content,tr3("คลังเก็บของ (ทดสอบ)","Storage (test)","仓库（测试）"),Vector2(22,72),Vector2(550,40))
	label_at(bag_content,tr3("กระเป๋า","Bag","背包"),Vector2(612,72),Vector2(550,40))
	for side in range(2):
		var grid := GridContainer.new()
		grid.columns = 8
		grid.add_theme_constant_override("h_separation",4)
		grid.add_theme_constant_override("v_separation",4)
		at(bag_content,grid,Vector2(22+590*side,118),Vector2(550,350))
		var items := storage_items if side==0 else bag_items
		var p := storage_page if side==0 else page
		for i in range(40):
			var index := p*40+i
			var entry: Variant = items.get(index,"")
			var item := item_name(entry)
			var b := button(grid,item_symbol(item),func(): select_storage(side,index))
			stack_badge(b,item_count(entry) if item_stackable(entry) else 0,Vector2(INVENTORY_SLOT,INVENTORY_SLOT))
			b.custom_minimum_size = Vector2(INVENTORY_SLOT,INVENTORY_SLOT)
			b.tooltip_text = item_display_name(item)
			var chosen := storage_selected==index if side==0 else selected==index
			b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if chosen else Color.WHITE))
			style_armor_button(b,item,chosen)
		fixed_button(bag_content,"‹",Vector2(22+590*side,470),Vector2(60,42),func(): storage_turn(side,-1))
		label_at(bag_content,str(p+1)+"/10",Vector2(100+590*side,470),Vector2(100,42))
		fixed_button(bag_content,"›",Vector2(210+590*side,470),Vector2(60,42),func(): storage_turn(side,1))
	fixed_button(bag_content,tr3("ฝากไอเทม","Deposit item","存入物品"),Vector2(612,526),Vector2(220,48),func(): transfer_item(false))
	fixed_button(bag_content,tr3("ถอนไอเทม","Withdraw item","取出物品"),Vector2(22,526),Vector2(220,48),func(): transfer_item(true))
	fixed_button(bag_content,tr3("ฝาก/ถอนเงิน","Gold transfer","金币存取"),Vector2(252,526),Vector2(220,48),money_dialog)
	label_at(bag_content,tr3("เงินในคลัง: ","Stored gold: ","仓库金币: ")+str(stored_gold),Vector2(252,570),Vector2(340,28))

func select_storage(side: int, index: int):
	if side == 0:
		storage_selected = index
		selected = -1
	else:
		selected = index
		storage_selected = -1
	draw_bag()

func storage_turn(side: int, step: int):
	if side == 0:
		storage_page = clampi(storage_page+step,0,9)
		storage_selected = -1
	else:
		page = clampi(page+step,0,9)
		selected = -1
	draw_bag()

func transfer_item(withdraw: bool):
	if not can_open_storage():
		return
	var source := storage_items if withdraw else bag_items
	var target := bag_items if withdraw else storage_items
	var index := storage_selected if withdraw else selected
	if not source.has(index):
		return
	var entry: Variant = source[index]
	if add_item_count(target,entry,item_count(entry)):
		source.erase(index)
		save_character_progress()
	selected = -1
	storage_selected = -1
	draw_bag()

func money_dialog():
	var dialog := ConfirmationDialog.new()
	dialog.title = tr3("ฝาก/ถอนเงิน","Gold transfer","金币存取")
	dialog.ok_button_text = tr3("ฝาก","Deposit","存入")
	dialog.add_button(tr3("ถอน","Withdraw","取出"),true,"withdraw")
	var amount := SpinBox.new()
	amount.min_value = 0
	amount.max_value = 1000000000
	amount.step = 1
	dialog.add_child(amount)
	dialog.confirmed.connect(func(): transfer_gold(int(amount.value),false); dialog.queue_free())
	dialog.custom_action.connect(func(_action): transfer_gold(int(amount.value),true); dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	bag.add_child(dialog)
	dialog.popup_centered(Vector2i(360,160))

func transfer_gold(amount: int, withdraw: bool):
	if amount<=0 or not can_open_storage():
		return
	if withdraw and stored_gold >= amount:
		stored_gold -= amount
		gold += amount
	elif not withdraw and gold >= amount:
		gold -= amount
		stored_gold += amount
	save_character_progress()
	draw_bag()

func toggle_bag():
	set_hud_menu_expanded(false)
	close_hud_menu()
	if trade_request_seconds>0.0 and not trade_request_incoming:
		cancel_trade_request(tr3("ยกเลิกคำขอแลกเปลี่ยนแล้ว","Trade request cancelled","已取消交易请求"))
	cancel_pointer_move()
	mouse_world_pending = false
	mouse_orbit_active = false
	target_touch_start.clear()
	if trade_active:
		cancel_trade(tr3("ยกเลิกการแลกเปลี่ยน","Trade cancelled","交易取消"))
		return
	if player_dead:
		return
	bag.visible = not bag.visible
	shop_mode=-1
	shop_session=0
	shop_cash=false
	if bag.visible:
		if bag_tab==1 and not can_open_storage():
			bag_tab=0
		page=clampi(page,0,9)
		draw_bag()
	else:
		storage_remote=false
	if bag.visible:
		cancel_revive()
		if is_instance_valid(gm_panel):
			gm_panel.hide()
	if bag.visible and is_instance_valid(support_panel):
		support_panel.hide()
	inventory_drag_id = -1
	inventory_mouse_drag = false
	touches.clear()
	move_id = -1
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	pinch = 0.0

func equip_selected():
	if player_dead or fashion or not bag_items.has(selected) or item_stackable(bag_items[selected]) or item_bound(bag_items[selected]):
		return
	var item := item_name(bag_items[selected])
	var is_core := not core_item_data(item).is_empty()
	var is_weapon := item=="Starter sword" or TEST_WEAPONS.has(item) or is_special_weapon(item) or not normal_weapon_data(item).is_empty()
	if is_weapon and not can_equip_weapon(item):
		core_feedback(tr3("อาวุธต้องตรงอาชีพและเลเวล","Weapon requires matching class and level","武器需要对应职业和等级"))
		return
	if is_core and not can_equip_core(item):
		var required_rank := int(core_item_data(item).get("tier",0))
		core_feedback(tr3("ต้อง Lv.35 อาชีพตรงกัน และสกิล Core ขั้น ","Requires Lv.35, matching class and Core rank ","需要35级、对应职业及核心技能等级 ")+str(required_rank))
		return
	var key := equipment_slot_for(item)
	if key.is_empty() or not can_equip_item(item):
		core_feedback(tr3("ไอเทมไม่ตรงอาชีพหรือยังสวมใส่ไม่ได้","Item not eligible for this class or level","物品职业或等级不符"))
		return
	if equipped.has(key):
		if not is_weapon and not key in ARMOR_PARTS:
			return
		bag_items[selected] = equipped[key]
	else:
		bag_items.erase(selected)
	equipped[key] = item
	refresh_modular_equipment(key)
	if is_weapon:
		core_combo = 0
		refresh_weapon_model()
		refresh_core_hud()
	selected = -1
	if is_core:
		core_combo = 0
		refresh_core_hud()
	save_character_progress()
	draw_bag()

func unequip(key: String):
	if fashion or not equipped.has(key):
		return
	for i in range(400):
		if not bag_items.has(i):
			bag_items[i] = equipped[key]
			equipped.erase(key)
			refresh_modular_equipment(key)
			if key=="Right weapon":
				core_combo = 0
				refresh_weapon_model()
				refresh_core_hud()
			if key=="Combat Core":
				core_combo = 0
				refresh_core_hud()
			save_character_progress()
			selected_equip = ""
			draw_bag()
			return

func sort_bag():
	forge_primary=-1
	forge_secondary=-1
	var items := bag_items.values()
	bag_items.clear()
	for entry in items:
		add_item_count(bag_items,entry,item_count(entry))
	selected = -1
	save_character_progress()
	draw_bag()

func create_combat_hud():
	combat_buttons.clear()
	combat_slot_labels.clear()
	dash_buttons.clear()
	combat_hud = Control.new()
	combat_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(ui,combat_hud,Vector2.ZERO,Vector2(1280,720))
	for i in range(8):
		var x := 900.0+(i%4)*82.0
		var b := fixed_button(combat_hud,"",Vector2(x,535+floori(float(i)/4.0)*86),Vector2(76,76),func(): cast_skill_slot(i))
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_stylebox_override("normal",flat(Color(0.10,0.14,0.17,0.84)))
		b.add_theme_stylebox_override("disabled",flat(Color(0.10,0.14,0.17,0.45)))
		b.add_theme_constant_override("icon_max_width",48)
		combat_buttons.append(b)
		var l := label_at(combat_hud,str(i+1),Vector2(x,611+floori(float(i)/4.0)*86),Vector2(76,26))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		combat_slot_labels.append(l)
	basic_button = fixed_button(combat_hud,tr3("โจมตี","Attack","攻击"),Vector2(1130,424),Vector2(100,100),basic_attack)
	basic_button.focus_mode = Control.FOCUS_NONE
	basic_button.add_theme_stylebox_override("normal",flat(Color("#a65042")))
	basic_button.add_theme_font_size_override("font_size",20)
	core_hud_label = label_at(combat_hud,"",Vector2(950,482),Vector2(176,36))
	core_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	core_hud_label.add_theme_font_size_override("font_size",16)
	core_hud_label.add_theme_color_override("font_color",Color("#ffe078"))
	refresh_core_hud()
	create_target_controls()
	var dodge := fixed_button(combat_hud,tr3("หลบ","Dash","闪避"),Vector2(1130,350),Vector2(100,64),func(): start_dash(movement_input()))
	dodge.focus_mode = Control.FOCUS_NONE
	dodge.add_theme_stylebox_override("normal",flat(Color("#42636d")))
	dodge.add_theme_font_size_override("font_size",20)
	dash_buttons.append(dodge)
	dash_speed_label = label_at(combat_hud,"",Vector2(950,318),Vector2(280,28))
	dash_speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dash_speed_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_target_panel()
	combat_status = label_at(combat_hud,"",Vector2(350,610),Vector2(580,44))
	combat_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	create_support_hud()
	revive_label = label_at(combat_hud,"",Vector2(440,458),Vector2(400,30))
	revive_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	revive_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	revive_bar = ProgressBar.new()
	revive_bar.max_value = REVIVE_CAST_SECONDS
	revive_bar.show_percentage = false
	revive_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	revive_bar.add_theme_stylebox_override("background",flat(Color(0.08,0.15,0.12,0.95)))
	revive_bar.add_theme_stylebox_override("fill",flat(Color("#57bc80")))
	at(combat_hud,revive_bar,Vector2(440,490),Vector2(400,18))
	revive_label.hide()
	revive_bar.hide()
	refresh_combat_slots()
	combat_tick(0.0)

func refresh_combat_slots():
	for i in range(skill_slots.size()):
		if not skill_matches_class(skill_slots[i]):
			skill_slots[i] = -1
	if not is_instance_valid(combat_hud):
		return
	for i in range(combat_buttons.size()):
		var b := combat_buttons[i]
		var id: int = skill_slots[i]
		b.icon = null
		b.text = ""
		b.visible = i<available_skill_slots()
		combat_slot_labels[i].visible = b.visible
		b.disabled = id<0 or not b.visible
		b.tooltip_text = "" if id<0 else skill_name(id)
		if id>=0:
			var image := Image.new()
			if image.load_svg_from_string(skill_icon_svg(id))==OK:
				b.icon = ImageTexture.create_from_image(image)
	if is_instance_valid(basic_button):
		basic_button.text = tr3("โจมตี","Attack","攻击")
	if is_instance_valid(support_toggle):
		support_toggle.visible = character_job==4
		support_toggle.text = tr3("บัฟ","Buff","增益")
		support_all.text = tr3("บัฟทั้งหมด","Cast all","全部施放")
		for i in range(support_buttons.size()):
			support_buttons[i].tooltip_text = skill_name(SUPPORT_FIRST+i)+" Lv."+str(support_level(SUPPORT_FIRST+i))+" | "+support_description(support_scaled_item(SUPPORT_FIRST+i))

# Shared support skills for Specialist. Offline allies exercise the same timed
# effects and eligibility as the player; networking/real party authority is later.
func spawn_support_ally(title: String, pos: Vector3, hp: float):
	var ally := Node3D.new()
	world.add_child(ally)
	ally.position = pos
	var model := Node3D.new()
	ally.add_child(model)
	model.name = "Model"
	human(model,false)
	ally.set_meta("title",title)
	ally.set_meta("level",1)
	# Simulated ally represents a Ranger until multiplayer actor profiles exist.
	ally.set_meta("job",2)
	ally.set_meta("trade_items",{0:"Survivor shirt",1:{"item":REVIVE_SCROLL,"count":10,"stackable":true},2:"Starter sword"})
	ally.set_meta("trade_gold",100)
	ally.set_meta("hp",hp)
	ally.set_meta("mp",50.0 if hp>0.0 else 0.0)
	ally.set_meta("buffs",{})
	var label := Label3D.new()
	label.name = "SupportHP"
	label.position.y = 2.4
	label.font_size = 30
	label.pixel_size = 0.009
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	ally.add_child(label)
	support_allies.append(ally)
	update_support_ally(ally)

func support_buffs(unit: Node3D = null) -> Dictionary:
	if unit==null or unit==player:
		return player_buffs
	return unit.get_meta("buffs",{})

func support_value(key: String, unit: Node3D = null) -> float:
	var buffs := support_buffs(unit)
	var record: Dictionary = buffs.get(key,{})
	var value := float(record.get("amount",0.0)) if float(record.get("remaining",0.0))>0.0 else 0.0
	return value+(potion_value(key) if unit==null or unit==player else 0.0)

func support_mana_regen(unit: Node3D = null) -> float:
	if support_value("REGEN",unit)<=0.0:
		return 0.0
	return float(support_buffs(unit).get("REGEN",{}).get("mp_regen",0.0))

func max_health(unit: Node3D = null) -> float:
	var base := 100.0
	if unit==null or unit==player:
		base += (core_attribute("STA")-10.0)*4.0+equipment_stat("HP")+equipment_stat("STA")*4.0
	return (base+support_value("STA",unit)*2.0)*(1.0+support_value("HP",unit)/100.0)

func max_mana(unit: Node3D = null) -> float:
	var base := 100.0
	if unit==null or unit==player:
		base += (core_attribute("INT")-10.0)*3.0+equipment_stat("MP")+equipment_stat("INT")*3.0
	return base*(1.0+support_value("MP",unit)/100.0)

func support_max_level(id: int) -> int:
	return 5 if id>=0 and id<SKILLS.size() and SKILLS[id].get("special",false) else SUPPORT_MAX_LEVEL

func support_level(id: int) -> int:
	return clampi(int(support_levels.get(id,1)),1,support_max_level(id))

func skill_rank_required_level(id: int, rank: int) -> int:
	if id<0 or id>=SKILLS.size():
		return 1
	var step := clampi(rank,1,support_max_level(id))
	if SKILLS[id].get("special",false):
		return step*20
	return 1 if step==1 else step*10

func special_level_available(id: int) -> bool:
	return not SKILLS[id].get("special",false) or character_level>=skill_rank_required_level(id,support_level(id))

func support_progress_key() -> String:
	return (current_account+"|"+(character_profile_id if not character_profile_id.is_empty() else character_name)).sha256_text()

func load_support_progress():
	sp_awarded_level = 1
	core_skill_rank = 0
	support_levels.clear()
	skill_exp.clear()
	skill_exp_items_used.clear()
	support_sp = SUPPORT_TEST_SP
	skill_pp = TEST_PP
	if gm_sandbox_mode:
		support_sp = 100
		return
	var cfg := ConfigFile.new()
	if cfg.load("user://corpsewar_support.cfg")!=OK:
		award_level_sp()
		return
	var key := support_progress_key()
	sp_awarded_level = clampi(int(cfg.get_value(key,"sp_awarded_level",1)),1,MAX_CHARACTER_LEVEL)
	core_skill_rank = clampi(int(cfg.get_value(key,"core_skill_rank",0)),0,CORE_SKILL_MAX)
	var saved: Variant = cfg.get_value(key,"levels",{})
	if saved is Dictionary:
		for id in range(SKILLS.size()):
			support_levels[id] = clampi(int(saved.get(id,1)),1,support_max_level(id))
	var saved_exp: Variant = cfg.get_value(key,"skill_exp",{})
	var saved_items: Variant = cfg.get_value(key,"skill_exp_items_used",{})
	if saved_exp is Dictionary:
		for id in range(SKILLS.size()):
			skill_exp[id] = clampi(int(saved_exp.get(id,0)),0,skill_exp_required(id))
	if saved_items is Dictionary:
		for id in range(SKILLS.size()):
			skill_exp_items_used[id] = clampi(int(saved_items.get(id,0)),0,2)
	# Older builds used SP for support upgrades; migrate that balance to PP once.
	if cfg.has_section_key(key,"pp"):
		support_sp = clampi(int(cfg.get_value(key,"sp",SUPPORT_TEST_SP)),0,SUPPORT_TEST_SP+MAX_CHARACTER_LEVEL-1)
		skill_pp = clampi(int(cfg.get_value(key,"pp",TEST_PP)),0,TEST_PP)
	else:
		skill_pp = clampi(int(cfg.get_value(key,"sp",TEST_PP)),0,TEST_PP)
	award_level_sp()

func award_level_sp():
	if progression_debug_override or character_level<=sp_awarded_level:
		return
	support_sp += character_level-sp_awarded_level
	sp_awarded_level = character_level
	save_support_progress()

func save_support_progress():
	if gm_sandbox_mode or progression_debug_override:
		return
	var cfg := ConfigFile.new()
	cfg.load("user://corpsewar_support.cfg")
	var key := support_progress_key()
	cfg.set_value(key,"levels",support_levels)
	cfg.set_value(key,"skill_exp",skill_exp)
	cfg.set_value(key,"skill_exp_items_used",skill_exp_items_used)
	cfg.set_value(key,"core_skill_rank",core_skill_rank)
	cfg.set_value(key,"sp_awarded_level",sp_awarded_level)
	cfg.set_value(key,"sp",support_sp)
	cfg.set_value(key,"pp",skill_pp)
	cfg.save("user://corpsewar_support.cfg")

func points_available(id: int) -> int:
	return support_sp if skill_point_type(id)=="SP" else skill_pp

func skill_has_exp(id: int) -> bool:
	return id>=0 and id<SKILLS.size() and skill_group(str(SKILLS[id]["role"]))!=2

func skill_exp_required(id: int) -> int:
	if not skill_has_exp(id) or support_level(id)>=support_max_level(id):
		return 0
	return SKILL_EXP_TABLE[support_level(id)-1]

func skill_exp_value(id: int) -> int:
	return clampi(int(skill_exp.get(id,0)),0,skill_exp_required(id))

func award_skill_exp(id: int) -> int:
	if not skill_matches_class(id) or not skill_has_exp(id):
		return 0
	var need := skill_exp_required(id)
	var before := skill_exp_value(id)
	if before>=need:
		return 0
	var gain := maxi(1,roundi(float(SKILLS[id].get("cooldown",1.0))))
	skill_exp[id] = mini(need,before+gain)
	save_support_progress()
	return int(skill_exp[id])-before

func can_use_skill_exp_item(id: int) -> bool:
	return skill_matches_class(id) and skill_has_exp(id) and skill_exp_value(id)<skill_exp_required(id) and int(skill_exp_items_used.get(id,0))<2 and item_total(bag_items,SKILL_EXP_ITEM)>0 and not trade_active

func use_skill_exp_item(id: int) -> bool:
	if not can_use_skill_exp_item(id):
		return false
	var old_bag := bag_items.duplicate(true)
	if not consume_named_item(SKILL_EXP_ITEM):
		return false
	if not save_character_progress():
		bag_items = old_bag
		return false
	skill_exp[id] = mini(skill_exp_required(id),skill_exp_value(id)+ceili(float(skill_exp_required(id))*0.25))
	skill_exp_items_used[id] = int(skill_exp_items_used.get(id,0))+1
	save_support_progress()
	draw_bag()
	return true

func skill_upgrade_scroll(id: int) -> String:
	if id<0 or id>=SKILLS.size() or support_level(id)>=support_max_level(id):
		return ""
	return SKILL_SCROLLS[clampi(floori(float(support_level(id)-1)/2.0),0,4)]

func skill_scroll_label(item: String) -> String:
	if item==SKILL_EXP_ITEM:
		return tr3("ใบ EXP สกิล","Skill EXP manual","技能经验券")
	var idx := SKILL_SCROLLS.find(item)
	if idx<0:
		return item
	return tr3("ใบสกิล ","Skill scroll ","技能券 ")+["I","II","III","IV","V"][idx]

func can_upgrade_skill(id: int) -> bool:
	if id==CORE_SKILL_ID:
		return can_upgrade_core_skill()
	if not skill_matches_class(id):
		return false
	return points_available(id)>0 and support_level(id)<support_max_level(id) and skill_exp_value(id)>=skill_exp_required(id) and item_total(bag_items,skill_upgrade_scroll(id))>0 and character_level>=skill_rank_required_level(id,support_level(id)+1)

func upgrade_support_skill(id: int) -> bool:
	if id==CORE_SKILL_ID:
		return upgrade_core_skill()
	if not can_upgrade_skill(id) or trade_active:
		return false
	var old_bag := bag_items.duplicate(true)
	if not consume_named_item(skill_upgrade_scroll(id)):
		return false
	if not save_character_progress():
		bag_items = old_bag
		return false
	support_levels[id] = support_level(id)+1
	skill_exp[id] = 0
	skill_exp_items_used[id] = 0
	if skill_point_type(id)=="SP":
		support_sp -= 1
	else:
		skill_pp -= 1
	save_support_progress()
	refresh_combat_slots()
	refresh_special_hud()
	if is_instance_valid(bag) and bag.visible:
		draw_bag()
	return true

func attack_skill_power(id: int, level: int = -1) -> float:
	var lv := support_level(id) if level<0 else clampi(level,1,SUPPORT_MAX_LEVEL)
	var data: Dictionary=SKILLS[id]
	var job := int(data["job"])
	var factor := weapon_dps_factor(job,int(data["branch"])) if job>0 else 1.0
	return float(data["power"])*(1.0+0.1*float(lv-1))*factor*float([1.0,0.86,1.0,1.25,1.15][job])

func support_scaled_item(id: int, preview_level: int = -1) -> Dictionary:
	var item: Dictionary = SKILLS[id].duplicate(true)
	var level := support_level(id) if preview_level<0 else clampi(preview_level,1,support_max_level(id))
	var scale := 1.0+0.1*float(level-1)
	if item.get("special",false):
		item["amount"] = SPECIAL_VALUES[level-1]
		item["required_level"] = level*20
	elif str(item["support_key"])=="REGEN":
		item["amount"] = snappedf(float(item["amount"])*scale,0.1)
		item["mp_regen"] = snappedf(3.0*scale,0.1)
	else:
		item["amount"] = float(item["amount"])*level
	item["skill_level"] = level
	return item

func support_description(item: Dictionary) -> String:
	var key := str(item["support_key"])
	var amount := float(item["amount"])
	if item.get("special",false):
		if key=="POWER SURGE":
			return "PvE: "+tr3("ตนเอง ","Self ","自身 ")+surge_percent_text(amount,true,false)+" · "+tr3("เพื่อน ","Ally ","队友 ")+surge_percent_text(amount,false,false)+"\nPvP: "+tr3("ตนเอง ","Self ","自身 ")+surge_percent_text(amount,true,true)+" · "+tr3("เพื่อน ","Ally ","队友 ")+surge_percent_text(amount,false,true)+" / 20s"
		return "DEF -"+str(amount)+"% / 20s | Lv."+str(item["required_level"])
	if key=="REVIVE":
		return tr3("ร่าย 5 วิ • ฟื้น HP/MP ","Cast 5s • Restore HP/MP ","施法5秒 • 恢复生命法力 ")+str(amount)+"%"
	if key=="REGEN":
		return tr3("ฟื้นฟูต่อวินาที ","Restore per second ","每秒恢复 ")+str(amount)+" HP / "+str(item.get("mp_regen",3.0))+" MP"
	var unit := "%" if key in ["HP","MP","DEF","DMG","CRIT DMG","SPEED"] else ""
	return key+" +"+str(amount)+unit+"  /  "+tr3("10 นาที","10 min","10分钟")

func create_support_hud():
	support_buttons.clear()
	support_labels.clear()
	support_toggle = fixed_button(combat_hud,tr3("บัฟ","Buff","增益"),Vector2(876,535),Vector2(76,76),toggle_support_panel)
	support_toggle.focus_mode = Control.FOCUS_NONE
	support_toggle.add_theme_stylebox_override("normal",flat(Color("#367a56")))
	support_status = label_at(combat_hud,"",Vector2(264,200),Vector2(248,30))
	support_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	support_status.add_theme_font_size_override("font_size",15)
	support_panel = Panel.new()
	support_panel.add_theme_stylebox_override("panel",flat(Color(0.08,0.15,0.12,0.92)))
	at(combat_hud,support_panel,Vector2(270,152),Vector2(968,188))
	var title := label_at(support_panel,tr3("Specialist • บัฟทีม","Specialist • Team support","专家 • 团队增益"),Vector2(12,5),Vector2(350,28))
	title.add_theme_font_size_override("font_size",17)
	support_all = fixed_button(support_panel,tr3("บัฟทั้งหมด","Cast all","全部施放"),Vector2(674,4),Vector2(168,30),cast_all_support)
	support_all.focus_mode = Control.FOCUS_NONE
	var close := fixed_button(support_panel,"X",Vector2(850,4),Vector2(36,30),toggle_support_panel)
	close.focus_mode = Control.FOCUS_NONE
	for i in range(SUPPORT_COUNT):
		var id := SUPPORT_FIRST+i
		var x := 10.0+i*68.0
		var button := fixed_button(support_panel,"",Vector2(x,36),Vector2(64,64),func(): cast_support_skill(id))
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_stylebox_override("normal",flat(Color("#e5f1df")))
		button.add_theme_constant_override("icon_max_width",44)
		var image := Image.new()
		if image.load_svg_from_string(skill_icon_svg(id))==OK:
			button.icon = ImageTexture.create_from_image(image)
		button.tooltip_text = skill_name(id)+" Lv."+str(support_level(id))+" | "+support_description(support_scaled_item(id))
		support_buttons.append(button)
		var l := label_at(support_panel,str(SKILLS[id]["support_key"]),Vector2(x,101),Vector2(64,24))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size",12)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		support_labels.append(l)
	support_weapon_button = fixed_button(support_panel,"",Vector2(12,139),Vector2(190,40),cycle_support_weapon)
	support_weapon_button.focus_mode = Control.FOCUS_NONE
	support_level_button = fixed_button(support_panel,"",Vector2(210,139),Vector2(150,40),cycle_support_test_level)
	support_level_button.focus_mode = Control.FOCUS_NONE
	var recipient_button := fixed_button(support_panel,tr3("เลือกผู้รับ","Recipient","选择受益者"),Vector2(370,139),Vector2(150,40),cycle_support_recipient)
	recipient_button.focus_mode = Control.FOCUS_NONE
	support_special_button = fixed_button(support_panel,"",Vector2(894,36),Vector2(64,64),cast_special_support)
	support_special_button.focus_mode = Control.FOCUS_NONE
	support_special_label = label_at(support_panel,"",Vector2(530,139),Vector2(428,40))
	support_special_label.add_theme_font_size_override("font_size",14)
	support_special_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	refresh_special_hud()
	support_toggle.visible = character_job==4
	support_panel.hide()

func cycle_support_weapon():
	support_weapon_path = 1-support_weapon_path
	refresh_special_hud()

func cycle_support_test_level():
	# Rank gates always read the actual character level; GM uses the GM level control.
	refresh_special_hud()

func cycle_support_recipient():
	var candidates: Array[Node3D] = [player]
	candidates.append_array(nearby_support_allies(15.0))
	support_recipient = candidates[(candidates.find(support_recipient)+1)%candidates.size()]
	refresh_special_hud()

func refresh_special_hud():
	if not is_instance_valid(support_special_button):
		return
	var id := SUPPORT_SPECIAL_FIRST+support_weapon_path
	var item := support_scaled_item(id)
	support_weapon_button.text = tr3("ทดสอบ: ค้อน","Test: Hammer","测试：重锤") if support_weapon_path==0 else tr3("ทดสอบ: ถุงมือ","Test: Gauntlet","测试：拳套")
	support_level_button.text = "Lv."+str(character_level)
	support_level_button.disabled = true
	var image := Image.new()
	if image.load_svg_from_string(skill_icon_svg(id))==OK:
		support_special_button.icon = ImageTexture.create_from_image(image)
	support_special_button.tooltip_text = skill_name(id)+" | "+support_description(item)
	support_special_label.text = support_description(item)+" | "+(str(support_recipient.get_meta("title","Self")) if is_instance_valid(support_recipient) else "Self")

func toggle_support_panel():
	if character_job!=4 or not active or bag.visible or hud_menu_open() or not is_instance_valid(support_panel):
		return
	support_panel.visible = not support_panel.visible
	refresh_special_hud()

func cast_all_support():
	if riding:
		return
	if character_job!=4 or player_dead or not active or bag.visible or hud_menu_open() or not support_queue.is_empty() or revive_remaining>0.0:
		return
	for i in range(SUPPORT_COUNT):
		support_queue.append(SUPPORT_FIRST+i)
	support_cast_timer = 0.0

func nearby_support_allies(reach: float, fallen: bool = false) -> Array[Node3D]:
	var units: Array[Node3D] = []
	for ally in support_allies:
		if is_instance_valid(ally) and player.position.distance_to(ally.position)<=reach:
			if (float(ally.get_meta("hp",0.0))<=0.0)==fallen:
				units.append(ally)
	units.sort_custom(func(a: Node3D,b: Node3D): return player.position.distance_squared_to(a.position)<player.position.distance_squared_to(b.position))
	return units

func apply_support_buff(unit: Node3D, item: Dictionary):
	var key := str(item["support_key"])
	var buffs := support_buffs(unit)
	var old_hp := max_health(unit)
	var old_mp := max_mana(unit)
	var amount := float(item["amount"])
	if key=="POWER SURGE":
		amount=surge_bonus_percent(float(item["amount"]),unit==null or unit==player,false)
	if support_value(key,unit)>amount:
		return
	buffs[key] = {"amount":amount,"remaining":float(item["duration"]),"mp_regen":float(item.get("mp_regen",0.0)),"level":int(item.get("skill_level",1))}
	if key=="POWER SURGE":
		buffs[key]["pvp_amount"] = surge_bonus_percent(float(item["amount"]),unit==null or unit==player,true)
	if unit==player:
		combat_health = minf(max_health(),combat_health+maxf(0.0,max_health()-old_hp))
		combat_energy = minf(max_mana(),combat_energy+maxf(0.0,max_mana()-old_mp))
	else:
		unit.set_meta("buffs",buffs)
		unit.set_meta("hp",minf(max_health(unit),float(unit.get_meta("hp"))+maxf(0.0,max_health(unit)-old_hp)))
		unit.set_meta("mp",minf(max_mana(unit),float(unit.get_meta("mp"))+maxf(0.0,max_mana(unit)-old_mp)))
		update_support_ally(unit)

func cast_special_support() -> bool:
	return cast_support_skill(SUPPORT_SPECIAL_FIRST+support_weapon_path)

func apply_boss_break(mob: Node3D, item: Dictionary) -> bool:
	if not is_live_mob(mob) or not bool(mob.get_meta("is_boss",false)):
		return false
	if boss_armor_break(mob)<=float(item["amount"]):
		mob.set_meta("armor_break",{"amount":float(item["amount"]),"remaining":20.0,"level":int(item["skill_level"])})
	return true

func cast_support_skill(id: int) -> bool:
	if riding or has_control("stun"):
		return false
	if not skill_matches_class(id) or player_dead or not active or bag.visible or hud_menu_open() or revive_remaining>0.0 or id<SUPPORT_FIRST or id>=SUPPORT_FIRST+SUPPORT_TOTAL or motion_duration>0.0:
		return false
	var item := support_scaled_item(id)
	if item.get("special",false) and (not special_level_available(id) or int(item["branch"])!=support_weapon_path):
		return false
	if float(support_cooldowns.get(id,0.0))>0.0:
		return false
	if combat_energy<float(item["cost"]):
		combat_message(tr3("MP ไม่พอ","Not enough MP","法力不足"))
		return false
	var key := str(item["support_key"])
	var affected := 0
	if key=="BOSS BREAK":
		if not is_live_mob(combat_target) or not bool(combat_target.get_meta("is_boss",false)) or player.position.distance_to(combat_target.position)>float(item["range"]):
			combat_message(tr3("เลือกบอสในระยะก่อน","Select a boss in range","请选择范围内首领"))
			return false
		if not apply_boss_break(combat_target,item):
			return false
		affected = 1
	elif key=="POWER SURGE":
		# Same recipient-specific multiplier for self and other Specialists.
		# In the local prototype nearby live allies stand in for party actors.
		apply_support_buff(player,item)
		affected=1
		for ally in nearby_support_allies(float(item["range"])):
			apply_support_buff(ally,item)
			affected+=1
	elif key=="REVIVE":
		var fallen := nearby_support_allies(float(item["range"]),true)
		if fallen.is_empty():
			combat_message(tr3("ไม่มีเพื่อนที่ล้มในระยะ","No fallen ally in range","范围内无倒地队友"))
			return false
		var ally := locked_player if fallen.has(locked_player) else fallen[0]
		revive_target = ally
		revive_item = item.duplicate(true)
		revive_remaining = REVIVE_CAST_SECONDS
		var direction := ally.position-player.position
		player.rotation.y = atan2(direction.x,direction.z)
		update_revive_bar()
		return true
	else:
		apply_support_buff(player,item)
		affected = 1
		for ally in nearby_support_allies(float(item["range"])):
			apply_support_buff(ally,item)
			affected += 1
	combat_energy -= float(item["cost"])
	support_cooldowns[id] = effective_skill_cooldown(item)
	award_skill_exp(id)
	attack_pose = 0.30
	avatar_action_job=4
	start_combat_performance(id,4,.48)
	support_effect(player.position)
	combat_message(skill_name(id)+"  •  "+str(affected)+tr3(" คน"," allies"," 人"))
	return true

func update_revive_bar():
	if not is_instance_valid(revive_bar) or not is_instance_valid(revive_label):
		return
	revive_bar.visible = revive_remaining>0.0
	revive_label.visible = revive_remaining>0.0
	revive_bar.value = REVIVE_CAST_SECONDS-revive_remaining
	if revive_remaining>0.0:
		revive_label.text = tr3("กำลังร่ายชุบชีวิต","Casting revive","正在施放复活")+"  "+str(snappedf(revive_remaining,0.1))+"s"

func cancel_revive():
	if revive_remaining<=0.0:
		return
	revive_remaining = 0.0
	revive_target = null
	revive_item.clear()
	support_queue.clear()
	update_revive_bar()
	combat_message(tr3("ยกเลิกการร่ายชุบ","Revive cast interrupted","复活施法中断"))

func advance_revive(delta: float):
	if revive_remaining<=0.0:
		return
	if not active or bag.visible or hud_menu_open() or motion_duration>0.0 or not is_instance_valid(revive_target) or float(revive_target.get_meta("hp",0.0))>0.0 or player.position.distance_to(revive_target.position)>float(revive_item["range"]) or combat_health<=0.0:
		cancel_revive()
		return
	revive_remaining = maxf(0.0,revive_remaining-delta)
	if revive_remaining>0.0:
		update_revive_bar()
		return
	var ally := revive_target
	var item := revive_item.duplicate(true)
	revive_target = null
	revive_item.clear()
	update_revive_bar()
	if combat_energy<float(item["cost"]):
		combat_message(tr3("MP ไม่พอ","Not enough MP","法力不足"))
		return
	combat_energy -= float(item["cost"])
	support_cooldowns[int(item["id"])] = float(item["cooldown"])
	award_skill_exp(int(item["id"]))
	ally.set_meta("hp",max_health(ally)*float(item["amount"])/100.0)
	ally.set_meta("mp",max_mana(ally)*float(item["amount"])/100.0)
	show_floating_number(ally,"+"+str(roundi(float(ally.get_meta("hp")))),Color("#9af2a8"))
	update_support_ally(ally)
	support_effect(ally.position)
	combat_message(tr3("ชุบชีวิตสำเร็จ","Revive successful","复活成功"))

func support_effect(pos: Vector3):
	play_game_effect()
	if not bool(device_settings["visual_fx"]):
		return
	var fx := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.90
	ring.outer_radius = 1.0
	fx.mesh = ring
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#8cf4b0")
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fx.material_override = mat
	world.add_child(fx)
	fx.position = pos+Vector3(0,0.12,0)
	fx.scale = Vector3(0.4,0.1,0.4)
	var tween := fx.create_tween()
	tween.tween_property(fx,"scale",Vector3(3,0.1,3),0.38)
	tween.tween_callback(fx.queue_free)

func update_support_ally(ally: Node3D):
	var hp := float(ally.get_meta("hp",0.0))
	var label := ally.get_node("SupportHP") as Label3D
	label.text = str(ally.get_meta("title"))+"  HP "+str(roundi(hp))+"/"+str(roundi(max_health(ally)))+"  B:"+str(support_buffs(ally).size())
	var model := ally.get_node("Model") as Node3D
	model.rotation.z = PI/2.0 if hp<=0.0 else 0.0
	label.modulate = Color("#f3aa95") if hp<=0.0 else Color("#b2ffcc")

func age_support_buffs(buffs: Dictionary, delta: float):
	for key in buffs.keys():
		var record: Dictionary = buffs[key]
		record["remaining"] = maxf(0.0,float(record["remaining"])-delta)
		if float(record["remaining"])<=0.0:
			buffs.erase(key)

func support_tick(delta: float):
	advance_revive(delta)
	for mob in combat_mobs:
		if is_instance_valid(mob):
			if bool(mob.get_meta("practice",false)):
				var reset := float(mob.get_meta("practice_reset",0.0))
				if reset>0.0:
					reset = maxf(0.0,reset-delta)
					mob.set_meta("practice_reset",reset)
					if reset<=0.0:
						mob.set_meta("hp",mob.get_meta("max_hp"))
						var dummy_label := mob.get_node_or_null("CombatHP") as Label3D
						if dummy_label!=null:
							dummy_label.text = str(mob.get_meta("title"))+"  "+str(mob.get_meta("hp"))+"/"+str(mob.get_meta("max_hp"))
			var effect: Dictionary = mob.get_meta("armor_break",{})
			if not effect.is_empty():
				effect["remaining"] = maxf(0.0,float(effect["remaining"])-delta)
				if float(effect["remaining"])<=0.0:
					mob.set_meta("armor_break",{})
				for key in ["root","stun"]:
					mob.set_meta("cc_"+str(key),0.0)
					mob.set_meta("immune_"+str(key),0.0)
	for id in support_cooldowns:
		support_cooldowns[id] = maxf(0.0,float(support_cooldowns[id])-delta)
	combat_health = minf(max_health(),combat_health+support_value("REGEN")*delta)
	combat_energy = minf(max_mana(),combat_energy+support_mana_regen()*delta)
	age_support_buffs(player_buffs,delta)
	combat_health = minf(combat_health,max_health())
	combat_energy = minf(combat_energy,max_mana())
	for ally in support_allies:
		if not is_instance_valid(ally):
			continue
		var hp := float(ally.get_meta("hp",0.0))
		if hp>0.0:
			hp += support_value("REGEN",ally)*delta
			ally.set_meta("mp",minf(max_mana(ally),float(ally.get_meta("mp"))+support_mana_regen(ally)*delta))
		age_support_buffs(support_buffs(ally),delta)
		ally.set_meta("hp",minf(max_health(ally),hp))
		ally.set_meta("mp",minf(max_mana(ally),float(ally.get_meta("mp"))))
		update_support_ally(ally)
	if not support_queue.is_empty() and is_instance_valid(bag) and not bag.visible and not hud_menu_open() and motion_duration<=0.0 and revive_remaining<=0.0:
		support_cast_timer -= delta
		if support_cast_timer<=0.0:
			var id: int = support_queue.pop_front()
			cast_support_skill(id)
			support_cast_timer = 0.45
	if is_instance_valid(combat_health_label):
		refresh_hud_profile()
	if is_instance_valid(support_level_button):
		support_level_button.text = "Lv."+str(character_level)
	if is_instance_valid(support_status):
		support_status.text = tr3("บัฟที่ทำงาน: ","Active buffs: ","生效增益：")+str(player_buffs.size())
	if is_instance_valid(support_all):
		support_all.disabled = not support_queue.is_empty() or revive_remaining>0.0
		if is_instance_valid(support_special_button):
			var special_id := SUPPORT_SPECIAL_FIRST+support_weapon_path
			support_special_button.disabled = not special_level_available(special_id) or float(support_cooldowns.get(special_id,0.0))>0.0 or motion_duration>0.0 or not support_queue.is_empty() or revive_remaining>0.0
		for i in range(support_buttons.size()):
			var id := SUPPORT_FIRST+i
			var cd := float(support_cooldowns.get(id,0.0))
			var key := str(SKILLS[id]["support_key"])
			support_buttons[i].disabled = cd>0.0 or motion_duration>0.0 or not support_queue.is_empty() or revive_remaining>0.0
			var remaining := float(player_buffs.get(key,{}).get("remaining",0.0))
			support_labels[i].text = ("%02d:%02d" % [ceili(remaining)/60,ceili(remaining)%60]) if remaining>0.0 else (str(ceili(cd))+"s" if cd>0.0 else key)

func combat_message(message: String):
	if is_instance_valid(combat_status):
		combat_status.text = message
		status_time = 2.2

func is_live_mob(mob: Node3D) -> bool:
	return is_instance_valid(mob) and int(mob.get_meta("hp",0))>0

func nearest_combat_target(max_range: float) -> Node3D:
	var best: Node3D = null
	var best_distance := max_range
	for mob in combat_mobs:
		if not is_live_mob(mob):
			continue
		var d := player.position.distance_to(mob.position)
		if d<=best_distance:
			best_distance = d
			best = mob
	return best

func target_is_player(unit: Node3D) -> bool:
	return is_instance_valid(unit) and support_allies.has(unit)

func target_is_valid(unit: Node3D) -> bool:
	return is_instance_valid(unit) and (target_is_player(unit) or (combat_mobs.has(unit) and is_live_mob(unit)))

func current_target() -> Node3D:
	if target_is_player(locked_player):
		return locked_player
	return combat_target if is_live_mob(combat_target) else null

func select_world_target(unit: Node3D):
	if not target_is_valid(unit):
		return
	cancel_pointer_move()
	follow_player = null
	if target_is_player(unit):
		locked_player = unit
		combat_target = null
		support_recipient = unit
	else:
		locked_player = null
		combat_target = unit
	refresh_target_panel()

func cycle_target_kind(players: bool):
	if not active or player_dead or bag.visible or hud_menu_open():
		return
	var candidates: Array[Node3D] = []
	var units := support_allies if players else combat_mobs
	for unit in units:
		if target_is_valid(unit) and player.position.distance_to(unit.position)<=TARGET_RANGE:
			candidates.append(unit)
	candidates.sort_custom(func(a: Node3D,b: Node3D): return player.position.distance_squared_to(a.position)<player.position.distance_squared_to(b.position))
	if candidates.is_empty():
		combat_message(tr3("ไม่มีเป้าหมายใกล้เคียง","No nearby target","附近没有目标"))
		return
	var previous := current_target()
	if not candidates.has(previous):
		select_world_target(candidates[0])
	elif candidates.size()>1:
		candidates.erase(previous)
		select_world_target(candidates[target_rng.randi_range(0,candidates.size()-1)])

func cycle_combat_target():
	cycle_target_kind(false)

func cycle_player_target():
	cycle_target_kind(true)

# Screen-space hit testing works with placeholder models (no physics bodies).
func pick_world_target(pos: Vector2) -> Node3D:
	if not is_instance_valid(camera):
		return null
	var result: Node3D = null
	var best := INF
	var units: Array[Node3D] = []
	units.append_array(combat_mobs)
	units.append_array(support_allies)
	for unit in units:
		if not target_is_valid(unit) or not unit.is_visible_in_tree() or camera.is_position_behind(unit.global_position):
			continue
		var fallen := target_is_player(unit) and float(unit.get_meta("hp",0.0))<=0.0
		var scale_factor := unit.global_transform.basis.get_scale().y
		var height := 0.65 if fallen else float(unit.get_meta("test_boss_height",2.15*scale_factor))
		var width := 1.6 if fallen else float(unit.get_meta("test_boss_height",2.15*scale_factor))*0.34
		var depth_extent := float(unit.get_meta("test_boss_height",2.15*scale_factor))*0.23
		var minimum := Vector2(INF,INF)
		var maximum := Vector2(-INF,-INF)
		for x in [-width,width]:
			for y in [0.0,height]:
				for z in [-depth_extent,depth_extent]:
					var point := unit.global_position+Vector3(x,y,z)
					if camera.is_position_behind(point):
						continue
					var projected := camera.unproject_position(point)
					minimum = minimum.min(projected)
					maximum = maximum.max(projected)
		if minimum.x==INF:
			continue
		var bounds := Rect2(minimum,maximum-minimum).grow(12.0)
		var center := camera.unproject_position(unit.global_position+Vector3(0,height*0.5,0))
		if bounds.has_point(pos):
			var score := camera.global_position.distance_squared_to(unit.global_position)
			# Prefer the visible foreground when models overlap; a small center bias helps nearby taps.
			score += center.distance_squared_to(pos)*0.002
			if score<best:
				best = score
				result = unit
	return result

func target_ui_at(pos: Vector2) -> bool:
	var controls: Array = [target_panel,target_minimap,support_panel,gm_panel,gm_button,hud_bag_button,hud_menu_toggle,trade_request_panel,basic_button,support_toggle,hud_profile_panel,hud_tracker,hud_menu_panel]
	controls.append_array(hud_menu_buttons)
	controls.append_array(target_lock_buttons)
	controls.append_array(combat_buttons)
	controls.append_array(dash_buttons)
	for item in hud_edit_controls.values():
		if int(item["group"])!=0 or item["key"]!="joystick":
			controls.append(item["control"])
	for control in controls:
		if is_instance_valid(control) and control.is_visible_in_tree() and control.get_global_rect().has_point(pos):
			return true
	return false

func joystick_at(pos: Vector2) -> bool:
	return is_instance_valid(stick) and stick.get_global_rect().grow(20.0*stick.scale.x).has_point(pos)

func cancel_pointer_move():
	city_route_portal=false
	city_destination=-1
	pointer_move_active = false
	pointer_attack_target = null

func ground_point_at(pos: Vector2) -> Variant:
	if not is_instance_valid(camera):
		return null
	if not in_training_map and is_instance_valid(main_city_ground):
		return main_city_ground.call("ground_ray",camera.project_ray_origin(pos),camera.project_ray_normal(pos))
	if in_leveling_preview and is_instance_valid(leveling_preview):
		return leveling_preview.call("ground_ray",camera.project_ray_origin(pos),camera.project_ray_normal(pos))
	var point: Variant = Plane(Vector3.UP,0.0).intersects_ray(camera.project_ray_origin(pos),camera.project_ray_normal(pos))
	if point==null:
		return null
	var ground: Vector3 = point
	if absf(ground.x)>map_walk_limit()+1.0 or absf(ground.z)>map_walk_limit()+1.0:
		return null
	return Vector3(clampf(ground.x,-map_walk_limit(),map_walk_limit()),0,clampf(ground.z,-map_walk_limit(),map_walk_limit()))

func click_world(pos: Vector2, mouse: bool):
	if target_ui_at(pos):
		return
	var merchant := pick_city_shop(pos)
	if merchant>=0:
		city_travel(merchant,false)
		return
	var unit := pick_world_target(pos)
	if unit!=null:
		var already_selected := current_target()==unit
		select_world_target(unit)
		if mouse and already_selected and is_live_mob(unit):
			pointer_attack_target = unit
		return
	if not mouse:
		return
	cancel_pointer_move()
	follow_player = null
	var point: Variant = ground_point_at(pos)
	if point!=null:
		pointer_destination = point
		pointer_move_active = true

func pointer_axis(delta: float) -> Vector2:
	if not pointer_move_active and not is_instance_valid(pointer_attack_target):
		return Vector2.ZERO
	if is_instance_valid(pointer_attack_target):
		if not is_live_mob(pointer_attack_target) or current_target()!=pointer_attack_target or in_safe_zone(pointer_attack_target.position):
			cancel_pointer_move()
			return Vector2.ZERO
		pointer_destination = pointer_attack_target.position
		var reach := normal_attack_range()
		if player.position.distance_to(pointer_destination)<=reach:
			if not in_safe_zone(player.position) and basic_cooldown<=0.0 and motion_duration<=0.0:
				basic_attack()
				cancel_pointer_move()
			elif in_safe_zone(player.position):
				cancel_pointer_move()
			return Vector2.ZERO
	var offset := pointer_destination-player.position
	offset.y = 0.0
	if offset.length()<0.18:
		if city_destination<0:
			cancel_pointer_move()
		return Vector2.ZERO
	var local := offset.normalized().rotated(Vector3.UP,-yaw)
	return Vector2(local.x,local.z)*minf(1.0,offset.length()/maxf(delta*7.0,0.01))

func refresh_target_marker():
	if not is_instance_valid(world):
		return
	var unit := current_target()
	if not target_is_valid(unit) or player_dead:
		if is_instance_valid(target_marker):
			target_marker.hide()
		return
	if not is_instance_valid(target_marker):
		target_marker = MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 0.78
		ring.outer_radius = 1.0
		target_marker.mesh = ring
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color("#ffda60")
		target_marker.material_override = mat
		target_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(target_marker)
	target_marker.global_position = unit.global_position+Vector3(0,0.075,0)
	var extent := maxf(0.65,unit.scale.x*0.75)
	target_marker.scale = Vector3(extent,0.07,extent)
	target_marker.show()

func create_target_controls():
	target_map_dots.clear()
	target_lock_buttons.clear()
	target_minimap = Panel.new()
	target_minimap.add_theme_stylebox_override("panel",flat(Color("#263b36")))
	at(combat_hud,target_minimap,Vector2(1122,8),Vector2(150,142))
	target_minimap.clip_contents = true
	var field := Control.new()
	field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field.clip_contents = true
	at(target_minimap,field,Vector2(0,0),Vector2(150,108))
	var north := label_at(field,"N",Vector2(65,0),Vector2(24,22))
	north.mouse_filter = Control.MOUSE_FILTER_IGNORE
	north.add_theme_font_size_override("font_size",13)
	var center := ColorRect.new()
	center.color = Color("#ffffff")
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(field,center,Vector2(72,51),Vector2(6,6))
	for i in range(32):
		var dot := ColorRect.new()
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		at(field,dot,Vector2.ZERO,Vector2(5,5))
		dot.hide()
		target_map_dots.append(dot)
	map_zoom_in = fixed_button(target_minimap,"+",Vector2(5,110),Vector2(30,27),func(): change_map_zoom(-1))
	map_zoom_out = fixed_button(target_minimap,"−",Vector2(115,110),Vector2(30,27),func(): change_map_zoom(1))
	for b in [map_zoom_in,map_zoom_out]:
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size",16)
	map_zoom_label = label_at(target_minimap,"",Vector2(36,110),Vector2(78,27))
	map_zoom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_zoom_label.add_theme_font_size_override("font_size",12)
	map_zoom_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in range(2):
		var b := fixed_button(combat_hud,tr3("ล็อกมอน","Mob","锁怪") if side==0 else tr3("ล็อกคน","Player","锁人"),Vector2(1122+side*77,158),Vector2(73,64),cycle_combat_target if side==0 else cycle_player_target)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size",14)
		b.add_theme_stylebox_override("normal",flat(Color("#42636d")))
		target_lock_buttons.append(b)
	update_map_zoom_controls()

func change_map_zoom(step: int):
	map_zoom_index = clampi(map_zoom_index+step,0,MAP_ZOOM_RANGES.size()-1)
	update_map_zoom_controls()
	refresh_target_map()

func update_map_zoom_controls():
	if not is_instance_valid(map_zoom_label):
		return
	map_zoom_label.text = str(roundi(float(MAP_ZOOM_RANGES[map_zoom_index])))+" m"
	map_zoom_in.disabled = map_zoom_index==0
	map_zoom_out.disabled = map_zoom_index==MAP_ZOOM_RANGES.size()-1

func refresh_target_map():
	if not is_instance_valid(target_minimap) or not is_instance_valid(player):
		return
	var i := 0
	var reach := float(MAP_ZOOM_RANGES[map_zoom_index])
	var scale_factor := 48.0/reach
	var units: Array[Node3D] = []
	units.append_array(support_allies)
	units.append_array(combat_mobs)
	for unit in units:
		if i>=target_map_dots.size():
			break
		if not target_is_valid(unit) or (target_is_player(unit) and not bool(device_settings["players"])):
			continue
		var offset := unit.position-player.position
		if absf(offset.x)>reach or absf(offset.z)>reach:
			continue
		var dot := target_map_dots[i]
		dot.position = Vector2(72.5,51.5)+Vector2(offset.x,offset.z)*scale_factor
		dot.color = Color("#75df9b") if target_is_player(unit) else Color("#e56a59")
		if unit==current_target():
			dot.color = Color("#ffda65")
		dot.show()
		i += 1
	for j in range(i,target_map_dots.size()):
		target_map_dots[j].hide()

func create_target_panel():
	target_actions.clear()
	target_panel = Panel.new()
	target_panel.add_theme_stylebox_override("panel",flat(Color(0.08,0.12,0.14,0.87)))
	at(combat_hud,target_panel,Vector2(520,8),Vector2(240,168))
	combat_target_label = label_at(target_panel,"",Vector2(8,2),Vector2(224,23))
	combat_target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combat_target_label.add_theme_font_size_override("font_size",16)
	combat_target_label.clip_text = true
	target_info = label_at(target_panel,"",Vector2(8,25),Vector2(224,20))
	target_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	target_info.add_theme_font_size_override("font_size",12)
	target_info.clip_text = true
	target_hp_bar = ProgressBar.new()
	target_hp_bar.show_percentage = false
	target_hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	target_hp_bar.add_theme_stylebox_override("background",flat(Color("#492d2c")))
	target_hp_bar.add_theme_stylebox_override("fill",flat(Color("#cf5149")))
	at(target_panel,target_hp_bar,Vector2(8,47),Vector2(224,20))
	target_hp_text = hud_overlay_text(target_panel,Vector2(8,48))
	var names := [tr3("เพิ่มเพื่อน","Friend","好友"),tr3("ชวนตี้","Party","组队"),tr3("กระซิบ","Whisper","私聊"),tr3("ขอแลกเปลี่ยน","Trade request","请求交易"),tr3("วิ่งตาม","Follow","跟随")]
	for i in range(5):
		var b := fixed_button(target_panel,names[i],Vector2(6+(i%3)*77,71+floori(float(i)/3.0)*31),Vector2(75,29),func(): target_social_action(i))
		b.add_theme_font_size_override("font_size",13)
		b.focus_mode = Control.FOCUS_NONE
		target_actions.append(b)
	target_revive_button = fixed_button(target_panel,"",Vector2(6,135),Vector2(112,29),revive_locked_player)
	target_revive_button.add_theme_font_size_override("font_size",14)
	target_revive_button.focus_mode = Control.FOCUS_NONE
	target_scroll_label = label_at(target_panel,"",Vector2(122,135),Vector2(112,29))
	target_scroll_label.add_theme_font_size_override("font_size",11)
	target_scroll_label.clip_text = true
	target_panel.hide()

func refresh_target_panel():
	refresh_target_marker()
	if not is_instance_valid(target_panel):
		return
	var unit := current_target()
	if player_dead or not target_is_valid(unit):
		target_panel.hide()
		return
	var is_player := target_is_player(unit)
	var hp := float(unit.get_meta("hp",0.0))
	var maximum := max_health(unit) if is_player else float(unit.get_meta("max_hp",100))
	var fallen := is_player and hp<=0.0
	target_panel.show()
	combat_target_label.text = str(unit.get_meta("title",""))
	target_info.text = (tr3("ผู้เล่น","Player","玩家") if is_player else tr3("มอนสเตอร์","Monster","怪物"))+" · Lv."+str(unit.get_meta("level",1))
	if not is_player and boss_armor_break(unit)>0.0:
		target_info.text += " · DEF -"+str(roundi(boss_armor_break(unit)))+"%"
	target_hp_bar.max_value = maximum
	target_hp_bar.value = hp
	target_hp_text.text = "HP "+str(roundi(hp))+"/"+str(roundi(maximum))
	for b in target_actions:
		b.visible = is_player
	target_actions[3].disabled = fallen or trade_request_seconds>0.0 or trade_active
	target_actions[4].disabled = fallen
	target_actions[4].text = tr3("หยุดตาม","Stop","停止") if follow_player==unit else tr3("วิ่งตาม","Follow","跟随")
	target_revive_button.visible = fallen
	target_scroll_label.visible = fallen
	target_scroll_label.text = tr3("ใบชุบในกระเป๋า: ","Scrolls in bag: ","背包复活券：")+str(revive_scroll_count())
	target_revive_button.text = tr3("ชุบชีวิต","Revive","复活") if revive_scroll_count()>0 else tr3("ซื้อใบชุบ · Cash","Buy scroll · Cash","购买复活券")
	target_panel.size.y = 168.0 if fallen else (135.0 if is_player else 71.0)

func target_social_action(action: int):
	if in_training_map or player_dead or not target_is_player(locked_player) or bag.visible or hud_menu_open():
		return
	var name := str(locked_player.get_meta("title"))
	if blocked_names.has(name):
		return
	match action:
		0:
			social_friend_request(name)
		1:
			social_party_request(name)
		2:
			open_target_whisper(name)
		3:
			if float(locked_player.get_meta("hp",0))>0.0:
				request_trade(locked_player)
		4:
			if float(locked_player.get_meta("hp",0))>0.0:
				follow_player = null if follow_player==locked_player else locked_player
	refresh_target_panel()

func open_target_whisper(name: String):
	if is_instance_valid(target_whisper):
		return
	target_whisper = ConfirmationDialog.new()
	target_whisper.title = tr3("กระซิบ (ทดสอบ): ","Whisper (test): ","私聊（测试）：")+name
	var field := LineEdit.new()
	field.placeholder_text = tr3("พิมพ์ข้อความ","Type message","输入消息")
	field.custom_minimum_size = Vector2(360,42)
	target_whisper.add_child(field)
	target_whisper.confirmed.connect(func():
		var message := field.text.strip_edges()
		if not message.is_empty():
			target_whispers.append(name+": "+message)
			combat_message(tr3("ข้อความทดสอบถึง ","Test message to ","测试消息发送至 ")+name)
		target_whisper.queue_free()
	)
	target_whisper.canceled.connect(target_whisper.queue_free)
	ui.add_child(target_whisper)
	target_whisper.popup_centered(Vector2i(420,150))

func revive_locked_player():
	if player_dead or bag.visible or hud_menu_open() or not target_is_player(locked_player) or float(locked_player.get_meta("hp",0.0))>0.0:
		return
	if revive_scroll_count()==0:
		open_target_scroll_shop()
		return
	if player.position.distance_to(locked_player.position)>SCROLL_REVIVE_RANGE:
		combat_message(tr3("เข้าใกล้เป้าหมายก่อน (15 ม.)","Move within 15 m","请靠近15米以内"))
		return
	for index in bag_items.keys():
		if item_name(bag_items[index])==REVIVE_SCROLL:
			if not take_item_count(bag_items,int(index),1):
				return
			locked_player.set_meta("hp",max_health(locked_player))
			locked_player.set_meta("mp",max_mana(locked_player))
			show_floating_number(locked_player,"+"+str(roundi(max_health(locked_player))),Color("#9af2a8"))
			update_support_ally(locked_player)
			support_effect(locked_player.position)
			combat_message(tr3("ชุบชีวิตสำเร็จ","Revive successful","复活成功"))
			refresh_target_panel()
			return

func open_target_scroll_shop():
	if player_dead or is_instance_valid(target_shop):
		return
	target_shop = ConfirmationDialog.new()
	target_shop.title = tr3("ร้าน Cash · ใบชุบ (ทดสอบ)","Cash shop · Revive scroll (test)","商城 · 复活券（测试）")
	target_shop.ok_button_text = tr3("ซื้อเข้ากระเป๋า","Buy into bag","购买到背包")
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(360,110)
	target_shop.add_child(box)
	var balance := Label.new()
	balance.text = "10 Test Cash / 1  ·  Cash: "+str(test_cash)
	box.add_child(balance)
	var qty := SpinBox.new()
	qty.min_value = 1
	qty.max_value = 10
	qty.value = 1
	box.add_child(qty)
	target_shop.confirmed.connect(func():
		buy_target_scrolls(int(qty.value))
		target_shop.queue_free()
	)
	target_shop.canceled.connect(target_shop.queue_free)
	ui.add_child(target_shop)
	target_shop.popup_centered(Vector2i(460,190))

func buy_target_scrolls(amount: int) -> bool:
	if player_dead or amount<1 or amount>10 or test_cash<amount*TEST_SCROLL_PRICE or not add_item_count(bag_items,REVIVE_SCROLL,amount):
		combat_message(tr3("เงินไม่พอหรือกระเป๋าเต็ม","Not enough cash or bag full","余额不足或背包已满"))
		return false
	test_cash -= amount*TEST_SCROLL_PRICE
	save_character_progress()
	combat_message(tr3("ซื้อใบชุบเข้ากระเป๋าแล้ว","Scrolls added to bag","复活券已放入背包"))
	refresh_target_panel()
	return true

func begin_combat_motion(destination: Vector3, duration: float, height: float, pending: Dictionary = {}):
	motion_start = player.position
	motion_start.y = 0.0
	motion_end = Vector3(clampf(destination.x,-map_walk_limit(),map_walk_limit()),0.0,clampf(destination.z,-map_walk_limit(),map_walk_limit()))
	motion_elapsed = 0.0
	motion_duration = duration
	motion_height = height
	motion_attack = pending
	if pending.has("id"):
		var id:=int(pending["id"])
		start_combat_performance(id,int(SKILLS[id]["job"]),duration)

func advance_combat_motion(delta: float):
	if motion_duration<=0.0:
		return
	motion_elapsed = minf(motion_duration,motion_elapsed+delta)
	var t := motion_elapsed/motion_duration
	player.position = motion_start.lerp(motion_end,t)
	player.position.y = sin(t*PI)*motion_height
	if t>=1.0:
		# Commit destination to gameplay position; never restore the origin.
		player.position = motion_end
		motion_duration = 0.0
		var pending := motion_attack
		motion_attack = {}
		if not pending.is_empty():
			var center: Vector3 = pending["center"]
			resolve_area_hit(center,float(pending["radius"]),float(pending["power"]),int(pending["id"]),bool(pending["single"]))

func dash_rank() -> int:
	var rank := 1
	for i in range(DASH_LEVELS.size()):
		if character_level>=int(DASH_LEVELS[i]):
			rank = i+1
	return rank

func dash_distance() -> float:
	return float(DASH_DISTANCES[dash_rank()-1])

func dash_speed_duration() -> float:
	return float(DASH_SPEED_TIMES[dash_rank()-1])

func run_speed_bonus() -> float:
	return capped_stat("SPEED",maxf(support_value("SPEED")+equipment_stat("SPEED"),DASH_SPEED_PERCENT if dash_speed_remaining>0.0 else 0.0))

func movement_input(smoothed: bool = false) -> Vector2:
	var axis := filtered_move_axis if smoothed else move_axis
	axis += Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	if axis.length()>0.05 and tracker_focus:
		set_tracker_focus(false)
	return axis.limit_length()

func has_control(key: String) -> bool:
	return float(player_statuses.get(key,0.0))>0.0

func start_dash(direction: Vector2):
	if riding or has_control("root"):
		return
	cancel_pointer_move()
	if player_dead or not active or bag.visible or hud_menu_open() or dash_cooldown>0.0 or motion_duration>0.0:
		return
	if has_control("stun"):
		player_statuses.erase("stun")
		control_immunity["stun"]=3.0
	follow_player = null
	cancel_revive()
	# Follow the same camera-relative movement direction as the joystick.
	# Neutral input uses character facing, not the selected enemy.
	if direction.length()>0.05:
		dash_direction = Vector3(direction.x,0.0,direction.y).rotated(Vector3.UP,yaw).normalized()
	else:
		dash_direction = Vector3(sin(player.rotation.y),0.0,cos(player.rotation.y))
	player.rotation.y = atan2(dash_direction.x,dash_direction.z)
	begin_combat_motion(player.position+dash_direction*dash_distance(),PERFECT_DODGE_SECONDS,0.65)
	dash_left = PERFECT_DODGE_SECONDS
	dash_speed_remaining = dash_speed_duration()
	dash_cooldown = DASH_COOLDOWN_SECONDS
	combat_tick(0.0)
	combat_message(tr3("หลบหลีก","Dodge","闪避"))

func basic_attack():
	if riding or has_control("stun"):
		return
	if active and not player_dead and not in_safe_zone(player.position):
		recent_combat=10.0
	if player_dead or not active or bag.visible or hud_menu_open() or basic_cooldown>0.0 or motion_duration>0.0 or revive_remaining>0.0:
		return
	var attack_range := normal_attack_range()
	if perform_combat_attack(attack_range,float(active_weapon().get("radius",0.0)),float(SOURCE_BASIC_ATTACK["power"]),-1):
		basic_cooldown = normal_attack_cooldown()

func cast_skill_slot(index: int):
	if riding:
		return
	if active and not player_dead and not in_safe_zone(player.position):
		recent_combat=10.0
	if player_dead or not active or bag.visible or hud_menu_open() or revive_remaining>0.0 or motion_duration>0.0 or index<0 or index>=available_skill_slots() or has_control("stun"):
		return
	var id: int = skill_slots[index]
	if not skill_matches_class(id) or float(combat_cooldowns.get(id,0.0))>0.0:
		return
	if not can_use_weapon_branch(id):
		combat_message(tr3("ต้องสวมอาวุธให้ตรงสายสกิล","Equip the matching skill weapon","请装备对应分支武器"))
		return
	var item: Dictionary = SKILLS[id]
	if has_control("root") and item.has("mobility"):
		return
	if combat_energy<float(item["cost"]):
		combat_message(tr3("พลังงานไม่พอ","Not enough energy","能量不足"))
		return
	if perform_combat_attack(float(item["range"]),float(item["radius"]),attack_skill_power(id),id):
		combat_energy -= float(item["cost"])
		combat_cooldowns[id] = effective_skill_cooldown(item)
		award_skill_exp(id)

func perform_combat_attack(reach: float, radius: float, power: float, id: int) -> bool:
	if riding:
		return false
	if id>=0 and (not skill_matches_class(id) or not can_use_weapon_branch(id)):
		return false
	if target_is_player(locked_player):
		combat_message(tr3("PvP ยังไม่เปิดในโหมดทดสอบ","PvP unavailable in test mode","测试模式未开放PvP"))
		return false
	if player_dead or motion_duration>0.0:
		return false
	if in_safe_zone(player.position):
		combat_message(tr3("ออกจาก Safe Zone ก่อนโจมตี","Leave safe zone to attack","离开安全区后攻击"))
		return false
	var record: Dictionary = SKILLS[id] if id>=0 else {}
	var movement := str(record.get("mobility",""))
	if not movement.is_empty():
		# Aim at a fixed point rather than retaining a target reference.
		var forward := Vector3(sin(player.rotation.y),0,cos(player.rotation.y))
		var aim := player.position+forward*reach
		if is_live_mob(combat_target) and horizontal_distance(player.position,combat_target.position)<=reach:
			aim = combat_target.position
		aim.y = 0.0
		var direction := aim-player.position
		direction.y = 0.0
		if direction.length_squared()>0.01:
			forward = direction.normalized()
		player.rotation.y = atan2(forward.x,forward.z)
		var destination := player.position
		var center := aim
		var hit_radius := radius if radius>0.0 else 1.0
		if movement=="charge":
			var travel := maxf(0.0,direction.length()-float(record.get("landing",1.6)))
			destination = player.position+forward*travel
			if in_safe_zone(destination):
				return false
			if radius>0.0 and record.get("center","target")=="self":
				center = destination
			begin_combat_motion(destination,0.25,0.35,{"center":center,"radius":hit_radius,"power":power,"id":id,"single":radius<=0.0})
			return true
		elif movement=="retreat":
			destination = player.position-forward*float(record.get("retreat_distance",4.0))
			begin_combat_motion(destination,0.32,0.95,{"center":center,"radius":hit_radius,"power":power,"id":id,"single":radius<=0.0})
			return true
	if not is_live_mob(combat_target):
		combat_target = nearest_combat_target(reach)
	if not is_live_mob(combat_target) or player.position.distance_to(combat_target.position)>reach:
		combat_message(tr3("ไม่มีเป้าหมายในระยะ","No target in range","目标不在范围内"))
		return false
	var direction := combat_target.position-player.position
	direction.y = 0.0
	if direction.length_squared()>0.01:
		player.rotation.y = atan2(direction.x,direction.z)
	resolve_combat_hit(combat_target,radius,power,id)
	return true

# PvP hit resolver can reuse this once real player combat is enabled.
func roll_skill_control(id: int) -> Dictionary:
	if id<0 or id>=SKILLS.size():
		return {}
	var effect := str(SKILLS[id].get("control",""))
	if effect=="root":
		return {"root":2.0}
	if effect=="stun" and randf()<0.30:
		return {"stun":1.5}
	return {}

func apply_mob_control(mob: Node3D, statuses: Dictionary):
	if not is_live_mob(mob) or bool(mob.get_meta("is_boss",false)) or bool(mob.get_meta("practice",false)):
		return
	for key in statuses:
		if float(mob.get_meta("cc_"+str(key),0.0))>0.0 or float(mob.get_meta("immune_"+str(key),0.0))>0.0:
			continue
		mob.set_meta("cc_"+str(key),float(statuses[key]))
		if key=="stun":
			clear_mob_windup(mob)

func resolve_area_hit(center: Vector3, radius: float, power: float, id: int, single: bool):
	attack_pose = 0.30
	var job := int(SKILLS[id]["job"])
	avatar_action_job=job
	var damage := attack_skill_raw(id,power)
	var control := roll_skill_control(id)
	attack_animation_arm=0
	attack_pose_span=0.30
	start_combat_performance(id,job,.38)
	var hits := 0
	var closest: Node3D
	var closest_distance := radius+0.001
	for mob in combat_mobs:
		if not is_live_mob(mob) or in_safe_zone(mob.position):
			continue
		var d := horizontal_distance(mob.position,center)
		if d>radius:
			continue
		if single:
			if d<closest_distance:
				closest = mob
				closest_distance = d
		else:
			attack_mob(mob,damage,job==3,1.0,job)
			apply_mob_control(mob,control)
			hits += 1
	if single and is_instance_valid(closest):
		attack_mob(closest,damage,job==3,1.0,job)
		apply_mob_control(closest,control)
		hits = 1
	combat_effect(center,radius,id)
	if hits==0:
		show_floating_number(player,tr3("พลาด","MISS","未命中"),Color("#c8cdd0"))
	combat_message(tr3("พลาดเป้าหมาย","Miss","未命中") if hits==0 else tr3("พลังโจมตี ","Attack power ","攻击力 ")+str(damage)+" × "+str(hits))

func resolve_combat_hit(target: Node3D, radius: float, power: float, id: int):
	if not is_live_mob(target):
		return
	var center := target.position
	if id>=0 and radius>0.0 and SKILLS[id].get("center","target")=="self":
		center = player.position
	attack_pose = 0.30
	var job := int(SKILLS[id]["job"]) if id>=0 else int(active_weapon().get("job",0))
	avatar_action_job=job
	var damage := normal_attack_raw() if id<0 else attack_skill_raw(id,power)
	var control := roll_skill_control(id)
	attack_animation_arm=0
	attack_pose_span=0.30
	if id<0 and job==4 and int(active_weapon().get("branch",0))==1:
		attack_animation_arm=fist_next_arm
		fist_next_arm=1-fist_next_arm
		attack_pose_span=minf(0.30,normal_attack_cooldown()*0.85)
		attack_pose=attack_pose_span
	start_combat_performance(id,job,minf(.52,normal_attack_cooldown()*.88) if id<0 else .48)
	var core_mult := next_core_multiplier() if id<0 and not in_safe_zone(target.position) else 1.0
	var hits := 0
	if radius>0.0:
		for mob in combat_mobs:
			if is_live_mob(mob) and mob.position.distance_to(center)<=radius and not in_safe_zone(mob.position):
				attack_mob(mob,damage,job==3,core_mult,job)
				apply_mob_control(mob,control)
				hits += 1
	else:
		attack_mob(target,damage,job==3,core_mult,job)
		apply_mob_control(target,control)
		hits = 1
	combat_effect(center,radius,id,character_job if core_mult>1.0 else (job if id<0 else -1))
	combat_message("CORE "+str(roundi(core_mult*100.0))+"%" if core_mult>1.0 else tr3("พลังโจมตี ","Attack power ","攻击力 ")+str(damage)+"  × "+str(hits)+tr3(" เป้าหมาย"," targets"," 目标"))

func boss_armor_break(mob: Node3D) -> float:
	var effect: Dictionary = mob.get_meta("armor_break",{})
	return float(effect.get("amount",0.0)) if float(effect.get("remaining",0.0))>0.0 else 0.0

func effective_mob_def(mob: Node3D) -> float:
	return float(mob.get_meta("base_def",0.0))*(1.0-boss_armor_break(mob)/100.0)

func attack_mob(mob: Node3D, damage: int, chemical: bool = false, core_mult: float = 1.0, damage_job: int = 0):
	if not is_live_mob(mob) or damage<=0:
		return
	var critical := core_mult<=1.0 and randf()*100.0<critical_rate()
	var defense := float(mob.get_meta("chem_def",mob.get_meta("base_def",0.0)))*(1.0-boss_armor_break(mob)/100.0) if chemical else effective_mob_def(mob)
	var raw := float(damage)*maxf(1.0,core_mult)*growth_damage_multiplier(mob)
	var variance := 1.0 if core_mult>1.0 else randf_range(0.95,1.05)
	var crit_mult := critical_multiplier() if critical else 1.0
	var result := damage_breakdown(raw,defense,penetration_flat(chemical),penetration_percent(chemical),variance,crit_mult)
	apply_mob_damage(mob,int(result["actual"]),3 if chemical else damage_job,critical,int(result["armor"]))

func damage_mob(mob: Node3D, damage: int):
	if not is_live_mob(mob) or damage<=0:
		return
	var result := damage_breakdown(float(damage)*growth_damage_multiplier(mob),effective_mob_def(mob))
	apply_mob_damage(mob,int(result["actual"]),0,false,int(result["armor"]))

func apply_mob_damage(mob: Node3D, actual: int, damage_job: int = 0, critical := false, armor_saved: int = 0):
	if not is_live_mob(mob) or actual<=0:
		return
	show_damage_breakdown(mob,actual,damage_job,critical,armor_saved,0.0,false)
	var practice := bool(mob.get_meta("practice",false))
	var prior_hp := int(mob.get_meta("hp",0))
	if not practice:
		combat_health=minf(max_health(),combat_health+float(mini(prior_hp,actual))*capped_stat("LIFESTEAL",equipment_stat("LIFESTEAL"))/100.0)
	var hp := maxi(1 if practice else 0,prior_hp-actual)
	mob.set_meta("hp",hp)
	if practice:
		mob.set_meta("practice_reset",3.0)
	var label := mob.get_node_or_null("CombatHP") as Label3D
	if label!=null:
		label.text = str(mob.get_meta("title"))+"  "+str(hp)+"/"+str(mob.get_meta("max_hp"))
	if hp==0:
		if mob.has_meta("quest_hunt"):
			finish_hunt(mob)
			return
		advance_hunt(mob)
		advance_story_kill(mob)
		advance_side_kill(mob)
		core_kill_rewards(mob)
		grant_exp(mob_exp_reward(mob))
		if not bool(mob.get_meta("practice",false)):
			save_character_progress()
		clear_mob_windup(mob)
		mob.hide()
		if combat_target==mob:
			combat_target=null
		get_tree().create_timer(8.0).timeout.connect(func():
			if is_instance_valid(mob):
				mob.set_meta("hp",mob.get_meta("max_hp"))
				mob.set_meta("armor_break",{})
				mob.position = mob.get_meta("spawn_pos")
				mob.set_meta("attack_wait",1.2)
				if is_instance_valid(label):
					label.text=str(mob.get_meta("title"))+"  "+str(mob.get_meta("hp"))+"/"+str(mob.get_meta("max_hp"))
				mob.show()
		)

func catalyst_spell(center:Vector3,radius:float):
	var origin:=player.global_position+Vector3.UP*1.35
	if is_instance_valid(avatar_skeleton):
		var held:=avatar_skeleton.get_node_or_null("ImportedWeaponSocket0/HeldWeapon") as Node3D
		if held:
			origin=held.to_global(Vector3(0,0,.91))
	var hit:=world.to_global(center+Vector3.UP*.82)
	var bolt:=MeshInstance3D.new()
	var crystal:=PrismMesh.new()
	crystal.size=Vector3(.13,.13,.42) if radius>0 else Vector3(.075,.075,.68)
	bolt.mesh=crystal
	var glow:=StandardMaterial3D.new()
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color=Color("#aaf576")
	bolt.material_override=glow
	bolt.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(bolt)
	bolt.global_position=origin
	if origin.distance_to(hit)>.01:
		bolt.look_at(hit,Vector3.RIGHT if absf(origin.direction_to(hit).y)>.98 else Vector3.UP)
	var flight:=bolt.create_tween()
	if radius>0:
		flight.tween_property(bolt,"global_position",origin.lerp(hit,.54)+Vector3.UP*.65,.07)
	flight.tween_property(bolt,"global_position",hit,.08)
	flight.tween_callback(bolt.queue_free)

func combat_effect(center: Vector3, radius: float, id: int, core_job: int = -1):
	play_game_effect()
	if not bool(device_settings["visual_fx"]):
		return
	var fx := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.83
	ring.outer_radius = 1.0
	fx.mesh = ring
	var mat := StandardMaterial3D.new()
	var job := core_job if core_job>=0 else (int(SKILLS[id]["job"]) if id>=0 else 0)
	if job==3:
		catalyst_spell(center,radius)
	mat.albedo_color = [Color("#f6aa39"),Color("#dd514a"),Color("#9669d9"),Color("#72ba59"),Color("#e2ad43")][job]
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fx.material_override = mat
	world.add_child(fx)
	fx.position = center+Vector3(0,0.12,0)
	fx.scale = Vector3(0.2,0.1,0.2)
	var extent := maxf(radius,0.7)
	var tween := fx.create_tween()
	tween.tween_property(fx,"scale",Vector3(extent,0.1,extent),0.28)
	tween.tween_callback(fx.queue_free)

func load_death_preference():
	auto_revive_scroll = false
	if gm_sandbox_mode:
		return
	var cfg := ConfigFile.new()
	if cfg.load("user://corpsewar_death.cfg")==OK:
		auto_revive_scroll = bool(cfg.get_value(support_progress_key(),"auto_scroll",false))

func set_auto_revive_scroll(enabled: bool):
	auto_revive_scroll = enabled
	if not gm_sandbox_mode and not progression_debug_override:
		var cfg := ConfigFile.new()
		cfg.load("user://corpsewar_death.cfg")
		cfg.set_value(support_progress_key(),"auto_scroll",enabled)
		cfg.save("user://corpsewar_death.cfg")
	if enabled and player_dead and revive_scroll_count()>0:
		use_revive_scroll()

func revive_scroll_count() -> int:
	return item_total(bag_items,REVIVE_SCROLL)

# Local GM sandbox is intentionally public for testing; never a server-admin role.
func gm_test_enabled() -> bool:
	return OS.is_debug_build() or gm_sandbox_mode

func create_gm_ui():
	gm_button = null
	gm_panel = null
	if not gm_test_enabled():
		return
	gm_button = create_menu_icon(7,"GM",toggle_gm_panel)
	gm_button.add_theme_font_size_override("font_size",14)
	gm_button.focus_mode = Control.FOCUS_NONE
	gm_button.add_theme_stylebox_override("normal",flat(Color("#875e36")))
	gm_panel = Panel.new()
	gm_panel.add_theme_stylebox_override("panel",flat(Color(0.12,0.16,0.18,0.96)))
	at(ui,gm_panel,Vector2(730,94),Vector2(382,644))
	label_at(gm_panel,tr3("GM · โหมดทดสอบ ไม่บันทึก","GM · Unsaved sandbox","GM · 不保存的沙盒"),Vector2(12,6),Vector2(320,32))
	fixed_button(gm_panel,"X",Vector2(332,8),Vector2(38,34),toggle_gm_panel)
	gm_status = label_at(gm_panel,"",Vector2(12,42),Vector2(358,32))
	gm_status.add_theme_font_size_override("font_size",14)
	for job in range(5):
		var b := fixed_button(gm_panel,str(CORE_JOB_NAMES[job]),Vector2(12+(job%2)*180,80+floori(float(job)/2.0)*43),Vector2(174,39),func(): gm_set_class(job))
		b.add_theme_font_size_override("font_size",16)
	gm_level_input = SpinBox.new()
	gm_level_input.min_value = 1
	gm_level_input.max_value = OPEN_LEVEL_CAP
	gm_level_input.step = 1
	at(gm_panel,gm_level_input,Vector2(12,214),Vector2(176,44))
	fixed_button(gm_panel,tr3("ตั้งเลเวล","Set level","设置等级"),Vector2(194,214),Vector2(176,44),func(): gm_set_level(int(gm_level_input.value)))
	fixed_button(gm_panel,"−1",Vector2(12,264),Vector2(84,42),func(): gm_set_level(character_level-1))
	fixed_button(gm_panel,"+1",Vector2(102,264),Vector2(84,42),func(): gm_set_level(character_level+1))
	fixed_button(gm_panel,"−10",Vector2(194,264),Vector2(84,42),func(): gm_set_level(character_level-10))
	fixed_button(gm_panel,"+10",Vector2(284,264),Vector2(86,42),func(): gm_set_level(character_level+10))
	gm_gold_input = SpinBox.new()
	gm_gold_input.min_value = 1
	gm_gold_input.max_value = 1000000000
	gm_gold_input.step = 1
	gm_gold_input.value = 100000
	at(gm_panel,gm_gold_input,Vector2(12,314),Vector2(176,44))
	fixed_button(gm_panel,tr3("เสกเงิน Gold","Add gold","增加金币"),Vector2(194,314),Vector2(176,44),func(): gm_add_gold(int(gm_gold_input.value)))
	fixed_button(gm_panel,"+100,000",Vector2(12,364),Vector2(174,43),func(): gm_add_gold(100000))
	fixed_button(gm_panel,"+1,000,000",Vector2(194,364),Vector2(176,43),func(): gm_add_gold(1000000))
	fixed_button(gm_panel,tr3("ทดสอบตาย","Test death","测试死亡"),Vector2(12,419),Vector2(174,52),gm_test_death)
	fixed_button(gm_panel,tr3("ทดสอบ Dash","Test Dash","测试闪避"),Vector2(194,419),Vector2(176,52),gm_cycle_dash_level)
	var trade_test := fixed_button(gm_panel,tr3("ทดสอบเทรด","Test trade","测试交易"),Vector2(12,478),Vector2(174,48),gm_test_incoming_trade)
	trade_test.add_theme_font_size_override("font_size",16)
	var boss_map_button := fixed_button(gm_panel,tr3("ลานบอส","Boss arena","首领场地"),Vector2(194,478),Vector2(176,48),func():
		if in_tiger_dungeon:
			if switch_training_map(false):
				gm_panel.hide()
		elif not in_training_map:
			if switch_training_map(true,false,false,false,true):
				gm_panel.hide()
		else:
			combat_message(tr3("กลับเมืองก่อน","Return to town first","请先返回城镇"))
	)
	boss_map_button.name="GMTigerDungeon"
	boss_map_button.add_theme_font_size_override("font_size",16)
	boss_map_button.add_theme_stylebox_override("normal",flat(Color("#73572f")))
	var test_male := fixed_button(gm_panel,tr3("ทดสอบชาย","Test male","测试男性"),Vector2(12,530),Vector2(174,48),func(): gm_test_gender(0))
	test_male.name="GMTestMale"
	test_male.add_theme_stylebox_override("normal",flat(Color("#a83a40")))
	test_male.add_theme_font_size_override("font_size",16)
	var test_female := fixed_button(gm_panel,tr3("ทดสอบหญิง","Test female","测试女性"),Vector2(194,530),Vector2(176,48),func(): gm_test_gender(1))
	test_female.name="GMTestFemale"
	test_female.add_theme_stylebox_override("normal",flat(Color("#a35b86")))
	test_female.add_theme_font_size_override("font_size",16)
	var prev_hair := fixed_button(gm_panel,"<",Vector2(12,584),Vector2(76,48),func(): gm_cycle_hair(-1))
	prev_hair.name="GMHairPrevious"
	var hair_label := label_at(gm_panel,"",Vector2(94,584),Vector2(194,48))
	hair_label.name="GMHairLabel"
	hair_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var next_hair := fixed_button(gm_panel,">",Vector2(294,584),Vector2(76,48),func(): gm_cycle_hair(1))
	next_hair.name="GMHairNext"
	var metro_button := fixed_button(gm_panel,tr3("มหานครร้าง","Metro","废城"),Vector2(194,165),Vector2(86,40),func():
		if in_leveling_preview or not in_training_map:
			if switch_training_map(not in_leveling_preview,false,not in_leveling_preview):
				gm_panel.hide()
	)
	metro_button.name = "GMMetropolis"
	var japan_button := fixed_button(gm_panel,tr3("ญี่ปุ่น","Japan","日本"),Vector2(284,165),Vector2(86,40),func():
		if in_japanese_city:
			if switch_training_map(false):
				gm_panel.hide()
		elif not in_training_map:
			if switch_training_map(true,false,false,true):
				gm_panel.hide()
		else:
			combat_message(tr3("กลับเมืองก่อน","Return to town first","请先返回城镇"))
	)
	japan_button.name = "GMJapaneseCity"
	gm_refresh_status()
	gm_panel.hide()

func gm_allowed() -> bool:
	return gm_test_enabled() and active and not player_dead and not trade_active

func gm_refresh_status():
	if is_instance_valid(gm_status):
		gm_status.text = (tr3("ชาย","Male","男") if gender==0 else tr3("หญิง","Female","女"))+" | "+str(CORE_JOB_NAMES[character_job])+" | Lv."+str(character_level)+" | G "+str(gold)
	if is_instance_valid(gm_level_input):
		gm_level_input.value = character_level
	if is_instance_valid(gm_panel):
		var hair_label := gm_panel.get_node_or_null("GMHairLabel") as Label
		if hair_label!=null:
			hair_label.text=tr3("หัวโล้น","Bald","光头") if gender==0 and hair==0 else tr3("ทรงผม ","Hair ","发型 ")+str(hair)
		var styles := gm_hair_styles(gender)
		for button_name in ["GMHairPrevious","GMHairNext"]:
			var hair_button := gm_panel.get_node_or_null(button_name) as Button
			if hair_button!=null:
				hair_button.disabled=styles.size()<2

func gm_hair_styles(sex: int) -> Array[int]:
	var styles := available_hair_styles(sex)
	if sex==0:
		styles.push_front(0)
	return styles

func gm_cycle_hair(direction: int) -> bool:
	if not gm_allowed():
		return false
	var styles := gm_hair_styles(gender)
	if styles.size()<2:
		return false
	var old_hair := hair
	var index := styles.find(hair)
	if index<0:
		index=0
	hair=styles[posmod(index+direction,styles.size())]
	if not set_model_test_mode(1):
		hair=old_hair
		return false
	progression_debug_override=true
	gm_refresh_status()
	return true

# GM-only temporary gender switch. Keep gear, stats and character position.
func gm_test_gender(sex: int) -> bool:
	if not gm_allowed() or sex<0 or sex>1:
		return false
	var old_gender := gender
	var old_hair := hair
	gender=sex
	hair=0 if gender==0 else validated_hair_style(hair,gender)
	if not set_model_test_mode(1):
		gender=old_gender
		hair=old_hair
		return false
	progression_debug_override=true
	gm_refresh_status()
	combat_message(tr3("ทดสอบโมเดลชาย","Testing male model","测试男性模型") if sex==0 else tr3("ทดสอบโมเดลหญิง","Testing female model","测试女性模型"))
	if is_instance_valid(gm_panel):
		gm_panel.hide()
	if is_instance_valid(bag) and bag.visible:
		draw_bag()
	return true

func gm_apply_profile(job: int, level: int, grant_weapons: bool) -> bool:
	if not gm_allowed() or job<0 or job>4:
		return false
	level = clampi(level,1,OPEN_LEVEL_CAP)
	var old_job := character_job
	var old_level := character_level
	var old_branch := character_branch
	character_branch=-1
	character_job = job if level>=10 else 0
	character_level = level
	var next_bag := bag_items.duplicate(true)
	var next_equipped := equipped.duplicate(true)
	for key in next_equipped.keys():
		var entry: Variant = next_equipped[key]
		if not can_equip_item(item_name(entry)):
			if not add_item_count(next_bag,entry,1):
				character_job = old_job
				character_branch=old_branch
				character_level = old_level
				combat_message(tr3("กระเป๋าเต็ม","Bag full","背包已满"))
				return false
			next_equipped.erase(key)
	if grant_weapons and character_job>0:
		for item in TEST_WEAPONS:
			if int(TEST_WEAPONS[item]["job"])==character_job and item_total(next_bag,item)==0 and not next_equipped.values().has(item) and item_total(storage_items,item)==0:
				if not add_item_count(next_bag,item,1):
					character_job = old_job
					character_branch=old_branch
					character_level = old_level
					combat_message(tr3("กระเป๋าเต็ม","Bag full","背包已满"))
					return false
	progression_debug_override = true
	bag_items = next_bag
	equipped = next_equipped
	character_exp = 0
	core_combo = 0
	if old_job!=character_job:
		cancel_revive()
		support_queue.clear()
		player_buffs.clear()
		combat_cooldowns.clear()
		support_cooldowns.clear()
		sync_class_skills()
		support_test_level = character_level
	combat_health = max_health()
	combat_energy = max_mana()
	if old_job!=character_job and is_instance_valid(model_test_root):
		set_model_test_mode(1)
	refresh_weapon_model()
	refresh_core_hud()
	refresh_exp_ui()
	refresh_combat_slots()
	combat_tick(0.0)
	gm_refresh_status()
	return true

func gm_set_class(job: int) -> bool:
	return gm_apply_profile(job,maxi(character_level,10) if job>0 else character_level,true)

func gm_set_level(level: int) -> bool:
	return gm_apply_profile(character_job,level,false)

func gm_add_gold(amount: int) -> bool:
	if not gm_allowed() or amount<=0 or amount>1000000000:
		return false
	progression_debug_override = true
	gold += amount
	gm_refresh_status()
	combat_message("GM +"+str(amount)+" Gold")
	return true

func toggle_gm_panel():
	if not gm_allowed() or bag.visible or hud_menu_open() or not is_instance_valid(gm_panel):
		return
	set_hud_menu_expanded(false)
	gm_refresh_status()
	gm_panel.visible = not gm_panel.visible

func gm_cycle_dash_level():
	if not gm_allowed():
		return
	var rank := dash_rank()
	gm_set_level(int(DASH_LEVELS[rank%5]))
	combat_message("GM TEST Lv."+str(character_level)+" · Dash "+str(dash_rank()))

func gm_test_death() -> bool:
	if not gm_test_enabled() or not active or player_dead:
		return false
	if is_instance_valid(gm_panel):
		gm_panel.hide()
	enter_player_death("GM TEST","gm",ceili(combat_health))
	return true

func create_death_ui():
	death_overlay = ColorRect.new()
	death_overlay.color = Color(0,0,0,0)
	death_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(ui,death_overlay,Vector2.ZERO,Vector2(1280,720))
	death_panel = Panel.new()
	death_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	death_panel.add_theme_stylebox_override("panel",flat(Color(0.12,0.16,0.18,0.91)))
	at(death_overlay,death_panel,Vector2(430,205),Vector2(420,310))
	var heading := label_at(death_panel,tr3("ตัวละครเสียชีวิต","You have died","角色已死亡"),Vector2(12,8),Vector2(396,32))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size",23)
	heading.add_theme_color_override("font_color",Color("#f4a69b"))
	death_cause = label_at(death_panel,"",Vector2(16,45),Vector2(388,48))
	death_cause.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	death_cause.add_theme_font_size_override("font_size",14)
	death_countdown = label_at(death_panel,"05:00",Vector2(12,94),Vector2(396,43))
	death_countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_countdown.add_theme_font_size_override("font_size",32)
	var hint := label_at(death_panel,tr3("หมดเวลา: กลับ Safe Zone","Timeout: return to Safe Zone","超时返回安全区"),Vector2(12,135),Vector2(396,22))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",14)
	death_scroll_button = fixed_button(death_panel,"",Vector2(12,162),Vector2(194,42),use_revive_scroll)
	death_scroll_button.add_theme_stylebox_override("normal",flat(Color("#367a56")))
	var safe := fixed_button(death_panel,tr3("กลับ Safe Zone","Return to Safe Zone","返回安全区"),Vector2(214,162),Vector2(194,42),return_to_safe_zone)
	safe.add_theme_stylebox_override("normal",flat(Color("#53616a")))
	death_auto = CheckBox.new()
	death_auto.text = tr3("ใช้ใบชุบอัตโนมัติ","Auto-use revive scroll","自动使用复活券")
	death_auto.add_theme_font_size_override("font_size",15)
	death_auto.button_pressed = auto_revive_scroll
	death_auto.toggled.connect(set_auto_revive_scroll)
	at(death_panel,death_auto,Vector2(12,205),Vector2(396,31))
	var chat_button := fixed_button(death_panel,tr3("แชท","Chat","聊天"),Vector2(12,240),Vector2(194,34),toggle_death_chat)
	var shop_button := fixed_button(death_panel,tr3("ร้านค้า Cash","Cash Shop","商城"),Vector2(214,240),Vector2(194,34),toggle_death_shop)
	chat_button.focus_mode = Control.FOCUS_NONE
	shop_button.focus_mode = Control.FOCUS_NONE
	death_notice = label_at(death_panel,"",Vector2(12,278),Vector2(396,24))
	death_notice.add_theme_font_size_override("font_size",12)
	create_death_chat()
	create_death_shop()
	death_overlay.hide()

func create_death_chat():
	death_chat_panel = Panel.new()
	death_chat_panel.add_theme_stylebox_override("panel",flat(Color(0.12,0.16,0.18,0.93)))
	at(death_overlay,death_chat_panel,Vector2(18,460),Vector2(398,238))
	var title := label_at(death_chat_panel,tr3("แชทบริเวณใกล้เคียง (ทดสอบ)","Nearby chat (test)","附近聊天（测试）"),Vector2(10,5),Vector2(340,30))
	title.add_theme_font_size_override("font_size",16)
	fixed_button(death_chat_panel,"X",Vector2(360,6),Vector2(30,28),toggle_death_chat)
	death_chat_log = RichTextLabel.new()
	death_chat_log.scroll_following = true
	death_chat_log.add_theme_font_size_override("normal_font_size",15)
	at(death_chat_panel,death_chat_log,Vector2(10,40),Vector2(378,146))
	death_chat_log.add_text(tr3("โหมดออฟไลน์: ข้อความทดสอบยังไม่ส่งถึงผู้เล่นจริง\n","Offline: test messages are not sent to real players\n","离线：测试消息不会发送给真实玩家\n"))
	death_chat_input = LineEdit.new()
	death_chat_input.placeholder_text = tr3("พิมพ์ข้อความขอชุบ","Ask for a revive","请求复活")
	death_chat_input.text_submitted.connect(func(_message): send_death_chat())
	at(death_chat_panel,death_chat_input,Vector2(10,194),Vector2(280,34))
	fixed_button(death_chat_panel,tr3("ส่ง","Send","发送"),Vector2(296,194),Vector2(92,34),send_death_chat)
	death_chat_panel.hide()

func toggle_death_chat():
	if not player_dead:
		return
	death_chat_panel.visible = not death_chat_panel.visible
	if death_chat_panel.visible:
		death_chat_input.grab_focus()
	else:
		death_chat_input.release_focus()

func send_death_chat():
	if not player_dead:
		return
	var message := death_chat_input.text.strip_edges()
	if message.is_empty():
		return
	death_chat_log.add_text(character_name+": "+message.left(240)+"\n")
	death_chat_input.clear()

func create_death_shop():
	death_shop_panel = Panel.new()
	death_shop_panel.add_theme_stylebox_override("panel",flat(Color(0.12,0.16,0.18,0.95)))
	at(death_overlay,death_shop_panel,Vector2(864,205),Vector2(400,310))
	var title := label_at(death_shop_panel,tr3("ร้านค้า Cash (ทดสอบ)","Cash Shop (test)","商城（测试）"),Vector2(14,8),Vector2(340,34))
	title.add_theme_font_size_override("font_size",21)
	fixed_button(death_shop_panel,"X",Vector2(360,8),Vector2(30,32),toggle_death_shop)
	death_shop_balance = label_at(death_shop_panel,"",Vector2(14,47),Vector2(370,30))
	var item := label_at(death_shop_panel,tr3("ใบชุบชีวิต","Revive scroll","复活券"),Vector2(14,91),Vector2(370,30))
	item.add_theme_font_size_override("font_size",20)
	label_at(death_shop_panel,"10 Test Cash / 1",Vector2(14,124),Vector2(370,28))
	death_shop_quantity = SpinBox.new()
	death_shop_quantity.min_value = 1
	death_shop_quantity.max_value = 10
	death_shop_quantity.step = 1
	death_shop_quantity.value = 1
	at(death_shop_panel,death_shop_quantity,Vector2(14,162),Vector2(180,42))
	death_shop_buy = fixed_button(death_shop_panel,tr3("ซื้อ","Buy","购买"),Vector2(204,162),Vector2(182,42),buy_death_scrolls)
	death_shop_buy.add_theme_stylebox_override("normal",flat(Color("#367a56")))
	death_shop_notice = label_at(death_shop_panel,tr3("ใช้เงินทดสอบเท่านั้น ไม่มีเงินจริง","Test currency only, no real payments","仅测试币，不涉及真钱"),Vector2(14,218),Vector2(372,75))
	death_shop_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	death_shop_notice.add_theme_font_size_override("font_size",14)
	death_shop_panel.hide()

func toggle_death_shop():
	if not player_dead:
		return
	death_shop_panel.visible = not death_shop_panel.visible
	death_shop_balance.text = "Test Cash: "+str(test_cash)

func buy_death_scrolls():
	if not player_dead or not death_shop_panel.visible:
		return
	var amount := clampi(int(death_shop_quantity.value),1,10)
	var cost := amount*TEST_SCROLL_PRICE
	if test_cash<cost or not add_item_count(bag_items,REVIVE_SCROLL,amount):
		death_shop_notice.text = tr3("เงินไม่พอหรือกระเป๋าเต็ม","Not enough cash or bag is full","余额不足或背包已满")
		return
	test_cash -= cost
	death_shop_balance.text = "Test Cash: "+str(test_cash)
	death_shop_notice.text = tr3("ซื้อสำเร็จ กดใช้ใบชุบได้เลย","Purchased. Use a revive scroll now.","购买成功，可使用复活券")
	update_death_ui()
	if auto_revive_scroll:
		use_revive_scroll()

func death_pointer_on_ui(pos: Vector2) -> bool:
	for panel in [death_panel,death_chat_panel,death_shop_panel]:
		if is_instance_valid(panel) and panel.visible and panel.get_global_rect().has_point(pos):
			return true
	return false

func dead_camera_input(event: InputEvent):
	if event is InputEventScreenTouch:
		if event.pressed:
			if death_pointer_on_ui(event.position):
				return
			touches[event.index] = event.position
			if touches.size()==2:
				var vals := touches.values()
				pinch = vals[0].distance_to(vals[1])
		else:
			touches.erase(event.index)
			pinch = 0.0
	elif event is InputEventScreenDrag:
		if not touches.has(event.index):
			return
		if target_touch_start.has(event.index) and event.position.distance_to(target_touch_start[event.index])>12.0:
			target_touch_start.erase(event.index)
		touches[event.index] = event.position
		if touches.size()==1:
			yaw -= event.relative.x*0.008
			pitch = clampf(pitch-event.relative.y*0.005,0.12,1.2)
		elif touches.size()==2:
			var vals := touches.values()
			var d: float = vals[0].distance_to(vals[1])
			if pinch>0.0:
				distance = clampf(distance-(d-pinch)*0.025,3,24)
			pinch = d
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		if not death_pointer_on_ui(event.position):
			yaw -= event.relative.x*0.008
			pitch = clampf(pitch-event.relative.y*0.005,0.12,1.2)
	elif event is InputEventMouseButton and event.pressed and not death_pointer_on_ui(event.position):
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:
			distance = maxf(3,distance-1)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			distance = minf(24,distance+1)

func update_death_ui():
	if not is_instance_valid(death_overlay):
		return
	death_overlay.visible = player_dead
	if not player_dead:
		if is_instance_valid(death_chat_panel):
			death_chat_panel.hide()
			death_chat_input.release_focus()
		if is_instance_valid(death_shop_panel):
			death_shop_panel.hide()
		return
	var seconds := ceili(death_remaining)
	death_countdown.text = "%02d:%02d" % [floori(float(seconds)/60.0),seconds%60]
	var source_type := tr3("ผู้เล่น","Player","玩家") if death_source_type=="player" else tr3("มอนสเตอร์","Monster","怪物")
	if death_source_type=="gm":
		source_type = tr3("คำสั่งทดสอบ","Test command","测试指令")
	death_cause.text = tr3("สาเหตุการตาย: ","Killed by: ","死亡原因：")+source_type+"  "+death_source+"\n"+tr3("ความเสียหายครั้งสุดท้าย: ","Final damage: ","最后伤害：")+str(death_damage)+" | -"+str(death_gold_lost)+" G"
	var count := revive_scroll_count()
	death_scroll_button.text = tr3("ใช้ใบชุบ","Use revive scroll","使用复活券")+" ("+str(count)+")"
	death_scroll_button.disabled = count<=0
	death_notice.text = tr3("ไม่มีใบชุบในกระเป๋า","No revive scroll in bag","背包内没有复活券") if count<=0 else tr3("ใช้ใบชุบ 1 ใบเพื่อฟื้นที่เดิม","Consumes 1 scroll to revive here","消耗1张复活券原地复活")

func player_defense(pvp: bool = false) -> float:
	return maxf(0.0,(mode_equipment_stat("DEF",pvp)+floorf((total_attribute("STA")-10.0)*0.2))*(1.0+support_value("DEF")/100.0))

func in_safe_zone(pos: Vector3) -> bool:
	if not in_training_map and is_instance_valid(main_city_ground):
		return main_city_ground.call("is_city",pos.x,pos.z)
	return (not in_training_map or in_leveling_preview) and absf(pos.x)<=15.0 and absf(pos.z)<=15.0

func receive_player_damage(raw_damage: float, attacker: String, source_type: String = "monster", statuses: Dictionary = {}, chemical: bool = false, flat_pen: float = 0.0, pct_pen: float = 0.0, attacker_job: int = -1) -> int:
	if not active or player_dead or in_safe_zone(player.position) or (raw_damage<=0.0 and statuses.is_empty()):
		return 0
	recent_combat=10.0
	if dash_left>0.0:
		perfect_dodge_count += 1
		show_floating_number(player,tr3("หลบ","DODGE","闪避"),Color("#c8cdd0"))
		combat_message(tr3("หลบสมบูรณ์!","PERFECT DODGE!","完美闪避！"))
		return 0
	var pvp := source_type.to_lower() in ["player","pvp"]
	for key in statuses:
		if key in ["root","stun"]:
			if has_control(str(key)) or float(control_immunity.get(key,0.0))>0.0 or float(statuses[key])<=0.0:
				continue
			player_statuses[key] = (2.0 if key=="root" else 1.5) if pvp else float(statuses[key])
			motion_duration=0.0
			motion_attack.clear()
			player.position.y=leveling_preview.call("floor_y",player.position.x,player.position.z) if in_leveling_preview else 0.0
			cancel_pointer_move()
			if key=="stun":
				cancel_revive()
		else:
			player_statuses[key] = maxf(float(player_statuses.get(key,0.0)),float(statuses[key])*(1.0-status_resistance()/100.0)*(PVP_STATUS_FACTOR if pvp else 1.0))
	if raw_damage<=0.0:
		return 0
	var blocked := randf()*100.0<block_rate()
	var block_pct := block_reduction() if blocked else 0.0
	var defense := chemical_defense(pvp) if chemical else player_defense(pvp)
	var result := pvp_damage_breakdown(raw_damage,attacker_job,character_job,defense,flat_pen,pct_pen,1.0,1.0,block_pct) if pvp else damage_breakdown(raw_damage,defense,flat_pen,pct_pen,1.0,1.0,block_pct)
	var damage := maxi(1,roundi(float(result["actual"])*(1.0-capped_stat("DAMAGE_REDUCTION",equipment_stat("DAMAGE_REDUCTION"))/100.0)))
	if damage>0:
		riding=false
	combat_health = maxf(0.0,combat_health-float(damage))
	show_damage_breakdown(player,damage,3 if chemical else 0,false,int(result["armor"]),block_pct,true)
	if combat_health<=0.0:
		enter_player_death(attacker,source_type,damage)
	else:
		combat_message(attacker+"  -"+str(damage)+" HP")
	return damage

func enter_player_death(attacker: String, source_type: String, damage: int):
	cancel_pointer_move()
	mouse_world_pending = false
	mouse_orbit_active = false
	if player_dead:
		return
	player_dead = true
	shop_session=0
	shop_cash=false
	shop_mode=-1
	riding=false
	death_gold_lost=0
	if source_type.to_lower() not in ["gm","arena","event","training"] and not in_training_map:
		death_gold_lost=floori(float(gold)*0.02)
		gold-=death_gold_lost
		save_character_progress()
	set_hud_menu_expanded(false)
	close_hud_menu()
	clear_trade_request()
	core_combo = 0
	refresh_core_hud()
	locked_player = null
	follow_player = null
	if is_instance_valid(target_panel):
		target_panel.hide()
	if is_instance_valid(target_shop):
		target_shop.queue_free()
	if is_instance_valid(target_whisper):
		target_whisper.queue_free()
	if trade_active:
		cancel_trade(tr3("ยกเลิกการแลกเปลี่ยน: ตัวละครตาย","Trade cancelled: character died","角色死亡，交易取消"),false)
	dash_left = 0.0
	dash_speed_remaining = 0.0
	for mob in combat_mobs:
		if is_instance_valid(mob):
			clear_mob_windup(mob)
	combat_health = 0.0
	death_remaining = DEATH_TIMEOUT
	death_source = attacker
	death_source_type = source_type
	death_damage = damage
	cancel_revive()
	support_queue.clear()
	motion_duration = 0.0
	motion_attack.clear()
	player.position.y = leveling_preview.call("floor_y",player.position.x,player.position.z) if in_leveling_preview else 0.0
	player.rotation.z = PI/2.0
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	move_id = -1
	touches.clear()
	pinch = 0.0
	combat_target = null
	if is_instance_valid(bag):
		bag.hide()
	if is_instance_valid(support_panel):
		support_panel.hide()
	if is_instance_valid(gm_panel):
		gm_panel.hide()
	if is_instance_valid(gm_button):
		gm_button.hide()
	if is_instance_valid(combat_health_label):
		refresh_hud_profile()
	update_death_ui()
	if auto_revive_scroll and revive_scroll_count()>0:
		use_revive_scroll()

func death_tick(delta: float):
	if not player_dead:
		return
	age_support_buffs(player_buffs,delta)
	death_remaining = maxf(0.0,death_remaining-delta)
	if death_remaining<=0.0:
		return_to_safe_zone()
	else:
		update_death_ui()

func recover_player(destination: Vector3, fraction: float = 1.0, from_support: bool = false):
	if not player_dead:
		return
	player_dead = false
	uploaded_rise_left=0.0
	if from_support and gender==0:
		var rise := read_uploaded_clip("rise")
		if not rise.is_empty():
			var clip: Animation=rise["clip"]
			uploaded_rise_left=clip.length
	dash_left = 0.0
	dash_speed_remaining = 0.0
	player_statuses.clear()
	control_immunity.clear()
	death_remaining = 0.0
	if is_instance_valid(gm_button):
		gm_button.show()
	player.position = Vector3(destination.x,0.0,destination.z)
	if in_leveling_preview:
		player.position = leveling_preview.call("walk_position",player.position,player.position)
	if not in_training_map and is_instance_valid(main_city_ground):
		player.position = main_city_ground.call("walk_position",player.position,player.position)
	player.rotation.z = 0.0
	for part in legs+arms:
		part.rotation = Vector3.ZERO
	combat_health = max_health()*fraction
	combat_energy = max_mana()*fraction
	basic_cooldown = 0.0
	dash_cooldown = 0.0
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	move_id = -1
	touches.clear()
	update_death_ui()
	if is_instance_valid(bag):
		draw_bag()
	update_camera()

func use_revive_scroll():
	if not player_dead:
		return
	for index in bag_items.keys():
		if item_name(bag_items[index])==REVIVE_SCROLL:
			take_item_count(bag_items,int(index),1)
			save_character_progress()
			recover_player(player.position)
			combat_message(tr3("ฟื้นด้วยใบชุบ","Revived with scroll","使用复活券复活"))
			return
	update_death_ui()

func return_to_safe_zone():
	if not player_dead:
		return
	var destination: Vector3 = main_city_ground.call("spawn_point") if not in_training_map and is_instance_valid(main_city_ground) else Vector3.ZERO
	recover_player(destination)
	combat_message(tr3("กลับ Safe Zone","Returned to Safe Zone","已返回安全区"))

# Prototype incoming combat: hostile mobs pursue within a leash and stop at safe zone.
func clear_mob_windup(mob: Node3D):
	mob.set_meta("windup",0.0)
	var warning := mob.get_node_or_null("AttackWarning") as MeshInstance3D
	if warning!=null:
		warning.hide()

func begin_mob_windup(mob: Node3D):
	mob.set_meta("windup",1.1 if bool(mob.get_meta("is_boss",false)) else 0.7)
	var warning := mob.get_node_or_null("AttackWarning") as MeshInstance3D
	if warning!=null:
		warning.show()

func horizontal_distance(a: Vector3,b: Vector3) -> float:
	return Vector2(a.x-b.x,a.z-b.z).length()

func mob_combat_tick(delta: float):
	if player_dead:
		return
	for mob in combat_mobs:
		if in_tiger_dungeon and is_live_mob(mob) and mob.has_meta("test_boss_kind"):
			var visual:=mob.get_node_or_null("BossVisual") as Node3D
			if is_instance_valid(visual) and bool(visual.call("step_attack",delta,player.global_position)):
				if horizontal_distance(player.position,mob.position)<=5.0:
					receive_player_damage(float(mob.get_meta("attack_damage")),str(mob.get_meta("title")),"monster",{},int(mob.get_meta("test_boss_kind"))==0)
			continue
		if not is_live_mob(mob) or bool(mob.get_meta("practice",false)):
			continue
		for key in ["root","stun"]:
			var immune_key := "immune_"+str(key)
			var cc_key := "cc_"+str(key)
			mob.set_meta(immune_key,maxf(0.0,float(mob.get_meta(immune_key,0.0))-delta))
			var prior := float(mob.get_meta(cc_key,0.0))
			mob.set_meta(cc_key,maxf(0.0,prior-delta))
			if prior>0.0 and prior<=delta:
				mob.set_meta(immune_key,3.0)
		if float(mob.get_meta("cc_stun",0.0))>0.0:
			continue
		var rooted := float(mob.get_meta("cc_root",0.0))>0.0
		var spawn: Vector3 = mob.get_meta("spawn_pos")
		var before := mob.position
		var offset := player.position-mob.position
		offset.y = 0.0
		var distance_to_player := offset.length()
		var outside := not in_safe_zone(player.position)
		var leash_ok := horizontal_distance(player.position,spawn)<=24.0
		var windup := float(mob.get_meta("windup",0.0))
		if windup>0.0:
			if not outside or not leash_ok:
				clear_mob_windup(mob)
				mob.set_meta("attack_wait",1.2)
				continue
			windup = maxf(0.0,windup-delta)
			mob.set_meta("windup",windup)
			if windup<=0.0:
				clear_mob_windup(mob)
				mob.set_meta("attack_wait",2.0)
				if distance_to_player<=float(mob.get_meta("strike_radius",2.6)):
					var dealt := receive_player_damage(float(mob.get_meta("attack_damage",12)),str(mob.get_meta("title","Monster")))
					var reflected := floori(float(dealt)*capped_stat("REFLECT",equipment_stat("REFLECT"))/100.0)
					if reflected>0 and not player_dead and is_live_mob(mob):
						apply_mob_damage(mob,reflected)
					if player_dead:
						return
			continue
		if outside and leash_ok and distance_to_player<=12.0:
			mob.rotation.y = atan2(offset.x,offset.z)
			var attack_range := 4.0 if bool(mob.get_meta("is_boss",false)) else 2.1
			if distance_to_player>attack_range and not rooted:
				mob.position += offset.normalized()*minf(3.0*delta,distance_to_player-attack_range+0.05)
			var wait := maxf(0.0,float(mob.get_meta("attack_wait",1.2))-delta)
			mob.set_meta("attack_wait",wait)
			if distance_to_player<=attack_range and wait<=0.0:
				begin_mob_windup(mob)
		else:
			if not rooted:
				mob.position = mob.position.move_toward(spawn,3.0*delta)
			mob.set_meta("attack_wait",1.2)
		if in_leveling_preview and before!=mob.position:
			mob.position = leveling_preview.call("walk_position",mob.position,before)

func combat_tick(delta: float):
	tick_trade_request(delta)
	if exp_notice_time>0.0:
		exp_notice_time = maxf(0.0,exp_notice_time-delta)
		if exp_notice_time==0.0 and is_instance_valid(exp_notice):
			exp_notice.hide()
	# The boost starts after Dash landing and keeps counting through other skills.
	if motion_duration<=0.0 or dash_left<=0.0:
		dash_speed_remaining = maxf(0.0,dash_speed_remaining-delta)
	dash_left = maxf(0.0,dash_left-delta)
	for key in control_immunity.keys():
		control_immunity[key]=maxf(0.0,float(control_immunity[key])-delta)
	for key in player_statuses.keys():
		var remaining := maxf(0.0,float(player_statuses[key])-delta)
		if remaining<=0.0:
			player_statuses.erase(key)
			if key in ["root","stun"]:
				control_immunity[key]=3.0
		else:
			player_statuses[key] = remaining
	basic_cooldown = maxf(0.0,basic_cooldown-delta)
	dash_cooldown = maxf(0.0,dash_cooldown-delta)
	combat_energy = minf(max_mana(),combat_energy+delta*6.0)
	support_tick(delta)
	for id in combat_cooldowns:
		combat_cooldowns[id]=maxf(0.0,float(combat_cooldowns[id])-delta)
	if not is_instance_valid(combat_hud):
		return
	refresh_hud_profile()
	refresh_hud_tracker()
	refresh_hud_buffs()
	refresh_target_panel()
	refresh_target_map()
	for i in range(combat_buttons.size()):
		var id: int = skill_slots[i]
		var cd := float(combat_cooldowns.get(id,0.0))
		combat_buttons[i].visible = i<available_skill_slots()
		combat_slot_labels[i].visible = combat_buttons[i].visible
		combat_buttons[i].disabled = not combat_buttons[i].visible or id<0 or cd>0.0 or motion_duration>0.0 or revive_remaining>0.0 or has_control("stun") or (has_control("root") and id>=0 and SKILLS[id].has("mobility"))
		combat_slot_labels[i].text = str(snappedf(cd,0.1))+"s" if cd>0.0 else str(i+1)
	basic_button.disabled = basic_cooldown>0.0 or motion_duration>0.0 or revive_remaining>0.0 or has_control("stun")
	for i in range(dash_buttons.size()):
		var button := dash_buttons[i]
		button.disabled = dash_cooldown>0.0 or motion_duration>0.0 or has_control("root")
		button.text = str(snappedf(dash_cooldown,0.1))+"s" if dash_cooldown>0.0 else tr3("หลบ","Dash","闪避")+" "+str(dash_rank())
	if is_instance_valid(dash_speed_label):
		dash_speed_label.text = tr3("วิ่งเร็ว","Speed","加速")+" +20% · "+str(snappedf(dash_speed_remaining,0.1))+"s" if dash_speed_remaining>0.0 else ""
	status_time = maxf(0.0,status_time-delta)
	if status_time==0.0:
		combat_status.text = ""

# Touch ownership is fixed at press time. Joystick contacts never join camera gestures.
func camera_touch_ids() -> Array:
	var ids: Array = []
	for id in touches:
		if id != move_id:
			ids.append(id)
	return ids

func reset_game_gestures():
	touches.clear()
	target_touch_start.clear()
	move_id = -1
	move_axis = Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	pinch = 0.0
	mouse_world_pending = false
	mouse_orbit_active = false

func joystick_drag_at(pos: Vector2):
	if not is_instance_valid(stick):
		return
	var raw := ((pos-move_start)/(60.0*maxf(0.2,stick.scale.x))).limit_length()
	var strength := raw.length()
	const DEAD_ZONE := 0.085
	move_axis = raw.normalized()*clampf((strength-DEAD_ZONE)/(1.0-DEAD_ZONE),0.0,1.0) if strength > DEAD_ZONE else Vector2.ZERO

func refresh_camera_pinch():
	var ids := camera_touch_ids()
	pinch = 0.0
	if ids.size() == 2:
		var first: Vector2 = touches[ids[0]]
		var second: Vector2 = touches[ids[1]]
		pinch = first.distance_to(second)

func queue_camera_orbit(relative: Vector2):
	# Use logical viewport units so a swipe feels similar across device resolutions.
	var extent := get_viewport().get_visible_rect().size
	var factor := 720.0/maxf(360.0,minf(extent.x,extent.y))
	yaw = fposmod(yaw-relative.x*0.008*factor,TAU)
	pitch = clampf(pitch-relative.y*0.005*factor,0.12,1.2)

func advance_gesture_smoothing(delta: float):
	var move_blend := 1.0-exp(-25.0*delta)
	if move_axis.length_squared() < 0.000001:
		filtered_move_axis = Vector2.ZERO
	else:
		filtered_move_axis = filtered_move_axis.lerp(move_axis,move_blend)

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		reset_game_gestures()

func _input(event):
	if not active:
		return
	if hud_editing:
		hud_editor_input(event)
		return
	if player_dead:
		dead_camera_input(event)
		return
	if bag.visible or hud_menu_open() or (is_instance_valid(target_shop) and target_shop.visible) or (is_instance_valid(target_whisper) and target_whisper.visible):
		cancel_pointer_move()
		reset_game_gestures()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_F: basic_attack()
			KEY_1: cast_skill_slot(0)
			KEY_2: cast_skill_slot(1)
			KEY_3: cast_skill_slot(2)
			KEY_4: cast_skill_slot(3)
			KEY_5: cast_skill_slot(4)
			KEY_6: cast_skill_slot(5)
			KEY_7: cast_skill_slot(6)
			KEY_8: cast_skill_slot(7)
			KEY_TAB: cycle_combat_target()
			KEY_T: cycle_player_target()
			KEY_B: toggle_support_panel()
			KEY_R: start_dash(movement_input())
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if touches.has(event.index):
				return
			if joystick_at(event.position):
				if move_id == -1 and not mouse_move_active:
					set_tracker_focus(false)
					cancel_pointer_move()
					move_id = event.index
					move_start = event.position
					move_axis = Vector2.ZERO
					filtered_move_axis = Vector2.ZERO
					touches[event.index] = event.position
					# Prevent an existing camera tap from becoming click-to-walk.
					target_touch_start.clear()
					get_viewport().set_input_as_handled()
				return
			if is_instance_valid(hud_tracker) and hud_tracker.get_global_rect().has_point(event.position):
				if move_id == -1 and not mouse_move_active:
					set_tracker_focus(true)
				return
			if target_ui_at(event.position):
				return
			var ids := camera_touch_ids()
			if ids.size() >= 2:
				return
			touches[event.index] = event.position
			if ids.is_empty() and move_id == -1 and not mouse_move_active:
				target_touch_start[event.index] = event.position
				cancel_pointer_move()
			else:
				target_touch_start.clear()
			if ids.size() == 1:
				refresh_camera_pinch()
			get_viewport().set_input_as_handled()
		else:
			if not touches.has(event.index):
				return
			var is_move: bool = event.index == move_id
			var is_tap: bool = not is_move and move_id == -1 and not mouse_move_active and target_touch_start.has(event.index) and event.position.distance_to(target_touch_start[event.index]) <= 12.0
			target_touch_start.erase(event.index)
			touches.erase(event.index)
			if is_move:
				move_id = -1
				move_axis = Vector2.ZERO
				filtered_move_axis = Vector2.ZERO
			else:
				# Rebase only when a camera contact leaves, not when the joystick leaves.
				refresh_camera_pinch()
			if is_tap and not event.canceled and not target_ui_at(event.position):
				click_world(event.position,false)
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if not touches.has(event.index):
			return
		var previous: Vector2 = touches[event.index]
		touches[event.index] = event.position
		if event.index == move_id:
			joystick_drag_at(event.position)
			get_viewport().set_input_as_handled()
			return
		var ids := camera_touch_ids()
		if ids.size() == 1:
			if target_touch_start.has(event.index) and event.position.distance_to(target_touch_start[event.index]) > 12.0:
				target_touch_start.erase(event.index)
			if not target_touch_start.has(event.index):
				queue_camera_orbit(event.position-previous)
		elif ids.size() == 2:
			var first: Vector2 = touches[ids[0]]
			var second: Vector2 = touches[ids[1]]
			var d := first.distance_to(second)
			if pinch > 0.0:
				var extent := get_viewport().get_visible_rect().size
				distance = clampf(distance-(d-pinch)*0.025*720.0/maxf(360.0,minf(extent.x,extent.y)),3.0,24.0)
			pinch = d
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if event.device==-1:
			return
		if mouse_move_active:
			joystick_drag_at(event.position)
		if mouse_world_pending and event.position.distance_to(mouse_world_press)>12.0:
			mouse_world_pending = false
		if mouse_orbit_active:
			queue_camera_orbit(event.relative)
	elif event is InputEventMouseButton:
		if event.device==-1:
			return
		if event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:
				if joystick_at(event.position):
					if move_id == -1:
						set_tracker_focus(false)
						cancel_pointer_move()
						mouse_move_active = true
						move_start = event.position
						move_axis = Vector2.ZERO
						filtered_move_axis = Vector2.ZERO
						mouse_world_pending = false
						get_viewport().set_input_as_handled()
					return
				if is_instance_valid(hud_tracker) and hud_tracker.get_global_rect().has_point(event.position):
					set_tracker_focus(true)
					mouse_world_pending=false
					return
				mouse_world_pending = not target_ui_at(event.position)
				mouse_world_press = event.position
			else:
				if mouse_move_active:
					mouse_move_active = false
					move_axis = Vector2.ZERO
					filtered_move_axis = Vector2.ZERO
					get_viewport().set_input_as_handled()
					return
				if mouse_world_pending and event.position.distance_to(mouse_world_press)<=12.0:
					click_world(event.position,true)
				mouse_world_pending = false
		elif event.button_index==MOUSE_BUTTON_RIGHT:
			mouse_orbit_active = event.pressed and not target_ui_at(event.position)
			if mouse_orbit_active:
				mouse_world_pending = false
		elif event.pressed and not target_ui_at(event.position):
			if event.button_index==MOUSE_BUTTON_WHEEL_UP:
				distance = maxf(3.0,distance-1.0)
			elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
				distance = minf(24.0,distance+1.0)

func _process(delta):
	refresh_responsive_layout()
	if not active:
		if is_instance_valid(creation_name) and creation_name.is_inside_tree() and is_instance_valid(creation_confirm) and creation_name.text != creation_last_checked:
			validate_creation_name()
		update_preview_motion(profile_preview_motion,delta)
		return
	if is_instance_valid(bag) and bag.visible:
		update_preview_motion(inventory_preview_motion,delta)
	survival_tick(delta)
	hunt_tick(delta)
	if hud_editing:
		return
	advance_gesture_smoothing(delta)
	if player_dead:
		death_tick(delta)
		avatar_update_animation(delta,0.0)
		update_camera(delta)
		return
	recent_combat=maxf(0.0,recent_combat-delta)
	mob_combat_tick(delta)
	if player_dead:
		return
	var axis := Vector2.ZERO if bag.visible or hud_menu_open() or (is_instance_valid(target_shop) and target_shop.visible) or (is_instance_valid(target_whisper) and target_whisper.visible) else movement_input(true)
	if is_instance_valid(follow_player) and float(follow_player.get_meta("hp",0.0))<=0.0:
		follow_player = null
	if axis.length()>0.05:
		cancel_pointer_move()
		follow_player = null
		cancel_revive()
	elif not bag.visible and not hud_menu_open() and not (is_instance_valid(target_shop) and target_shop.visible) and not (is_instance_valid(target_whisper) and target_whisper.visible) and revive_remaining<=0.0 and motion_duration<=0.0 and (pointer_move_active or is_instance_valid(pointer_attack_target)):
		axis = pointer_axis(delta)
		if axis.length()>0.05:
			cancel_revive()
	elif not bag.visible and not hud_menu_open() and not (is_instance_valid(target_shop) and target_shop.visible) and not (is_instance_valid(target_whisper) and target_whisper.visible) and revive_remaining<=0.0 and target_is_player(follow_player) and float(follow_player.get_meta("hp",0.0))>0.0:
		var offset := follow_player.position-player.position
		offset.y = 0.0
		if offset.length()>2.0:
			var local := offset.normalized().rotated(Vector3.UP,-yaw)
			axis = Vector2(local.x,local.z)*minf(1.0,(offset.length()-2.0)/maxf(delta*7.0,0.01))
	if city_destination>=0 and not bag.visible and not hud_menu_open() and not has_control("root") and not has_control("stun"):
		if advance_city_route():
			axis=Vector2.ZERO
	combat_tick(delta)
	if has_control("root") or has_control("stun"):
		axis=Vector2.ZERO
	if uploaded_rise_left>0.0:
		axis=Vector2.ZERO
	var old_walk_pos: Vector3 = player.position
	var direction := Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw)
	if motion_duration>0.0:
		advance_combat_motion(delta)
	elif direction.length() > 0.05:
		player.position += direction*lerpf(2.5,7.0,axis.length())*(1.0+(float(survival.get("mount_speed",0)) if riding else lerpf(capped_stat("SPEED",support_value("SPEED")+equipment_stat("SPEED")),run_speed_bonus(),axis.length()))/100.0)*delta
		player.position.x = clampf(player.position.x,-map_walk_limit(),map_walk_limit())
		player.position.z = clampf(player.position.z,-map_walk_limit(),map_walk_limit())
		player.rotation.y = lerp_angle(player.rotation.y,atan2(direction.x,direction.z),1.0-exp(-22.0*delta))
		walk_phase += delta*10.0
		for i in range(2):
			legs[i].rotation.x = sin(walk_phase+i*PI)*0.55
			arms[i].rotation.x = -legs[i].rotation.x
	else:
		for part in legs+arms:
			part.rotation.x = lerpf(part.rotation.x,0,0.2)
	if revive_remaining>0.0:
		for arm in arms:
			arm.rotation.x = -1.15+sin(revive_remaining*7.0)*0.12
	elif attack_pose>0.0:
		attack_pose=maxf(0.0,attack_pose-delta)
		if arms.size()>attack_animation_arm:
			arms[attack_animation_arm].rotation.x = -sin(attack_pose/maxf(0.01,attack_pose_span)*PI)*1.65
	constrain_obsidian_walk(old_walk_pos)
	if in_leveling_preview and is_instance_valid(leveling_preview):
		var jump_height := 0.0
		if motion_duration>0.0:
			jump_height = sin(clampf(motion_elapsed/motion_duration,0.0,1.0)*PI)*motion_height
		player.position = leveling_preview.call("walk_position",player.position,old_walk_pos,jump_height)
	if not in_training_map and is_instance_valid(main_city_ground):
		var city_jump := 0.0
		if motion_duration > 0.0:
			city_jump = sin(clampf(motion_elapsed/motion_duration,0.0,1.0)*PI)*motion_height
		if is_instance_valid(main_city_dressing):
			player.position=main_city_dressing.call("constrain_walk",player.position,old_walk_pos)
		player.position = main_city_ground.call("walk_position",player.position,old_walk_pos,city_jump)
		main_city_ground.call("stream_at",player.position)
		if is_instance_valid(main_city_dressing):
			player.position.y+=float(main_city_dressing.call("elevated_walk_offset",player.position))
	avatar_update_animation(delta,axis.length())
	knob.position = Vector2(46,46)+filtered_move_axis*44
	update_camera(delta)

func update_camera(delta: float = 0.0):
	# Logical input changes immediately; interpolate only the rendered orbit.
	var blend := 1.0-exp(-24.0*delta) if delta > 0.0 else 1.0
	camera_render_yaw = lerp_angle(camera_render_yaw,yaw,blend)
	camera_render_pitch = lerpf(camera_render_pitch,pitch,blend)
	camera_render_distance = lerpf(camera_render_distance,distance,blend)
	rig.position = player.position+Vector3(0,1.3,0)
	rig.rotation.y = camera_render_yaw
	camera.position = Vector3(0,sin(camera_render_pitch)*camera_render_distance,cos(camera_render_pitch)*camera_render_distance)
	if in_leveling_preview and is_instance_valid(leveling_preview):
		var desired := camera.global_position
		var safe_position: Vector3 = leveling_preview.call("camera_end",rig.global_position,desired)
		if safe_position.distance_to(rig.global_position)<0.05:
			safe_position = rig.global_position.lerp(desired,0.1/maxf(distance,0.1))
		camera.global_position = safe_position
	elif not in_training_map and is_instance_valid(main_city_ground):
		camera.global_position = main_city_ground.call("camera_end",rig.global_position,camera.global_position)
		if is_instance_valid(main_city_dressing):
			camera.global_position=main_city_dressing.call("camera_end",rig.global_position,camera.global_position)
	camera.look_at(rig.global_position)

# Reflow independent logical panels into two vertical regions, preserving control signals.
func layout_split_bag():
	bag_content.size = bag.size
	for node in bag_content.get_children():
		if not node is Control:
			continue
		var c := node as Control
		if not c.has_meta("landscape_pos"):
			c.set_meta("landscape_pos",c.position)
		var pos: Vector2 = c.get_meta("landscape_pos")
		c.position = pos
		c.scale = Vector2.ONE
		if not layout_portrait:
			continue
		if trade_active and c==trade_review_panel:
			fit_centered(c,Vector2(700,480),Vector2(704,1200))
			continue
		if pos.y<64.0:
			if pos.x>=895.0:
				c.position=Vector2(480+(pos.x-895)*0.72,8)
				c.scale=Vector2.ONE*0.72
			elif not trade_active and shop_mode<0:
				c.position=Vector2(8+(pos.x-18)*0.98,48)
				c.scale=Vector2.ONE*0.98
			else:
				c.position=Vector2(8+pos.x*0.5,8 if pos.x<350 else 44)
				c.scale=Vector2.ONE*0.5
			continue
		if pos.y>=600.0 and not trade_active and shop_mode<0:
			c.position=Vector2(12,1160)
			c.scale=Vector2.ONE*0.78
			continue
		var left_width := 596.0 if trade_active or bag_tab==1 or shop_mode>=0 else (432.0 if bag_tab==2 else 480.0)
		var left := pos.x<left_width
		var top := not left if trade_active else left
		var source_width := left_width if left else 1192.0-left_width
		var source_x := 0.0 if left else left_width
		var factor := minf(684.0/source_width,526.0/(576.0 if trade_active or shop_mode>=0 else 536.0))
		var base_y := 104.0 if top else 640.0
		c.position=Vector2((704.0-source_width*factor)*0.5+(pos.x-source_x)*factor,base_y+(pos.y-64.0)*factor)
		c.scale=Vector2.ONE*factor

func social_unit(name: String) -> Node3D:
	for unit in support_allies:
		if is_instance_valid(unit) and str(unit.get_meta("title",""))==name:
			return unit
	return null

func social_online_count() -> int:
	var count := 0
	for name in target_friend_names:
		if is_instance_valid(social_unit(name)):
			count += 1
	return count

func social_update(message := ""):
	social_status = message
	save_character_progress()
	refresh_hud_tracker()
	if hud_menu_open() and hud_menu_kind==2:
		draw_hud_menu()
	if not message.is_empty():
		combat_message(message)

func social_friend_request(name: String) -> bool:
	if name.is_empty() or name==character_name or blocked_names.has(name) or target_friend_names.has(name) or outgoing_friends.has(name):
		return false
	if incoming_friends.has(name):
		return social_friend_accept(name)
	outgoing_friends.append(name)
	social_update(tr3("ส่งคำขอแล้ว (จำลอง)","Request sent (simulated)","请求已发送（模拟）"))
	return true

func social_friend_accept(name: String) -> bool:
	if blocked_names.has(name) or not incoming_friends.has(name):
		return false
	incoming_friends.erase(name)
	outgoing_friends.erase(name)
	if not target_friend_names.has(name):
		target_friend_names.append(name)
	social_update()
	return true

func social_block(name: String):
	if name==character_name:
		return
	if not blocked_names.has(name):
		blocked_names.append(name)
	target_friend_names.erase(name)
	incoming_friends.erase(name)
	outgoing_friends.erase(name)
	party_invites.erase(name)
	if follow_player==social_unit(name):
		follow_player=null
	social_selected=""
	social_update()

func social_party_request(name: String) -> bool:
	if name.is_empty() or name==character_name or blocked_names.has(name) or target_party_names.has(name) or party_invites.has(name) or target_party_names.size()>=4:
		return false
	if party_leader!=character_name and not bool(party_options["invite"]):
		return false
	party_invites.append(name)
	social_update(tr3("ส่งคำเชิญ (จำลอง)","Invite sent (simulated)","邀请已发送（模拟）"))
	return true

func social_party_accept(name: String):
	if party_invites.has(name) and target_party_names.size()<4 and not blocked_names.has(name):
		party_invites.erase(name)
		target_party_names.append(name)
		social_update()

func social_button(parent: Node, caption: String, action: Callable, disabled := false) -> Button:
	var b := Button.new()
	b.text=caption
	b.custom_minimum_size.y=42
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.clip_text=true
	b.disabled=disabled
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func social_label(parent: Node, caption: String) -> Label:
	var l := Label.new()
	l.text=caption
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func social_tabs(parent: Node, captions: Array, current: int, change: Callable):
	var row := HBoxContainer.new()
	parent.add_child(row)
	for i in range(captions.size()):
		var b := social_button(row,str(captions[i]),func(): change.call(i))
		if current==i:
			b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))

func social_confirm(title: String, action: Callable):
	var d := ConfirmationDialog.new()
	d.title=title
	d.dialog_text=title
	d.confirmed.connect(func(): action.call(); d.queue_free())
	d.canceled.connect(d.queue_free)
	ui.add_child(d)
	d.popup_centered(Vector2i(400,145))

func consume_named_item(name: String) -> bool:
	for index in bag_items.keys():
		if item_name(bag_items[index])==name and take_item_count(bag_items,int(index),1):
			return true
	return false

func social_travel(name: String, mode: int):
	if in_training_map:
		return
	var unit := social_unit(name)
	if not is_instance_valid(unit) or blocked_names.has(name) or player_dead:
		return
	if mode==2:
		if recent_combat>0.0 or not consume_named_item("Friend warp scroll"):
			return
		player.position=unit.position+Vector3(1,0,0)
		save_character_progress()
	close_hud_menu()
	select_world_target(unit)
	if mode==0:
		follow_player=unit
	elif mode==1:
		pointer_destination=unit.position+Vector3(1,0,0)
		pointer_move_active=true

func social_actions(parent: Node, name: String):
	var unit := social_unit(name)
	var online := is_instance_valid(unit)
	var grid := GridContainer.new()
	grid.columns=3
	parent.add_child(grid)
	social_button(grid,tr3("เพิ่มเพื่อน","Add friend","加好友"),func(): social_friend_request(name),target_friend_names.has(name) or outgoing_friends.has(name))
	social_button(grid,tr3("กระซิบ","Whisper","私聊"),func(): open_target_whisper(name),not online or blocked_names.has(name))
	social_button(grid,tr3("ชวนตี้","Party","组队"),func(): social_party_request(name),not online)
	social_button(grid,tr3("ชวนกิลด์","Guild invite","公会邀请"),func(): social_guild_invite(name),not online or not social_guild_leader())
	social_button(grid,tr3("แลกเปลี่ยน","Trade","交易"),func(): close_hud_menu(); request_trade(unit),not online)
	social_button(grid,tr3("เดินตาม","Follow","跟随"),func(): social_travel(name,0),not online)
	social_button(grid,tr3("วิ่งไปหา","Run to","前往"),func(): social_travel(name,1),not online)
	social_button(grid,tr3("วาร์ป","Warp","传送")+" ("+str(item_total(bag_items,"Friend warp scroll"))+")",func(): social_confirm(tr3("ใช้ใบวาร์ป 1 ชิ้น","Use one warp scroll","使用1张传送券"),func(): social_travel(name,2)),not online or item_total(bag_items,"Friend warp scroll")==0)
	social_button(grid,tr3("ลบเพื่อน","Remove","删除好友"),func(): social_confirm(tr3("ลบเพื่อน ","Remove friend ","删除好友 ")+name,func(): target_friend_names.erase(name); social_update()),not target_friend_names.has(name))
	social_button(grid,tr3("บล็อก","Block","屏蔽"),func(): social_confirm(tr3("บล็อก ","Block ","屏蔽 ")+name,func(): social_block(name)))
	if hud_social_tab==1 and party_leader==character_name and target_party_names.has(name):
		social_button(grid,tr3("เตะออก","Kick","踢出"),func(): social_confirm(tr3("เตะออก ","Kick ","踢出 ")+name,func(): target_party_names.erase(name); social_update()))
		social_button(grid,tr3("โอนหัวหน้า","Transfer leader","转让队长"),func(): social_confirm(tr3("โอนหัวหน้า ","Transfer leader ","转让队长 ")+name,func(): party_leader=name; social_update()))
	if hud_social_tab==2 and social_guild_leader() and local_guild.get("members",{}).has(name):
		social_button(grid,tr3("เตะออก","Kick","踢出"),func(): social_confirm(tr3("เตะออก ","Kick ","踢出 ")+name,func(): local_guild["members"].erase(name); guild_permissions().erase(name); social_update()))
		social_button(grid,tr3("ตำแหน่ง","Role","职位"),func(): local_guild["members"][name]=1+int(local_guild["members"][name])%3; social_update())
		social_button(grid,tr3("โอนหัวหน้า","Transfer leader","转让会长"),func(): social_confirm(tr3("โอนหัวหน้า ","Transfer leader ","转让会长 ")+name,func(): local_guild["members"][character_name]=1; local_guild["members"][name]=0; local_guild["leader"]=name; social_update()))

func social_row(parent: Node, name: String, suffix := ""):
	var online := is_instance_valid(social_unit(name)) or name==character_name
	var b := social_button(parent,name+" · "+(tr3("ออนไลน์ (จำลอง)","Online (simulated)","在线（模拟）") if online else tr3("ออฟไลน์","Offline","离线"))+" "+suffix,func(): social_selected="" if social_selected==name else name; draw_hud_menu(),name==character_name)
	b.add_theme_color_override("font_color",Color("#316a40") if online else Color("#555555"))
	if social_selected==name and name!=character_name:
		social_actions(parent,name)

func draw_social_page():
	var p := hud_menu_content
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	at(p,scroll,Vector2(12,57),Vector2(p.size.x-24,p.size.y-69))
	var list := VBoxContainer.new()
	list.custom_minimum_size.x=p.size.x-48
	list.add_theme_constant_override("separation",6)
	scroll.add_child(list)
	social_tabs(list,[tr3("เพื่อน","Friends","好友"),tr3("ปาร์ตี้","Party","队伍"),tr3("กิลด์","Guild","公会")],hud_social_tab,func(i): hud_social_tab=i; social_selected=""; draw_hud_menu())
	social_label(list,tr3("ทดสอบในเครื่อง · ยังไม่มีเซิร์ฟเวอร์ออนไลน์","Local test · no online server","本地测试 · 暂无在线服务器"))
	if not social_status.is_empty():
		social_label(list,social_status)
	if hud_social_tab==0:
		draw_friend_list(list)
	elif hud_social_tab==1:
		draw_party_list(list)
	else:
		draw_guild_list(list)

func draw_friend_list(list: VBoxContainer):
	social_tabs(list,[tr3("ทั้งหมด","All","全部")+" "+str(target_friend_names.size()),tr3("ออนไลน์","Online","在线")+" "+str(social_online_count()),tr3("ออฟไลน์","Offline","离线"),tr3("คำขอ","Requests","请求")+" "+str(incoming_friends.size()),tr3("บล็อก","Blocked","屏蔽")],friend_filter,func(i): friend_filter=i; social_selected=""; draw_hud_menu())
	if friend_filter==4:
		for name in blocked_names.duplicate():
			var n := str(name)
			social_button(list,n+" · "+tr3("ปลดบล็อก","Unblock","解除屏蔽"),func(): blocked_names.erase(n); social_update())
		return
	if friend_filter==3:
		for name in incoming_friends.duplicate():
			var n := str(name)
			var row := HBoxContainer.new()
			list.add_child(row)
			social_label(row,n)
			social_button(row,tr3("รับ","Accept","接受"),func(): social_friend_accept(n))
			social_button(row,tr3("ปฏิเสธ","Reject","拒绝"),func(): incoming_friends.erase(n); social_update())
		for name in outgoing_friends.duplicate():
			var n := str(name)
			social_label(list,n+" · "+tr3("รอตอบรับ","Pending","待确认"))
			social_button(list,tr3("ยกเลิก","Cancel","取消"),func(): outgoing_friends.erase(n); social_update())
			if gm_test_enabled():
				social_button(list,tr3("จำลองตอบรับ","Simulate accept","模拟接受"),func(): incoming_friends.append(n); social_friend_accept(n))
		if gm_test_enabled():
			social_button(list,tr3("จำลองคำขอเข้า","Simulate incoming","模拟收到请求"),func():
				for unit in support_allies:
					var n := str(unit.get_meta("title"))
					if not target_friend_names.has(n) and not blocked_names.has(n) and not incoming_friends.has(n):
						incoming_friends.append(n)
						break
				social_update())
		return
	var field := LineEdit.new()
	field.placeholder_text=tr3("ชื่อตัวละคร","Character name","角色名")
	field.custom_minimum_size.y=42
	list.add_child(field)
	social_button(list,tr3("ส่งคำขอเป็นเพื่อน","Send friend request","发送好友请求"),func(): social_friend_request(field.text.strip_edges()))
	for name in target_friend_names:
		var online := is_instance_valid(social_unit(name))
		if friend_filter==1 and not online or friend_filter==2 and online:
			continue
		social_row(list,name)
	if target_friend_names.is_empty():
		social_label(list,tr3("ยังไม่มีเพื่อน","No friends yet","暂无好友"))

func draw_party_list(list: VBoxContainer):
	social_tabs(list,[tr3("สมาชิก","Members","成员")+" "+str(target_party_names.size()+1)+"/5",tr3("คำเชิญ","Invites","邀请"),tr3("ตั้งค่า","Settings","设置")],party_filter,func(i): party_filter=i; social_selected=""; draw_hud_menu())
	if party_filter==0:
		social_row(list,character_name,tr3("หัวหน้า","Leader","队长") if party_leader==character_name else "")
		for name in target_party_names:
			var unit := social_unit(name)
			var suffix := tr3("หัวหน้า","Leader","队长") if party_leader==name else ""
			if is_instance_valid(unit):
				suffix+=" HP "+str(roundi(float(unit.get_meta("hp",0))))+" MP "+str(roundi(float(unit.get_meta("mp",0))))
			social_row(list,name,suffix)
		social_label(list,tr3("ครบ 5 คน: EXP +10% / Drop +5% (ยังไม่ใช้จริง)","Full party: EXP +10% / Drop +5% (not yet active)","满5人：经验+10% / 掉落+5%（未启用）"))
		social_button(list,tr3("ออกจากปาร์ตี้","Leave","离队"),func(): social_confirm(tr3("ออกจากปาร์ตี้","Leave party","离队"),func(): target_party_names.clear(); party_invites.clear(); party_leader=character_name; social_update()))
	elif party_filter==1:
		var field := LineEdit.new()
		field.placeholder_text=tr3("ชื่อตัวละคร","Character name","角色名")
		list.add_child(field)
		social_button(list,tr3("ส่งคำเชิญ","Invite","邀请"),func(): social_party_request(field.text.strip_edges()))
		for name in party_invites.duplicate():
			var n := str(name)
			social_label(list,n+" · "+tr3("รอตอบรับ","Pending","待确认"))
			social_button(list,tr3("ยกเลิก","Cancel","取消"),func(): party_invites.erase(n); social_update())
			if gm_test_enabled():
				social_button(list,tr3("จำลองตอบรับ","Simulate accept","模拟接受"),func(): social_party_accept(n))
	else:
		var leader := party_leader==character_name
		for key in ["loot","exp"]:
			social_label(list,tr3("แบ่งไอเทม","Loot","物品分配") if key=="loot" else "EXP")
			var option := OptionButton.new()
			var captions := [tr3("เจ้าของดรอป","Drop owner","掉落归属"),tr3("สุ่ม","Random","随机"),tr3("ผลัดกัน","Round robin","轮流"),tr3("หัวหน้าจัดสรร","Leader assigns","队长分配")] if key=="loot" else [tr3("แบ่ง EXP","Shared EXP","共享经验"),tr3("ส่วนบุคคล","Individual","个人")]
			for n in captions:
				option.add_item(n)
			option.select(int(party_options[key]))
			option.disabled=not leader
			option.item_selected.connect(func(i): party_options[key]=i)
			list.add_child(option)
		for key in ["invite","requests","map"]:
			var check := CheckBox.new()
			check.text={"invite":tr3("สมาชิกเชิญได้","Members can invite","成员可邀请"),"requests":tr3("เปิดรับคำขอ","Allow requests","允许申请"),"map":tr3("แสดงตำแหน่งสมาชิก","Show member positions","显示队友位置")}[key]
			check.button_pressed=bool(party_options[key])
			check.disabled=not leader
			check.toggled.connect(func(on): party_options[key]=on)
			list.add_child(check)
		social_label(list,tr3("กฎแบ่งของ / EXP เป็นตัวเลือกทดสอบ ยังไม่เปลี่ยนกฎดรอป","Loot / EXP settings are prototype only","分配设置仅测试"))
		social_button(list,tr3("ยุบปาร์ตี้","Disband","解散"),func(): social_confirm(tr3("ยุบปาร์ตี้","Disband","解散"),func(): target_party_names.clear(); party_invites.clear(); social_update()),not leader)

func social_guild_leader() -> bool:
	return not character_faction.is_empty() and str(local_guild.get("faction",""))==character_faction and str(local_guild.get("leader",""))==character_name

func social_guild_invite(name: String):
	if not social_guild_leader() or name.is_empty() or blocked_names.has(name) or local_guild.get("members",{}).has(name):
		return
	var invites: Array = local_guild.get("invites",[])
	if not invites.has(name):
		invites.append(name)
	local_guild["invites"]=invites
	social_update()

func social_create_guild(name: String) -> bool:
	var clean := name.strip_edges()
	if character_faction.is_empty() or not local_guild.is_empty() or character_level<GUILD_CREATE_LEVEL or gold<100000 or clean.length()<2 or clean.length()>20:
		return false
	gold-=100000
	var members := {}
	members[character_name]=0
	local_guild={"faction":character_faction,"name":clean,"leader":character_name,"members":members,"notice":"","invites":[],"open":true}
	social_update()
	return true

func draw_guild_list(list: VBoxContainer):
	if character_faction.is_empty() or character_level<FACTION_UNLOCK_LEVEL:
		social_label(list,tr3("เลือกฝ่ายผ่านเควสหลัก Lv.18 ก่อนเข้ากิลด์","Complete Lv.18 faction quest before joining a guild","先完成18级阵营主线再加入公会"))
		return
	if not local_guild.is_empty() and str(local_guild.get("faction",""))!=character_faction:
		social_label(list,tr3("กิลด์เดิมยังไม่กำหนดฝ่ายหรืออยู่ต่างฝ่าย · ไม่สามารถใช้งาน","Legacy guild has no matching faction · access blocked","旧公会阵营未设置或不同 · 禁止访问"))
		return
	if local_guild.is_empty():
		social_label(list,tr3("สร้างกิลด์ Lv.22 / 100,000 Gold (ค่าทดสอบ)","Create guild Lv.22 / 100,000 Gold (test)","创建公会 22级/100000金币（测试）"))
		var field := LineEdit.new()
		field.placeholder_text=tr3("ชื่อกิลด์","Guild name","公会名称")
		field.max_length=20
		list.add_child(field)
		social_button(list,tr3("สร้างกิลด์","Create guild","创建公会"),func(): social_create_guild(field.text),character_level<GUILD_CREATE_LEVEL or gold<100000)
		social_label(list,tr3("ค้นหากิลด์จริงต้องใช้เซิร์ฟเวอร์","Guild search requires server","公会搜索需要服务器"))
		return
	var members: Dictionary=local_guild["members"]
	social_label(list,str(local_guild["name"])+" · Lv."+str(guild_rank())+" · "+str(members.size())+"/"+str(guild_member_cap()))
	social_tabs(list,[tr3("สมาชิก","Members","成员"),tr3("คำขอ","Requests","申请"),tr3("ประกาศ","Notice","公告"),tr3("จัดการ","Manage","管理"),tr3("พัฒนา","Upgrade","升级"),tr3("คลัง","Vault","仓库")],guild_filter,func(i): guild_filter=i; social_selected=""; draw_hud_menu())
	if guild_filter==0:
		for name in members:
			var roles := [tr3("หัวหน้า","Leader","会长"),tr3("รอง","Deputy","副会长"),tr3("เจ้าหน้าที่","Officer","官员"),tr3("สมาชิก","Member","成员")]
			social_row(list,str(name),roles[clampi(int(members[name]),0,3)])
	elif guild_filter==1:
		var field := LineEdit.new()
		field.placeholder_text=tr3("ชื่อผู้เล่น","Player name","玩家名")
		list.add_child(field)
		social_button(list,tr3("เชิญกิลด์","Invite","邀请"),func(): social_guild_invite(field.text.strip_edges()),not social_guild_leader())
		for name in local_guild.get("invites",[]).duplicate():
			var n := str(name)
			social_label(list,n+" · "+tr3("รอตอบรับ","Pending","待确认"))
			social_button(list,tr3("ยกเลิก","Cancel","取消"),func(): local_guild["invites"].erase(n); social_update(),not social_guild_leader())
			if gm_test_enabled():
				social_button(list,tr3("จำลองตอบรับ","Simulate accept","模拟接受"),func():
					if social_guild_leader() and members.size()<guild_member_cap() and not blocked_names.has(n):
						members[n]=3
						local_guild["invites"].erase(n)
						social_update())
	elif guild_filter==2:
		var field := TextEdit.new()
		field.text=str(local_guild.get("notice",""))
		field.custom_minimum_size.y=120
		field.editable=social_guild_leader()
		list.add_child(field)
		social_button(list,tr3("บันทึกประกาศ","Save notice","保存公告"),func(): local_guild["notice"]=field.text.left(500); social_update(),not social_guild_leader())
	elif guild_filter==4:
		draw_guild_upgrade(list)
	elif guild_filter==5:
		draw_guild_vault(list)
	else:
		draw_guild_permissions(list)
		var check := CheckBox.new()
		check.text=tr3("เปิดรับสมาชิก","Recruiting","开放招募")
		check.button_pressed=bool(local_guild.get("open",true))
		check.disabled=not social_guild_leader()
		check.toggled.connect(func(on): local_guild["open"]=on; save_character_progress())
		list.add_child(check)
		social_button(list,tr3("ยุบกิลด์","Disband","解散公会"),func(): social_confirm(tr3("ยุบกิลด์","Disband guild","解散公会"),func(): local_guild.clear(); social_update()),not social_guild_leader())
		social_button(list,tr3("ออกจากกิลด์","Leave","退出公会"),func(): social_confirm(tr3("ออกจากกิลด์","Leave guild","退出公会"),func(): local_guild.clear(); social_update()),social_guild_leader())

func city_names() -> Array:
	return [tr3("ร้านอุปกรณ์","Equipment","装备店"),tr3("ร้านอุปกรณ์","Equipment","装备店"),tr3("ร้านยาและไอเทม","Potions & items","药品道具"),tr3("ร้านยาและไอเทม","Potions & items","药品道具"),tr3("คลัง","Storage","仓库"),tr3("ตลาดโลก","Market","市场"),tr3("ร้านอุปกรณ์","Equipment","装备店"),tr3("ร้านสัตว์","Pets","宠物店"),tr3("ร้านยาและไอเทม","Potions & items","药品道具"),tr3("ช่างตีบวก","Blacksmith","强化工匠"),tr3("ช่างคราฟต์","Crafting NPC","制作工匠")]

func shop_group(id: int) -> int:
	if id in [0,1,6]:
		return 0
	if id in [2,3,8]:
		return 2
	return id

func spawn_city_shops():
	for id in CITY_NPCS:
		var unit := Node3D.new()
		world.add_child(unit)
		unit.position=CITY_POS[id]
		mesh(unit,Vector3(1.1,1.6,0.8),Vector3(0,0.8,0),Color.from_hsv(float(id)/6.0,0.45,0.8))
		mesh(unit,Vector3(0.65,0.65,0.65),Vector3(0,1.9,0),Color("#cbb39a"),true)
		var l := Label3D.new()
		l.text=str(city_names()[id])
		l.position=Vector3(0,2.6,0)
		l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		l.font_size=32
		unit.add_child(l)

func pick_city_shop(pos: Vector2) -> int:
	if is_instance_valid(main_city_ground):
		return -1
	if in_training_map or not is_instance_valid(camera):
		return -1
	var best := 42.0
	var found := -1
	for id in CITY_NPCS:
		var center: Vector3 = CITY_POS[id]+Vector3(0,1.3,0)
		if camera.is_position_behind(center):
			continue
		var d := camera.unproject_position(center).distance_to(pos)
		if d<best:
			best=d
			found=id
	return found

func near_city_shop(id: int) -> bool:
	return active and not in_training_map and is_instance_valid(player) and id>=0 and id<CITY_POS.size() and player.position.distance_to(CITY_POS[id])<=3.0

func can_open_storage() -> bool:
	return active and not player_dead and not trade_active and recent_combat<=0.0 and (has_vip() or storage_remote or near_city_shop(4))

func open_city_picker(id := -1, from_bag := false):
	if not active or player_dead or trade_active or trade_request_seconds>0.0:
		return
	set_hud_menu_expanded(false)
	cancel_revive()
	cancel_pointer_move()
	move_axis=Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	move_id=-1
	touches.clear()
	target_touch_start.clear()
	mouse_world_pending=false
	mouse_orbit_active=false
	bag.hide()
	shop_mode=-1
	shop_session=0
	shop_cash=false
	storage_remote=false
	city_prompt_from_bag=from_bag
	city_choice=-1
	if has_vip() and id<0 and shop_base_access():
		open_combined_shop(1)
		return
	hud_menu_kind=0
	hud_menu_panel.show()
	if id>=0:
		request_city_service(id)
	else:
		draw_hud_menu()

func request_city_service(id: int):
	if not active or player_dead or trade_active or id<0 or id>=CITY_POS.size():
		return
	if id==5 and character_level<10:
		combat_message(tr3("ตลาดโลกเปิด Lv.10","Market unlocks Lv.10","10级开放市场"))
		return
	if shop_base_access():
		if id==4 and can_open_storage():
			open_city_service(4)
			return
		if id==5 and has_vip():
			open_city_service(5)
			return
		if near_city_shop(id):
			open_city_service(id)
			return
		if has_vip() and SHOP_IDS.has(id):
			if open_combined_shop(1):
				shop_switch_category(id)
			return
	city_choice=id
	draw_hud_menu()

func cancel_city_prompt():
	if city_prompt_from_bag:
		city_prompt_from_bag=false
		city_choice=-1
		close_hud_menu()
		bag_tab=0
		bag.show()
		draw_bag()
	else:
		city_choice=-1
		draw_hud_menu()

func draw_city_picker(p: Control):
	if city_choice>=0:
		draw_city_travel_prompt(p,city_choice)
		return
	var names := city_names()
	label_at(p,tr3("เลือกร้านค้าที่ต้องการไป","Choose a merchant","选择要前往的商店"),Vector2(16,54),Vector2(688,30))
	for i in range(CITY_NPCS.size()):
		var id := int(CITY_NPCS[i])
		fixed_button(p,str(names[id]),Vector2(16+(i%3)*230,88+floori(float(i)/3)*48),Vector2(224,44),func(): request_city_service(id))
	fixed_button(p,tr3("ใบเปิดร้าน","Shop access scroll","商店开启券")+" ("+str(item_total(bag_items,SHOP_PASS))+")",Vector2(16,242),Vector2(336,44),func(): open_combined_shop(2)).disabled=not shop_base_access() or item_total(bag_items,SHOP_PASS)<1
	fixed_button(p,tr3("ร้าน Cash","Cash shop","现金商店"),Vector2(360,242),Vector2(336,44),func(): open_combined_shop(3)).disabled=not shop_base_access()
	fixed_button(p,tr3("จัดการสัตว์และ VIP","Pets / VIP management","宠物与VIP管理"),Vector2(16,294),Vector2(336,44),func(): open_hud_menu(7))
	if has_vip():
		fixed_button(p,tr3("ร้านรวม VIP","VIP combined shop","VIP综合商店"),Vector2(360,294),Vector2(336,44),func(): open_combined_shop(1)).disabled=not shop_base_access()
	if gm_test_enabled():
		fixed_button(p,"GM VIP / scrolls",Vector2(360,346),Vector2(336,42),func():
			vip_test=not vip_test
			if vip_test:
				for item in [CITY_WARP,SHOP_PASS,STORAGE_PASS]:
					add_item_count(bag_items,item,5)
			if vip_test and shop_base_access():
				open_combined_shop(1)
			else:
				draw_hud_menu())

func draw_city_travel_prompt(p: Control, id: int):
	var banner := Panel.new()
	banner.add_theme_stylebox_override("panel",flat(Color("#a7453c")))
	at(p,banner,Vector2(16,58),Vector2(688,48))
	var title := label_at(banner,tr3("เดินทางไปยัง ","Travel to ","前往 ")+str(city_names()[id]),Vector2(8,0),Vector2(672,48))
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color.WHITE)
	title.add_theme_font_size_override("font_size",22)
	var hint := tr3("วิ่งฟรีผ่านจุดเชื่อมเมืองก่อนถึง NPC","Run via the town portal, then to NPC","免费经城镇传送门前往NPC") if in_training_map else tr3("คุณต้องการวิ่งหรือวาร์ปไปหา NPC?","Run or warp to this NPC?","跑步还是传送至NPC？")
	if recent_combat>0.0:
		hint=tr3("กำลังต่อสู้: วิ่งได้ แต่ต้องพ้นต่อสู้ก่อนวาร์ปหรือเปิดบริการ","In combat: run only; wait to warp or open services","战斗中：可跑步，脱战后可传送或使用服务")
	var desc := label_at(p,hint,Vector2(16,112),Vector2(688,42))
	desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	desc.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	fixed_button(p,tr3("วิ่งไปหาอัตโนมัติ (ฟรี)","Auto run (free)","自动跑步（免费）"),Vector2(16,160),Vector2(688,52),func(): city_travel(id,false))
	fixed_button(p,tr3("วาร์ปไปหา · ใช้ 1 ใบ","Warp · use 1 scroll","传送 · 使用1张券")+" ("+str(item_total(bag_items,CITY_WARP))+")",Vector2(16,218),Vector2(688,52),func(): city_travel(id,true)).disabled=not shop_base_access() or item_total(bag_items,CITY_WARP)<1
	if id==4:
		fixed_button(p,tr3("เปิดคลังทันที · ใช้ 1 ใบ","Open storage · use 1 scroll","开启仓库 · 使用1张券")+" ("+str(item_total(bag_items,STORAGE_PASS))+")",Vector2(16,276),Vector2(688,52),func(): use_storage_access()).disabled=not shop_base_access() or item_total(bag_items,STORAGE_PASS)<1
	elif SHOP_IDS.has(id):
		fixed_button(p,tr3("เปิดร้านรวมทันที · ใช้ 1 ใบ","Open combined shop · use 1 scroll","开启综合商店 · 使用1张券")+" ("+str(item_total(bag_items,SHOP_PASS))+")",Vector2(16,276),Vector2(688,52),func():
			if open_combined_shop(2):
				shop_switch_category(id)).disabled=not shop_base_access() or item_total(bag_items,SHOP_PASS)<1
	fixed_button(p,tr3("ยกเลิก","Cancel","取消"),Vector2(16,336),Vector2(688,44),cancel_city_prompt)

func use_storage_access() -> bool:
	if not shop_base_access():
		return false
	if can_open_storage():
		open_city_service(4)
		return true
	if not consume_named_item(STORAGE_PASS):
		return false
	storage_remote=true
	save_character_progress()
	open_city_service(4)
	return true

func city_travel(id: int, warp: bool):
	if is_instance_valid(main_city_ground):
		combat_message(tr3("เมืองหลักยังไม่วางร้านค้า","Main city locked ground: shops not placed","主城地形已锁定：商店未放置"))
		return
	if not active or id<0 or id>=CITY_POS.size() or player_dead or trade_active or trade_request_seconds>0.0:
		return
	if id==5 and character_level<10:
		combat_message(tr3("ตลาดโลกเปิด Lv.10","Market unlocks Lv.10","10级开放市场"))
		return
	if near_city_shop(id) and shop_base_access():
		open_city_service(id)
		return
	if warp:
		if not shop_base_access() or item_total(bag_items,CITY_WARP)<1 or motion_duration>0.0 or revive_remaining>0.0:
			return
		if in_training_map and not switch_training_map(false):
			return
		if not consume_named_item(CITY_WARP):
			return
		player.position=CITY_POS[id]+Vector3(0,0,1.5)
		save_character_progress()
		open_city_service(id)
		return
	close_hud_menu()
	bag.hide()
	follow_player=null
	cancel_pointer_move()
	city_destination=id
	city_route_portal=in_training_map
	pointer_destination=TRAINING_CITY_PORTAL if city_route_portal else CITY_POS[id]
	pointer_move_active=true
	combat_message(tr3("กำลังเดินทางไป ","Travelling to ","正在前往 ")+str(city_names()[id]))

func advance_city_route() -> bool:
	if city_destination<0:
		return false
	var id := city_destination
	if city_route_portal:
		if not in_training_map:
			cancel_pointer_move()
			return true
		if player.position.distance_to(TRAINING_CITY_PORTAL)>1.5:
			return false
		if not shop_base_access() or motion_duration>0.0 or revive_remaining>0.0:
			pointer_move_active=true
			return true
		if switch_training_map(false):
			city_destination=id
			city_route_portal=false
			pointer_destination=CITY_POS[id]
			pointer_move_active=true
		return true
	if in_training_map:
		cancel_pointer_move()
		return true
	if player.position.distance_to(CITY_POS[id])>2.0:
		return false
	if not shop_base_access():
		pointer_move_active=true
		return true
	cancel_pointer_move()
	open_city_service(id)
	return true

func shop_base_access() -> bool:
	return active and not player_dead and not trade_active and recent_combat<=0.0

func shop_reset_filter():
	shop_sub=0
	shop_job=0
	shop_part=0
	shop_catalog_page=0
	shop_selected=-1
	shop_search=""

func open_combined_shop(mode: int) -> bool:
	if not shop_base_access() or mode<1 or mode>3:
		return false
	if mode==1 and not has_vip():
		return false
	if mode==2 and not consume_named_item(SHOP_PASS):
		return false
	close_hud_menu()
	cancel_pointer_move()
	shop_session=mode
	storage_remote=false
	city_prompt_from_bag=false
	shop_cash=mode==3
	shop_mode=3 if shop_cash else 0
	bag_tab=0
	selected=-1
	shop_reset_filter()
	bag.show()
	save_character_progress()
	draw_bag()
	return true

func open_city_service(id: int):
	if not shop_base_access() or id<0 or id>=CITY_POS.size() or (not near_city_shop(id) and not (id==4 and can_open_storage()) and not (id==5 and has_vip())):
		return
	if id==4 and not can_open_storage():
		return
	if id==5 and character_level<10:
		combat_message(tr3("ตลาดโลกเปิด Lv.10","Market unlocks Lv.10","10级开放市场"))
		return
	close_hud_menu()
	cancel_pointer_move()
	shop_session=0
	shop_cash=false
	city_prompt_from_bag=false
	if id!=4:
		storage_remote=false
	shop_mode=-1 if id==4 else id
	if id in [2,3] and int(hunt_data.get("tutorial",0))==1:
		hunt_data["visited"]=true
		save_character_progress()
	forge_mode=0
	forge_primary=-1
	forge_secondary=-1
	forge_protect=false
	forge_luck=false
	forge_notice=""
	shop_reset_filter()
	bag_tab=1 if id==4 else 0
	selected=-1
	page=clampi(page,0,9)
	bag.show()
	draw_bag()

func city_access() -> bool:
	if not shop_base_access() or shop_mode<0 or (shop_session!=0 and not bag.visible):
		return false
	if shop_session==1:
		return has_vip() and SHOP_IDS.has(shop_mode)
	if shop_session==2:
		return SHOP_IDS.has(shop_mode)
	if shop_session==3:
		return shop_cash and CASH_CATEGORIES.has(shop_mode)
	return not shop_cash and (near_city_shop(shop_mode) or (shop_mode==5 and has_vip()))

func city_stock(id: int) -> Array:
	var out: Array=[]
	if id==0:
		for item in TEST_WEAPONS:
			out.append([item,500])
			for i in range(1,RELEASE_WEAPON_TIERS):
				var lv:int=WEAPON_TIER_LEVELS[i]
				out.append([normal_weapon_name(item,lv),lv*100])
	elif id==1:
		for job in range(1,5):
			for tier in range(1,5):
				for part in ARMOR_PARTS:
					if armory_available(job,gender,str(part),tier):
						var level := int(ARMOR_LEVELS[tier-1])
						out.append([normal_armor_name(job,level,str(part)),normal_armor_price(level)])
	elif id==2:
		out.append(["HP potion",20])
		out.append(["MP potion",20])
		out.append_array(city_stock(3))
		for row in POTION_STOCK:
			out.append([str(row[0]),int(row[1])])
		for i in range(3):
			out.append([FORGE_TYPES[i]+" stone",[2000,1300,1500][i]])
			out.append([FORGE_TYPES[i]+" protection",[10000,5000,7500][i]])
		out.append(["Robot boost 1h",15000])
		out.append(["EXP x2 30m",5000])
	elif id==6:
		for lv in range(10,OPEN_LEVEL_CAP+1,10):
			for part in ACCESSORY_PARTS:
				out.append(["Normal Lv."+str(lv)+" "+str(part),lv*100])
	elif id==3:
		out.append([HUNT_SCROLL,5000])
		out.append([SKILL_EXP_ITEM,SKILL_EXP_ITEM_PRICE])
		for i in range(SKILL_SCROLLS.size()):
			out.append([SKILL_SCROLLS[i],SKILL_SCROLL_PRICES[i]])
		for item in [CITY_WARP,"Friend warp scroll",STORAGE_PASS,SHOP_PASS]:
			out.append([item,500])
		out.append([REVIVE_SCROLL,1000])
		if character_job>0 and character_level>=CORE_REQUIRED_LEVEL:
			for tier in [1,3,5]:
				out.append([core_item_name(character_job,tier),int(CORE_PRICES[tier])])
	elif id==7:
		out.append(["Mutant capsule",10000])
	return out

func city_buy(item: String, price: int, amount: int) -> bool:
	if not city_access() or shop_cash or amount<1 or price<1 or gold<price*amount:
		return false
	var valid := false
	for row in city_stock(shop_mode):
		if str(row[0])==item and int(row[1])==price:
			valid=true
			break
	if not valid or (not item_stackable(item) and amount!=1):
		return false
	if not add_item_count(bag_items,item,amount):
		return false
	gold-=price*amount
	save_character_progress()
	draw_bag()
	return true

func city_sell(index: int, amount: int) -> bool:
	if not city_access() or shop_cash or shop_mode in [5,BLACKSMITH,CRAFTER] or not bag_items.has(index) or item_bound(bag_items[index]) or amount<1:
		return false
	var price := 1
	for row in city_stock(shop_mode):
		if item_name(bag_items[index])==str(row[0]):
			price=maxi(1,floori(float(row[1])/4.0))
	if not take_item_count(bag_items,index,amount):
		return false
	gold+=price*amount
	save_character_progress()
	draw_bag()
	return true

func quantity_popup(title: String, maximum: int, action: Callable):
	if maximum<1:
		return
	var d := ConfirmationDialog.new()
	d.title=title
	var qty := SpinBox.new()
	qty.min_value=1
	qty.max_value=maximum
	qty.value=1
	d.add_child(qty)
	d.confirmed.connect(func(): action.call(int(qty.value)); d.queue_free())
	d.canceled.connect(d.queue_free)
	ui.add_child(d)
	d.popup_centered(Vector2i(400,150))

func market_expire():
	var changed := false
	for i in range(market_listings.size()-1,-1,-1):
		var row: Dictionary=market_listings[i]
		if int(row["expires"])<=int(Time.get_unix_time_from_system()):
			market_receipts.append({"item":row["item"],"gold":0})
			market_listings.remove_at(i)
			market_history.append("Expired: "+item_name(row["item"]))
			changed=true
	if changed:
		save_character_progress()

func market_list_item(index: int, amount: int, price: int, hours: int) -> bool:
	if shop_mode!=5 or not city_access() or character_level<10 or not bag_items.has(index) or item_bound(bag_items[index]) or amount<1 or amount>item_count(bag_items[index]) or price<1 or price>1000000000 or not [24,48,72].has(hours) or market_listings.size()>=10:
		return false
	var entry: Variant=item_with_count(bag_items[index],amount)
	if not take_item_count(bag_items,index,amount):
		return false
	market_listings.append({"item":entry,"price":price,"expires":int(Time.get_unix_time_from_system())+hours*3600})
	market_history.append("Listed: "+item_name(entry)+" ×"+str(amount))
	selected=-1
	save_character_progress()
	draw_bag()
	return true

func market_cancel(index: int):
	if shop_mode!=5 or not city_access() or index<0 or index>=market_listings.size():
		return
	market_receipts.append({"item":market_listings[index]["item"],"gold":0})
	market_history.append("Cancelled: "+item_name(market_listings[index]["item"]))
	market_listings.remove_at(index)
	save_character_progress()
	draw_bag()

func market_simulate_sale(index: int):
	if not gm_test_enabled() or not city_access() or shop_mode!=5 or index<0 or index>=market_listings.size():
		return
	var row: Dictionary=market_listings[index]
	var total := int(row["price"])*item_count(row["item"])
	var net := total-floori(total*0.05)
	market_receipts.append({"item":"","gold":net})
	market_history.append("Test sale: "+item_name(row["item"])+" +"+str(net)+" G")
	market_listings.remove_at(index)
	save_character_progress()
	draw_bag()

func market_claim(index: int):
	if shop_mode!=5 or not city_access() or index<0 or index>=market_receipts.size():
		return
	var row: Dictionary=market_receipts[index]
	if not item_name(row["item"]).is_empty() and not add_item_count(bag_items,row["item"],item_count(row["item"])):
		combat_message(tr3("กระเป๋าเต็ม","Bag full","背包已满"))
		return
	gold+=int(row["gold"])
	market_receipts.remove_at(index)
	save_character_progress()
	draw_bag()

func draw_city_service():
	var p := bag_content
	var title := str(city_names()[shop_mode]) if shop_session==0 else tr3("ร้านค้ารวม VIP / ใบเปิดร้าน","Combined shop","综合商店") if shop_session!=3 else tr3("ร้าน Cash","Cash shop","现金商店")
	label_at(p,title,Vector2(12,8),Vector2(460,45))
	if shop_session==1 and has_vip():
		fixed_button(p,tr3("คลัง","Storage","仓库"),Vector2(478,14),Vector2(170,40),func(): open_city_service(4))
		fixed_button(p,tr3("ตลาดโลก","Market","市场"),Vector2(658,14),Vector2(180,40),func(): open_city_service(5)).disabled=character_level<10
		fixed_button(p,tr3("ช่างตีบวก","Blacksmith","强化工匠"),Vector2(320,14),Vector2(150,40),func(): open_city_picker(BLACKSMITH))
	for i in range(3):
		fixed_button(p,["TH","EN","CN"][i],Vector2(895+i*65,14),Vector2(58,40),func(): change_lang(i))
	var close := fixed_button(p,"X",Vector2(1102,14),Vector2(70,40),toggle_bag)
	close.add_theme_stylebox_override("normal",flat(Color("#b94141")))
	close.add_theme_color_override("font_color",Color.WHITE)
	for side in range(2):
		var panel := Panel.new()
		panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
		panel.add_theme_stylebox_override("panel",flat(Color(0.99,0.97,0.91,0.65)))
		at(p,panel,Vector2(side*596,64),Vector2(596,576))
	label_at(p,tr3("กระเป๋าของฉัน","My bag","我的背包")+"  "+str(bag_items.size())+"/400",Vector2(608,76),Vector2(570,32))
	for i in range(40):
		var idx := page*40+i
		var entry: Variant=bag_items.get(idx,"")
		inventory_slot(p,item_name(entry),Vector2(615+(i%8)*68,116+floori(float(i)/8)*68),selected==idx,func(): selected=idx; market_qty=1; draw_bag(),item_count(entry) if item_stackable(entry) else 0)
	fixed_button(p,"‹",Vector2(615,468),Vector2(65,40),func(): page=maxi(0,page-1); selected=-1; draw_bag())
	label_at(p,str(page+1)+"/10",Vector2(710,468),Vector2(160,40))
	fixed_button(p,"›",Vector2(900,468),Vector2(65,40),func(): page=mini(9,page+1); selected=-1; draw_bag())
	label_at(p,item_display_name(item_name(bag_items.get(selected,""))),Vector2(615,515),Vector2(560,36))
	fixed_button(p,tr3("จัดเรียง","Sort","整理"),Vector2(615,554),Vector2(200,44),sort_bag)
	var act := fixed_button(p,tr3("วางขาย","List item","上架") if shop_mode==5 else tr3("ขายให้ร้าน","Sell to NPC","出售给商店"),Vector2(830,554),Vector2(340,44),func():
		if shop_mode==5:
			market_tab=1
			draw_bag()
		elif bag_items.has(selected):
			var idx := selected
			quantity_popup(tr3("ขายให้ NPC","Sell to NPC","出售给NPC"),item_count(bag_items[idx]),func(q): city_sell(idx,q)))
	act.disabled=shop_cash or not city_access() or not bag_items.has(selected) or item_bound(bag_items.get(selected,""))
	if shop_cash:
		act.text=tr3("ไม่รับขายสินค้า","No item selling","不回收商品")
	label_at(p,"G: "+str(gold)+" | Cash: "+str(test_cash),Vector2(615,604),Vector2(560,30))
	if shop_mode==CRAFTER:
		act.disabled=true
		act.text="เลือกชุดในกระเป๋า"
		draw_phase_crafter(p)
		return
	if shop_mode==BLACKSMITH:
		act.disabled=true
		act.text=tr3("เลือกวัตถุดิบด้านขวา","Select materials on right","选择右侧材料")
		draw_forge(p)
		return
	if shop_mode!=5:
		draw_shop_catalog(p)
		return
	var list := VBoxContainer.new()
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	at(p,scroll,Vector2(10,76),Vector2(576,550))
	list.custom_minimum_size.x=550
	scroll.add_child(list)
	draw_world_market(list)

func draw_world_market(list: VBoxContainer):
	market_expire()
	social_tabs(list,[tr3("ซื้อ","Buy","购买"),tr3("วางขาย","List","上架"),tr3("กำลังขาย","Active","出售中"),tr3("รับของ","Items","领取物品"),tr3("รับเงิน","Gold","领取金币"),tr3("ประวัติ","History","记录")],market_tab,func(id): market_tab=id; draw_bag())
	if market_tab==0:
		var field := LineEdit.new()
		field.placeholder_text=tr3("ค้นหาไอเทม","Search items","搜索物品")
		list.add_child(field)
		social_label(list,tr3("ยังไม่มีตลาดออนไลน์ · ต้องมีเซิร์ฟเวอร์กลาง","No online listings · server required","暂无在线商品 · 需要服务器"))
		if gm_test_enabled():
			social_button(list,tr3("ซื้อจำลอง ยา HP 10 ชิ้น · 100 G","Test buy HP potion ×10 · 100 G","模拟购买HP药水×10 · 100金币"),func():
				if city_access() and gold>=100:
					gold-=100
					market_receipts.append({"item":item_with_count("HP potion",10),"gold":0})
					market_history.append("TEST BUY HP potion ×10 -100 G")
					save_character_progress()
					draw_bag(),gold<100)
	elif market_tab==1:
		social_label(list,item_display_name(item_name(bag_items.get(selected,""))) if bag_items.has(selected) else tr3("เลือกไอเทมจากกระเป๋า","Select inventory item","从背包选择物品"))
		var qty := SpinBox.new()
		qty.min_value=1
		qty.max_value=maxi(1,item_count(bag_items.get(selected,"")))
		qty.value=clampi(market_qty,1,int(qty.max_value))
		qty.value_changed.connect(func(v): market_qty=int(v))
		list.add_child(qty)
		social_label(list,tr3("ราคาต่อชิ้น (Gold)","Price per item (Gold)","单价（金币）"))
		var price := SpinBox.new()
		price.min_value=1
		price.max_value=1000000000
		price.value=market_price
		price.value_changed.connect(func(v): market_price=int(v))
		list.add_child(price)
		var duration := OptionButton.new()
		for h in [24,48,72]:
			duration.add_item(str(h)+" h",h)
		duration.select([24,48,72].find(market_hours))
		duration.item_selected.connect(func(i): market_hours=duration.get_item_id(i))
		list.add_child(duration)
		social_label(list,tr3("ภาษีขายสำเร็จ 5% · 10 รายการสูงสุด","5% sale tax · 10 listings max","成交税5% · 最多10项"))
		var net := social_label(list,"")
		var update_net := func(): net.text=str(int(qty.value)*int(price.value))+" G → "+str(int(qty.value)*int(price.value)-floori(qty.value*price.value*0.05))+" G"
		qty.value_changed.connect(func(_v): update_net.call())
		price.value_changed.connect(func(_v): update_net.call())
		update_net.call()
		social_button(list,tr3("ยืนยันวางขาย","Confirm listing","确认上架"),func(): market_list_item(selected,int(qty.value),int(price.value),market_hours),not bag_items.has(selected) or item_bound(bag_items.get(selected,"")) or market_listings.size()>=10)
	elif market_tab==2:
		social_label(list,str(market_listings.size())+"/10")
		for i in range(market_listings.size()):
			var row: Dictionary=market_listings[i]
			social_label(list,item_name(row["item"])+" ×"+str(item_count(row["item"]))+" · "+str(row["price"])+" G · "+str(ceili(maxf(0.0,float(row["expires"])-Time.get_unix_time_from_system())/3600.0))+" h")
			social_button(list,tr3("ยกเลิกขาย","Cancel listing","取消上架"),func(): market_cancel(i))
			if gm_test_enabled():
				social_button(list,tr3("จำลองขายสำเร็จ","Simulate sale","模拟成交"),func(): market_simulate_sale(i))
	elif market_tab==3 or market_tab==4:
		for i in range(market_receipts.size()):
			var row: Dictionary=market_receipts[i]
			var is_gold := int(row["gold"])>0
			if is_gold!=(market_tab==4):
				continue
			social_label(list,str(row["gold"])+" G" if is_gold else item_name(row["item"])+" ×"+str(item_count(row["item"])))
			social_button(list,tr3("รับ","Claim","领取"),func(): market_claim(i))
	else:
		for row in market_history:
			social_label(list,str(row))

# Settings pages and device-only persistence.
func load_device_settings():
	var cfg := ConfigFile.new()
	if cfg.load(DEVICE_SETTINGS_PATH)!=OK:
		return
	var values: Variant=cfg.get_value("device","options",{})
	if values is Dictionary:
		for key in device_settings:
			if values.has(key):
				device_settings[key]=values[key]
	for key in ["master","effects","music"]:
		device_settings[key]=clampi(int(device_settings[key]),0,100)
	device_settings["quality"]=clampi(int(device_settings["quality"]),0,2)
	var layouts: Variant=cfg.get_value("hud","layouts",{})
	if layouts is Dictionary:
		for orientation in ["landscape","portrait"]:
			var value: Variant=layouts.get(orientation,{})
			if value is Dictionary:
				hud_custom[orientation]=value.duplicate(true)

func save_device_settings() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("device","options",device_settings)
	cfg.set_value("hud","layouts",hud_custom)
	return cfg.save(DEVICE_SETTINGS_PATH)==OK

func settings_scroll(parent: Control, origin: Vector2, extent: Vector2) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	at(parent,scroll,origin,extent)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x=extent.x-24
	list.add_theme_constant_override("separation",9)
	scroll.add_child(list)
	return list

func settings_toggle(parent: Node, caption: String, value: bool, action: Callable):
	var check := CheckBox.new()
	check.text=caption
	check.button_pressed=value
	check.custom_minimum_size.y=42
	check.add_theme_color_override("font_color",Color("#292923"))
	check.toggled.connect(action)
	parent.add_child(check)

func settings_volume(parent: Node, key: String, caption: String):
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := social_label(row,caption)
	l.custom_minimum_size.x=155
	var slider := HSlider.new()
	slider.min_value=0
	slider.max_value=100
	slider.step=1
	slider.value=float(device_settings[key])
	slider.custom_minimum_size.y=36
	slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(slider)
	var value := social_label(row,str(int(slider.value))+"%")
	value.custom_minimum_size.x=65
	slider.value_changed.connect(func(v):
		device_settings[key]=int(v)
		value.text=str(int(v))+"%"
		apply_game_audio()
		save_device_settings())
	settings_toggle(parent,tr3("เปิด ","Enable ","启用 ")+caption,bool(device_settings[key+"_on"]),func(on):
		device_settings[key+"_on"]=on
		apply_game_audio()
		save_device_settings())

func draw_device_settings():
	var p := hud_menu_content
	var list := settings_scroll(p,Vector2(12,57),Vector2(p.size.x-24,p.size.y-69))
	social_tabs(list,[tr3("จัดปุ่ม","HUD","按键"),tr3("เสียง","Audio","声音"),tr3("การแสดงผล","Graphics","画质"),tr3("บัญชี","Account","账户"),tr3("ทั่วไป","General","通用")],settings_tab,func(i): settings_tab=i; draw_hud_menu())
	match settings_tab:
		0:
			social_label(list,tr3("ลากด้วยนิ้วเดียว · จีบสองนิ้วเพื่อย่อ · ถ่างเพื่อขยาย","Drag with one finger · pinch two fingers to resize","单指拖动 · 双指缩放"))
			social_label(list,tr3("แยกบันทึกแนวนอนและแนวตั้ง · ไม่กระทบตัวละคร","Separate landscape/portrait layouts · device-only","横屏竖屏分别保存 · 仅设备设置"))
			social_button(list,tr3("เริ่มจัดปุ่ม Gameplay","Edit gameplay HUD","编辑游戏按键"),begin_hud_editor)
			social_button(list,tr3("คืนค่าเริ่มต้นแนวนี้","Reset current orientation","重置当前方向"),func(): reset_hud_orientation(); draw_hud_menu())
			social_button(list,tr3("คืนค่าเริ่มต้นทั้งสองแนว","Reset both orientations","重置所有方向"),func(): social_confirm(tr3("คืนค่าปุ่มทั้งหมด","Reset all HUD layouts","重置全部按键"),func(): hud_custom={"landscape":{},"portrait":{}}; save_device_settings(); apply_gameplay_layout(responsive_size)))
		1:
			settings_volume(list,"master",tr3("เสียงทั้งหมด","Master","总音量"))
			settings_volume(list,"effects",tr3("เอฟเฟกต์เสียง","Sound effects","音效"))
			settings_volume(list,"music",tr3("ดนตรี","Music","音乐"))
			social_button(list,tr3("ทดสอบเสียงเอฟเฟกต์","Test sound effect","试听音效"),play_game_effect)
			social_label(list,tr3("เสียงและดนตรีเป็นเสียงสังเคราะห์ชั่วคราว","Temporary synthesized audio","临时合成音频"))
		2:
			var labels := [tr3("ต่ำสุด","Low","低"),tr3("กลาง","Medium","中"),tr3("สูงสุด","High","高")]
			social_tabs(list,labels,int(device_settings["quality"]),func(i): device_settings["quality"]=i; apply_device_graphics(); save_device_settings(); draw_hud_menu())
			social_label(list,[tr3("30 FPS เป้าหมาย · 65% ความละเอียด 3D · ไม่ใช้เงา","30 FPS target · 65% 3D scale · shadows off","目标30帧 · 65%三维分辨率 · 无阴影"),tr3("45 FPS เป้าหมาย · 85% ความละเอียด 3D · ไม่ใช้เงา","45 FPS target · 85% 3D scale · shadows off","目标45帧 · 85%三维分辨率 · 无阴影"),tr3("60 FPS เป้าหมาย · 100% ความละเอียด 3D · เงา","60 FPS target · 100% 3D scale · shadows","目标60帧 · 100%三维分辨率 · 阴影")][int(device_settings["quality"])])
			settings_toggle(list,tr3("แสดงตัวละครผู้เล่นอื่น","Show other player models","显示其他玩家"),bool(device_settings["players"]),func(on): device_settings["players"]=on; apply_device_graphics(); save_device_settings())
			settings_toggle(list,tr3("แสดงเอฟเฟกต์สกิล","Show skill effects","显示技能特效"),bool(device_settings["visual_fx"]),func(on): device_settings["visual_fx"]=on; save_device_settings())
			social_label(list,tr3("วงเตือนโจมตีของมอนสเตอร์ยังแสดงเสมอ · FPS จริงขึ้นกับเครื่อง","Enemy attack warnings stay visible · actual FPS depends on device","怪物攻击预警始终显示 · 实际帧率取决于设备"))
		3:
			social_label(list,tr3("บัญชีปัจจุบัน: ","Current account: ","当前账户：")+current_account)
			social_label(list,character_name+" · Lv."+str(character_level))
			social_button(list,tr3("กลับหน้าเลือกตัวละคร","Character selection","返回角色选择"),func(): confirm_leave_game(false))
			social_button(list,tr3("เปลี่ยนบัญชี / ออกจากระบบ","Switch account / log out","切换账户 / 退出"),func(): confirm_leave_game(true))
			social_label(list,tr3("บันทึกความคืบหน้าก่อนออก · GM ไม่บันทึกตัวละคร","Save progress before leaving · GM character is unsaved","退出前保存进度 · GM角色不保存"))
		_:
			social_tabs(list,["ไทย","English","中文"],bag_lang,func(i): change_lang(i))
			settings_toggle(list,tr3("ใช้ใบชุบอัตโนมัติ","Auto-use revive scroll","自动使用复活券"),auto_revive_scroll,set_auto_revive_scroll)
			social_label(list,tr3("กล้อง: จีบ/ถ่างสองนิ้ว หรือใช้ล้อเมาส์","Camera: pinch two fingers or mouse wheel","镜头：双指缩放或鼠标滚轮"))

func confirm_leave_game(switch_account: bool):
	if player_dead or trade_active or recent_combat>0.0:
		social_confirm(tr3("ออกจากเกมได้เมื่อพ้นการต่อสู้","Leave only when out of combat","脱战后才能退出"),func(): pass)
		return
	social_confirm(tr3("บันทึกแล้วออกจากตัวละครหรือไม่","Save and leave character?","保存并离开角色？"),func(): leave_game(switch_account))

func leave_game(switch_account: bool) -> bool:
	if not active or player_dead or trade_active or recent_combat>0.0:
		return false
	if not save_character_progress():
		combat_message(tr3("บันทึกไม่สำเร็จ","Save failed","保存失败"))
		return false
	save_support_progress()
	save_device_settings()
	cancel_revive()
	cancel_pointer_move()
	clear_trade_request()
	active=false
	if is_instance_valid(game_music):
		game_music.stop()
	if is_instance_valid(game_sfx):
		game_sfx.stop()
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	world=null
	player=null
	camera=null
	combat_mobs.clear()
	support_allies.clear()
	locked_player=null
	combat_target=null
	follow_player=null
	var was_gm := gm_sandbox_mode
	gm_sandbox_mode=false
	progression_debug_override=false
	if switch_account or was_gm:
		login("")
	else:
		character_selection()
	return true

# Original, temporary synthesized audio. No external asset download.
func make_test_audio(music: bool) -> AudioStreamWAV:
	var rate := 22050
	var samples := rate*8 if music else 3308
	var data := PackedByteArray()
	data.resize(samples*2)
	for i in range(samples):
		var t := float(i)/rate
		var wave := 0.0
		if music:
			var notes := [130.813,164.814,195.998,261.626]
			var n := int(t/2.0)%notes.size()
			var phase := fposmod(t,2.0)
			var envelope := sin(PI*phase/2.0)
			wave=(sin(TAU*float(notes[n])*t)*0.5+sin(TAU*float(notes[(n+2)%4])*t)*0.25)*envelope*0.12
		else:
			wave=sin(TAU*(300.0*t-350.0*t*t))*maxf(0.0,1.0-t/0.15)*0.28
		data.encode_s16(i*2,roundi(clampf(wave,-1.0,1.0)*32767.0))
	var stream := AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=rate
	stream.data=data
	if music:
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin=0
		stream.loop_end=samples
	return stream

func setup_game_audio():
	for title in ["SFX","Music"]:
		if AudioServer.get_bus_index(title)<0:
			AudioServer.add_bus()
			var index := AudioServer.bus_count-1
			AudioServer.set_bus_name(index,title)
			AudioServer.set_bus_send(index,"Master")
	preview_sfx=make_test_audio(false)
	preview_music=make_test_audio(true)
	game_sfx=AudioStreamPlayer.new()
	game_sfx.bus="SFX"
	game_sfx.stream=preview_sfx
	add_child(game_sfx)
	game_music=AudioStreamPlayer.new()
	game_music.bus="Music"
	game_music.stream=preview_music
	add_child(game_music)
	apply_game_audio()

func apply_game_audio():
	for key in ["master","effects","music"]:
		var title := {"master":"Master","effects":"SFX","music":"Music"}[key] as String
		var index := AudioServer.get_bus_index(title)
		if index<0:
			continue
		var value := float(device_settings[key])/100.0
		AudioServer.set_bus_volume_db(index,linear_to_db(maxf(0.0001,value)))
		AudioServer.set_bus_mute(index,not bool(device_settings[key+"_on"]) or value<=0.0)

func play_game_effect():
	if is_instance_valid(game_sfx) and bool(device_settings["effects_on"]) and bool(device_settings["master_on"]):
		game_sfx.play()

func apply_device_graphics():
	var quality := clampi(int(device_settings["quality"]),0,2)
	var viewport := get_viewport()
	viewport.scaling_3d_scale=float([0.65,0.85,1.0][quality])
	# Compatibility renderer/Web support varies; keep antialiasing conservative.
	viewport.msaa_3d=Viewport.MSAA_2X if quality==2 else Viewport.MSAA_DISABLED
	Engine.max_fps=int([30,45,60][quality])
	if is_instance_valid(world):
		for child in world.get_children():
			if child is DirectionalLight3D:
				child.shadow_enabled=quality==2
				child.directional_shadow_max_distance=80.0
		for unit in support_allies:
			if is_instance_valid(unit):
				unit.visible=bool(device_settings["players"])
	if is_instance_valid(camera):
		if in_leveling_preview and is_instance_valid(leveling_preview):
			leveling_preview.call("set_quality",quality)
		camera.far=float([1250.0,1500.0,1750.0][quality]) if in_leveling_preview or (not in_training_map and is_instance_valid(main_city_ground)) else float([180.0,320.0,500.0][quality])
	if is_instance_valid(target_minimap):
		refresh_target_map()

# Register logical groups. Primary panels are moved as units; their buttons can
# also be edited independently in the matching sub-group.
func hud_orientation_key() -> String:
	return "portrait" if layout_portrait else "landscape"

func hud_register(key: String, control: Control, label: String, group: int, root: bool):
	if not is_instance_valid(control):
		return
	hud_edit_controls[key]={"key":key,"control":control,"label":label,"group":group,"root":root}
	if root or not hud_edit_defaults.has(key):
		hud_edit_defaults[key]={"pos":control.position,"scale":control.scale}

func hud_register_children(prefix: String, parent: Control, group: int):
	if not is_instance_valid(parent):
		return
	var n := 0
	for node in parent.get_children():
		if node is Button:
			var b := node as Button
			var label := b.text if not b.text.is_empty() else b.tooltip_text
			if label.is_empty():
				label=prefix+" "+str(n+1)
			hud_register(prefix+"_"+str(n),b,label,group,false)
			n+=1

func register_editable_hud():
	hud_edit_controls.clear()
	hud_register("joystick",stick,tr3("จอยเดิน","Joystick","摇杆"),0,true)
	hud_register("attack",basic_button,tr3("โจมตี","Attack","攻击"),0,true)
	hud_register("dash",dash_buttons[0],"Dash",0,true)
	hud_register("buff",support_toggle,tr3("บัฟ","Buff","增益"),0,true)
	hud_register("menu",hud_menu_toggle,tr3("เมนู","Menu","菜单"),0,true)
	hud_register("menu_panel",hud_menu_grid,tr3("กลุ่มเมนู","Menu group","菜单组"),0,true)
	hud_register("minimap",target_minimap,tr3("มินิแมพ","Minimap","小地图"),0,true)
	hud_register("profile",hud_profile_panel,tr3("ข้อมูลผู้เล่น","Profile","角色信息"),0,true)
	hud_register("tracker",hud_tracker,tr3("ติดตาม","Tracker","追踪"),0,true)
	hud_register("target",target_panel,tr3("เป้าหมาย","Target","目标"),0,true)
	hud_register("support",support_panel,tr3("แผงบัฟ","Buff panel","增益面板"),0,true)
	for i in range(combat_buttons.size()):
		hud_register("skill_"+str(i),combat_buttons[i],tr3("สกิล ","Skill ","技能 ")+str(i+1),0,true)
	for i in range(target_lock_buttons.size()):
		hud_register("lock_"+str(i),target_lock_buttons[i],tr3("ล็อกมอน","Mob lock","锁怪") if i==0 else tr3("ล็อกคน","Player lock","锁人"),0,true)
	for i in range(hud_buff_tiles.size()):
		hud_register("buff_tile_"+str(i),hud_buff_tiles[i],tr3("บัฟ ","Buff ","增益 ")+str(i+1),5,true)
	hud_register_children("menu_button",hud_menu_grid,1)
	hud_register_children("map_button",target_minimap,2)
	hud_register_children("target_button",target_panel,3)
	hud_register_children("support_button",support_panel,4)
	hud_register_children("tracker_button",hud_tracker,5)
	# A relocated zoom button may extend beyond the original minimap panel.
	target_minimap.clip_contents=false

func hud_parent_extent(control: Control) -> Vector2:
	var parent := control.get_parent() as Control
	return parent.size if is_instance_valid(parent) and parent!=ui and parent.size.x>0.0 and parent.size.y>0.0 else responsive_size

func hud_default_restore(key: String):
	if not hud_edit_controls.has(key) or not hud_edit_defaults.has(key):
		return
	var c: Control=hud_edit_controls[key]["control"]
	var data: Dictionary=hud_edit_defaults[key]
	c.position=data["pos"]
	c.scale=data["scale"]

func apply_hud_custom():
	var records: Dictionary=hud_custom[hud_orientation_key()]
	for pass_index in range(2):
		for key in hud_edit_controls:
			var item: Dictionary=hud_edit_controls[key]
			if bool(item["root"])!=(pass_index==0):
				continue
			var c: Control=item["control"]
			hud_default_restore(key)
			if records.has(key):
				var data: Variant=records[key]
				if not data is Dictionary or not data.get("p") is Vector2:
					continue
				var base: Vector2=hud_edit_defaults[key]["scale"]
				c.scale=base*clampf(float(data.get("s",1.0)),0.5,2.0)
				c.position=Vector2(data["p"])*hud_parent_extent(c)
				hud_clamp_control(c)
	hud_sync_skill_labels()

func hud_sync_skill_labels():
	for i in range(combat_buttons.size()):
		var b := combat_buttons[i]
		var l := combat_slot_labels[i]
		l.position=b.position+Vector2(0,b.size.y*b.scale.y)
		l.scale=b.scale

func hud_clamp_control(c: Control):
	if not is_instance_valid(c):
		return
	var parent := c.get_parent() as Control
	if not is_instance_valid(parent):
		return
	var transform := parent.get_global_transform()
	var rect := c.get_global_rect()
	var size := responsive_size
	if size.x<=0 or size.y<=0:
		return
	var factor := minf(1.0,minf((size.x-8.0)/maxf(1.0,rect.size.x),(size.y-8.0)/maxf(1.0,rect.size.y)))
	if factor<1.0:
		c.scale*=factor
		rect=c.get_global_rect()
	var pos := Vector2(clampf(rect.position.x,4.0,maxf(4.0,size.x-rect.size.x-4.0)),clampf(rect.position.y,4.0,maxf(4.0,size.y-rect.size.y-4.0)))
	c.position=transform.affine_inverse()*pos

func record_hud_control(key: String):
	if not hud_edit_controls.has(key):
		return
	var c: Control=hud_edit_controls[key]["control"]
	var base: Vector2=hud_edit_defaults[key]["scale"]
	var records: Dictionary=hud_custom[hud_orientation_key()]
	records[key]={"p":c.position/hud_parent_extent(c),"s":clampf(c.scale.x/maxf(0.01,base.x),0.5,2.0)}

func hud_move_resize(key: String, delta: Vector2, factor: float):
	if not hud_edit_controls.has(key):
		return
	var c: Control=hud_edit_controls[key]["control"]
	var base: Vector2=hud_edit_defaults[key]["scale"]
	var parent := c.get_parent() as Control
	if not is_instance_valid(parent):
		return
	var old_rect := c.get_global_rect()
	var ratio := clampf(c.scale.x/maxf(0.01,base.x)*factor,0.5,2.0)
	c.scale=base*ratio
	var desired := old_rect.get_center()+delta-c.get_global_rect().size*0.5
	c.position=parent.get_global_transform().affine_inverse()*desired
	hud_clamp_control(c)
	record_hud_control(key)
	apply_hud_custom()
	refresh_editor_proxies()

func reset_hud_orientation():
	hud_custom[hud_orientation_key()]={}
	if not hud_editing:
		save_device_settings()
	apply_gameplay_layout(responsive_size)

func begin_hud_editor():
	if not active or player_dead or trade_active:
		return
	close_hud_menu()
	cancel_pointer_move()
	cancel_revive()
	move_axis=Vector2.ZERO
	filtered_move_axis = Vector2.ZERO
	mouse_move_active = false
	move_id=-1
	touches.clear()
	target_touch_start.clear()
	hud_edit_snapshot=hud_custom.duplicate(true)
	hud_editing=true
	hud_edit_group=0
	hud_edit_key=""
	hud_edit_toolbar_bottom=false
	hud_edit_touches.clear()
	hud_edit_mouse=false
	hud_edit_last_distance=0.0
	build_hud_editor()

func end_hud_editor(commit: bool):
	if not hud_editing:
		return
	if not commit:
		hud_custom=hud_edit_snapshot.duplicate(true)
	else:
		save_device_settings()
	hud_editing=false
	hud_edit_touches.clear()
	hud_edit_mouse=false
	hud_edit_last_distance=0.0
	if is_instance_valid(hud_edit_overlay):
		ui.remove_child(hud_edit_overlay)
		hud_edit_overlay.queue_free()
	hud_edit_overlay=null
	hud_edit_proxies.clear()
	apply_gameplay_layout(responsive_size)
	open_hud_menu(6)

func build_hud_editor():
	if not hud_editing:
		return
	if is_instance_valid(hud_edit_overlay):
		ui.remove_child(hud_edit_overlay)
		hud_edit_overlay.queue_free()
	hud_edit_overlay=Control.new()
	hud_edit_overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	hud_edit_overlay.z_index=100
	at(ui,hud_edit_overlay,Vector2.ZERO,responsive_size)
	var shade := ColorRect.new()
	shade.color=Color(0.0,0.0,0.0,0.32)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	at(hud_edit_overlay,shade,Vector2.ZERO,responsive_size)
	hud_edit_proxies.clear()
	for key in hud_edit_controls:
		var item: Dictionary=hud_edit_controls[key]
		if int(item["group"])!=hud_edit_group:
			continue
		var frame := Panel.new()
		frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
		hud_edit_overlay.add_child(frame)
		var title := Label.new()
		title.text=str(item["label"]).left(35)
		title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		title.clip_text=true
		title.mouse_filter=Control.MOUSE_FILTER_IGNORE
		title.add_theme_color_override("font_color",Color.WHITE)
		frame.add_child(title)
		title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hud_edit_proxies[key]=frame
	hud_edit_toolbar=Panel.new()
	hud_edit_toolbar.add_theme_stylebox_override("panel",flat(Color("#25352f")))
	var w := minf(690.0,responsive_size.x-12.0)
	var h := 126.0
	at(hud_edit_overlay,hud_edit_toolbar,Vector2((responsive_size.x-w)*0.5,responsive_size.y-h-6.0 if hud_edit_toolbar_bottom else 6.0),Vector2(w,h))
	var title := label_at(hud_edit_toolbar,tr3("ลากปุ่ม · จีบ/ถ่างเพื่อย่อขยาย","Drag · pinch to resize","拖动 · 双指缩放")+"  |  "+hud_orientation_key(),Vector2(8,2),Vector2(w-16,28))
	title.add_theme_font_size_override("font_size",15)
	title.add_theme_color_override("font_color",Color.WHITE)
	var groups := OptionButton.new()
	for caption in [tr3("ปุ่มหลัก","Main HUD","主界面"),tr3("เมนูย่อย","Menu buttons","菜单按键"),tr3("มินิแมพ","Map buttons","地图按键"),tr3("เป้าหมาย","Target actions","目标按键"),tr3("บัฟ","Support buttons","增益按键"),tr3("ติดตาม/บัฟ","Tracker / buffs","追踪/增益")]:
		groups.add_item(caption)
	groups.select(hud_edit_group)
	at(hud_edit_toolbar,groups,Vector2(8,31),Vector2(w*0.45,38))
	groups.item_selected.connect(func(i): hud_edit_group=i; hud_edit_key=""; build_hud_editor())
	var bw := (w*0.55-24.0)/3.0
	fixed_button(hud_edit_toolbar,"−",Vector2(w*0.45+14,31),Vector2(bw,38),func(): hud_move_resize(hud_edit_key,Vector2.ZERO,0.9))
	fixed_button(hud_edit_toolbar,"+",Vector2(w*0.45+18+bw,31),Vector2(bw,38),func(): hud_move_resize(hud_edit_key,Vector2.ZERO,1.1))
	fixed_button(hud_edit_toolbar,"↕",Vector2(w*0.45+22+bw*2,31),Vector2(bw,38),func(): hud_edit_toolbar_bottom=not hud_edit_toolbar_bottom; build_hud_editor())
	var width := (w-32.0)/3.0
	fixed_button(hud_edit_toolbar,tr3("บันทึก","Save","保存"),Vector2(8,76),Vector2(width,42),func(): end_hud_editor(true))
	fixed_button(hud_edit_toolbar,tr3("คืนค่าเดิม","Reset","重置"),Vector2(12+width,76),Vector2(width,42),reset_hud_orientation)
	fixed_button(hud_edit_toolbar,tr3("ยกเลิก","Cancel","取消"),Vector2(16+width*2,76),Vector2(width,42),func(): end_hud_editor(false))
	refresh_editor_proxies()

func refresh_editor_proxies():
	if not hud_editing:
		return
	for key in hud_edit_proxies:
		if not hud_edit_controls.has(key):
			continue
		var frame: Control=hud_edit_proxies[key]
		var c: Control=hud_edit_controls[key]["control"]
		if not is_instance_valid(frame) or not is_instance_valid(c):
			continue
		var rect := c.get_global_rect()
		frame.position=rect.position
		frame.size=rect.size
		var style := flat(Color(0.15,0.36,0.29,0.72) if key==hud_edit_key else Color(0.14,0.18,0.22,0.68))
		style.border_color=Color("#f5d47a") if key==hud_edit_key else Color("#bdcbbd")
		style.set_border_width_all(3 if key==hud_edit_key else 1)
		frame.add_theme_stylebox_override("panel",style)

func hud_editor_pick(pos: Vector2) -> String:
	var found := ""
	var smallest := INF
	for key in hud_edit_proxies:
		var frame: Control=hud_edit_proxies[key]
		var rect := frame.get_global_rect()
		if rect.grow(5.0).has_point(pos) and rect.get_area()<smallest:
			found=key
			smallest=rect.get_area()
	return found

func hud_editor_input(event: InputEvent):
	if event is InputEventKey:
		if event.pressed and event.physical_keycode==KEY_ESCAPE:
			end_hud_editor(false)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if is_instance_valid(hud_edit_toolbar) and hud_edit_toolbar.get_global_rect().has_point(event.position):
				return
			if hud_edit_touches.is_empty():
				hud_edit_key=hud_editor_pick(event.position)
			if hud_edit_touches.size()<2:
				hud_edit_touches[event.index]=event.position
			if hud_edit_touches.size()==2:
				var v := hud_edit_touches.values()
				hud_edit_last_distance=maxf(1.0,Vector2(v[0]).distance_to(Vector2(v[1])))
				hud_edit_last_center=(Vector2(v[0])+Vector2(v[1]))*0.5
			refresh_editor_proxies()
		elif hud_edit_touches.has(event.index):
			hud_edit_touches.erase(event.index)
			hud_edit_last_distance=0.0
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if not hud_edit_touches.has(event.index):
			return
		var old: Vector2=hud_edit_touches[event.index]
		hud_edit_touches[event.index]=event.position
		if hud_edit_touches.size()==2:
			var v := hud_edit_touches.values()
			var d := maxf(1.0,Vector2(v[0]).distance_to(Vector2(v[1])))
			var center := (Vector2(v[0])+Vector2(v[1]))*0.5
			if hud_edit_last_distance>0.0:
				hud_move_resize(hud_edit_key,center-hud_edit_last_center,d/hud_edit_last_distance)
			hud_edit_last_distance=d
			hud_edit_last_center=center
		else:
			hud_move_resize(hud_edit_key,event.position-old,1.0)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if event.device==-1:
			if not is_instance_valid(hud_edit_toolbar) or not hud_edit_toolbar.get_global_rect().has_point(event.position):
				get_viewport().set_input_as_handled()
			return
		if event.pressed and is_instance_valid(hud_edit_toolbar) and hud_edit_toolbar.get_global_rect().has_point(event.position):
			return
		if event.button_index==MOUSE_BUTTON_LEFT:
			hud_edit_mouse=event.pressed
			if event.pressed:
				hud_edit_key=hud_editor_pick(event.position)
				refresh_editor_proxies()
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			hud_move_resize(hud_edit_key,Vector2.ZERO,1.1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 0.9)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if event.device==-1:
			return
		if hud_edit_mouse:
			hud_move_resize(hud_edit_key,event.relative,1.0)
			get_viewport().set_input_as_handled()

# Compact quest tracker: only live progression from existing quests is displayed.
func quest_category_names() -> Array:
	return [tr3("เควสหลัก","Main","主线"),tr3("เควสรอง","Side","支线"),tr3("เควสล่าพิเศษ","Special hunt","特别狩猎"),tr3("เควสล่า","Hunt","狩猎"),tr3("รางวัลออนไลน์","Online rewards","在线奖励")]

func set_tracker_focus(on: bool):
	tracker_focus=on
	if on:
		move_axis=Vector2.ZERO
		filtered_move_axis = Vector2.ZERO
		mouse_move_active = false
		if move_id>=0:
			touches.erase(move_id)
			target_touch_start.erase(move_id)
		move_id=-1
		cancel_pointer_move()
		mouse_world_pending=false
		mouse_orbit_active=false
	if is_instance_valid(hud_tracker):
		hud_tracker.modulate=Color.WHITE if on else Color(0.66,0.66,0.66,0.84)
	if is_instance_valid(stick):
		stick.modulate=Color(0.48,0.48,0.48,0.65) if on else Color.WHITE

func build_quick_quests(parent: VBoxContainer):
	quest_tracker_list=VBoxContainer.new()
	quest_tracker_list.add_theme_constant_override("separation",3)
	parent.add_child(quest_tracker_list)
	quest_tracker_headers.clear()
	quest_tracker_rows.clear()
	quest_tracker_labels.clear()
	quest_tracker_go.clear()
	for i in range(5):
		var header := Button.new()
		header.custom_minimum_size.y=26
		header.focus_mode=Control.FOCUS_NONE
		header.alignment=HORIZONTAL_ALIGNMENT_LEFT
		header.add_theme_font_size_override("font_size",14)
		header.add_theme_stylebox_override("normal",flat(Color("#34413c")))
		header.add_theme_color_override("font_color",[Color("#f0cd79"),Color("#9cccf4"),Color("#d5a7ff"),Color("#a4e3aa"),Color("#f4c88d")][i])
		header.pressed.connect(func(): set_tracker_focus(true); quest_sections[i]=not bool(quest_sections[i]); refresh_quick_quests())
		quest_tracker_list.add_child(header)
		quest_tracker_headers.append(header)
		var row := HBoxContainer.new()
		quest_tracker_list.add_child(row)
		quest_tracker_rows.append(row)
		var l := Label.new()
		l.custom_minimum_size.x=150
		l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size",13)
		row.add_child(l)
		quest_tracker_labels.append(l)
		var go := Button.new()
		go.text="→"
		go.custom_minimum_size=Vector2(35,34)
		go.focus_mode=Control.FOCUS_NONE
		go.tooltip_text=tr3("วิ่งไปยังเป้าหมาย","Run to objective","前往目标")
		go.pressed.connect(func(): quest_run_to(i))
		row.add_child(go)
		quest_tracker_go.append(go)

func story_text() -> String:
	if story_chapter>=STORY_CHAPTERS.size():
		return tr3("จบบทเนื้อเรื่องทดลอง","Prototype story complete","测试剧情完成")
	var chapter: Array = STORY_CHAPTERS[story_chapter]
	var title := "[Lv."+str(chapter[0])+"] "+str(chapter[2+bag_lang])+" · "+tr3("หัวหน้าค่าย","Camp leader","营地队长")
	if character_level<int(chapter[0]):
		return title+" · Lv."+str(chapter[0])
	return title+"\n"+tr3("กำจัดซอมบี้ปกติ Lv.","Defeat normal zombies Lv.","击败普通丧尸 Lv.")+str(progression_mob_level(int(chapter[0])))+" · "+str(story_kills)+"/"+str(chapter[1])+" · "+progression_reward_text(int(chapter[0]),int(chapter[1]),true)

func advance_story_kill(mob: Node3D):
	if in_training_map or character_job==0 or story_chapter>=STORY_CHAPTERS.size():
		return
	if bool(mob.get_meta("practice",false)) or bool(mob.get_meta("is_elite",false)) or bool(mob.get_meta("is_boss",false)):
		return
	var chapter: Array = STORY_CHAPTERS[story_chapter]
	if character_level>=int(chapter[0]) and int(mob.get_meta("level",0))==progression_mob_level(int(chapter[0])):
		story_kills=mini(story_kills+1,int(chapter[1]))

func story_ready() -> bool:
	return character_job>0 and story_chapter<STORY_CHAPTERS.size() and character_level>=int(STORY_CHAPTERS[story_chapter][0]) and story_kills>=int(STORY_CHAPTERS[story_chapter][1])

func claim_story_chapter():
	if not side_access() or not core_access() or not story_ready():
		return
	var chapter: Array=STORY_CHAPTERS[story_chapter]
	var lv := int(chapter[0])
	var kills := int(chapter[1])
	story_chapter+=1
	story_kills=0
	grant_progression_reward(lv,kills,true)
	draw_hud_menu()

func quest_main_text() -> String:
	if character_job>0:
		if character_faction.is_empty() and character_level>=FACTION_UNLOCK_LEVEL:
			return tr3("[Lv.18] เลือกฝ่าย Eden / Hades · หัวหน้าค่าย","[Lv.18] Choose Eden / Hades · Camp leader","[18级] 选择阵营 · 营地队长")
		if character_level>=20 and int(hunt_data.get("tutorial",0))<3:
			return tr3("[Lv.20] เรียนรู้เควสล่าพิเศษ · ร้านไอเทม","[Lv.20] Special hunt tutorial · Item merchant","[20级] 特别狩猎教学 · 道具商人")
		return story_text()+("\n"+tr3("[Lv.18] เลือกฝ่าย","[Lv.18] Choose faction","[18级] 选择阵营") if character_faction.is_empty() else "")
	if character_level>=10:
		return tr3("Lv.10 · เปลี่ยนอาชีพเพื่อปลดล็อกเลเวลต่อ (ไม่ต้องฆ่ามอน)","Lv.10 · choose class to unlock leveling (no kills required)","10级 · 转职后继续升级（无需击杀）")
	return tr3("เปลี่ยนอาชีพ Lv.10 · พบหัวหน้าค่าย","Class change Lv.10 · Camp leader","10级转职 · 营地队长")+"\nLv."+str(character_level)+"/10"

func quest_core_text() -> String:
	if core_quest_claimed:
		return tr3("Core 1 รับแล้ว ✓","Core 1 claimed ✓","核心1已领取 ✓")
	if character_job==0 or character_level<CORE_REQUIRED_LEVEL:
		return tr3("Core 1 · ปลดล็อก Lv.35","Core 1 · unlock Lv.35","核心1 · 35级解锁")
	if core_quest_kills>=CORE_QUEST_KILLS:
		return tr3("Core 1 · พร้อมรับรางวัล","Core 1 · ready to claim","核心1 · 可领取")
	return tr3("กำจัดมอนสเตอร์ปกติ","Defeat normal monsters","击败普通怪物")+" "+str(core_quest_kills)+"/"+str(CORE_QUEST_KILLS)

# Rewards use map mob bands and the existing 15-second kill budget.
func progression_mob_level(lv: int) -> int:
	return clampi(ceili(float(lv)/10.0)*10,10,100)

func side_goal(lv: int) -> int:
	return clampi(5+floori(float(maxi(0,lv-1))/5.0)*2,5,40)

func progression_reward_exp(lv: int, kills: int, main: bool) -> int:
	if lv>=OPEN_LEVEL_CAP:
		return 0
	var base := 25+5*progression_mob_level(lv)
	var budget := roundi(float(base*kills)*(1.0 if main else 0.5))
	return maxi(1,mini(budget,roundi(float(required_exp(lv))*(0.12 if main else 0.08))))

func progression_reward_gold(lv: int, kills: int, main: bool) -> int:
	return maxi(1,roundi(float((10+2*progression_mob_level(lv))*kills)*(1.0 if main else 0.5)))

func progression_reward_text(lv: int, kills: int, main: bool) -> String:
	return str(progression_reward_exp(lv,kills,main))+" EXP / "+str(progression_reward_gold(lv,kills,main))+" G"

func grant_progression_reward(lv: int, kills: int, main: bool):
	var reward := progression_reward_exp(lv,kills,main)
	gold+=progression_reward_gold(lv,kills,main)
	if reward>0:
		grant_exp(reward,false)
	save_character_progress()
	refresh_quick_quests()

func side_access() -> bool:
	return active and not player_dead and not trade_active and not in_training_map and not gm_sandbox_mode and not progression_debug_override

func accept_level_side(lv: int):
	if not side_access() or side_level!=0 or lv<1 or lv>character_level or side_claimed.has(str(lv)):
		return
	side_level=lv
	side_kills=0
	save_character_progress()
	refresh_quick_quests()
	draw_hud_menu()

func advance_side_kill(mob: Node3D):
	if not side_access() or side_level==0 or side_claimed.has(str(side_level)):
		return
	if bool(mob.get_meta("practice",false)) or bool(mob.get_meta("is_elite",false)) or bool(mob.get_meta("is_boss",false)) or mob.has_meta("quest_hunt"):
		return
	if int(mob.get_meta("level",0))!=progression_mob_level(side_level):
		return
	side_kills=mini(side_goal(side_level),side_kills+1)

func claim_level_side():
	if not side_access() or not core_access() or side_level==0 or side_claimed.has(str(side_level)) or side_kills<side_goal(side_level):
		return
	var lv := side_level
	side_claimed[str(lv)]=true
	side_level=0
	side_kills=0
	grant_progression_reward(lv,side_goal(lv),false)
	draw_hud_menu()

func quest_side_text() -> String:
	if side_level==0:
		return tr3("เลือกเควสรองตามเลเวล","Choose a level side quest","选择等级支线")+" · "+quest_core_text()
	return "Lv."+str(side_level)+" · "+tr3("กำจัดซอมบี้ Lv.","Defeat zombies Lv.","击败丧尸 Lv.")+str(progression_mob_level(side_level))+" "+str(side_kills)+"/"+str(side_goal(side_level))

func navigate_level_side():
	if not side_access() or side_level==0 or not is_instance_valid(player):
		return
	close_hud_menu()
	set_tracker_focus(false)
	cancel_pointer_move()
	follow_player=null
	if side_kills>=side_goal(side_level):
		if in_safe_zone(player.position):
			quest_page_tab=1
			open_hud_menu(1)
			return
		pointer_destination=Vector3.ZERO
		pointer_move_active=true
		return
	var best: Node3D=null
	var distance := INF
	for mob in combat_mobs:
		if not is_live_mob(mob) or bool(mob.get_meta("practice",false)) or bool(mob.get_meta("is_elite",false)) or bool(mob.get_meta("is_boss",false)) or mob.has_meta("quest_hunt"):
			continue
		if int(mob.get_meta("level",0))!=progression_mob_level(side_level):
			continue
		var current := player.position.distance_squared_to(mob.position)
		if current<distance:
			distance=current
			best=mob
	if not is_instance_valid(best):
		return
	select_world_target(best)
	pointer_destination=best.position
	pointer_move_active=true

func draw_level_side(list: VBoxContainer):
	social_label(list,quest_side_text())
	if side_level>0:
		social_label(list,progression_reward_text(side_level,side_goal(side_level),false)+" · "+tr3("EXP ไม่คูณบัฟ","EXP not boosted","经验不受加成"))
		social_button(list,tr3("นำทางไปเป้าหมาย / เซฟโซน","Navigate to objective / safe zone","前往目标或安全区"),navigate_level_side,not side_access())
		social_button(list,tr3("ส่งเควสที่เซฟโซน","Claim in safe zone","安全区领奖"),claim_level_side,not side_access() or not core_access() or side_kills<side_goal(side_level))
		social_button(list,tr3("ยกเลิกเควส (เริ่มนับใหม่)","Abandon quest (reset kills)","放弃任务（重置击杀）"),abandon_level_side,not side_access())
	else:
		for lv in range(character_level,0,-1):
			if side_claimed.has(str(lv)):
				continue
			var label := "Lv."+str(lv)+" · "+tr3("กำจัดซอมบี้","Defeat zombies","击败丧尸")+" Lv."+str(progression_mob_level(lv))+" ×"+str(side_goal(lv))+" · "+progression_reward_text(lv,side_goal(lv),false)
			social_button(list,label,func(): accept_level_side(lv),not side_access())

func abandon_level_side():
	if not side_access():
		return
	side_level=0
	side_kills=0
	save_character_progress()
	refresh_quick_quests()
	draw_hud_menu()

# Optional milestone guides, independent of existing story progress.
const PROGRESSION_GUIDES := [
	[1,"ผู้รอดชีวิตคนใหม่","New survivor","新幸存者","ฝึกเดิน โจมตี ล็อกเป้าหมาย และเก็บของ","Practice movement, attacks, targeting and loot","练习移动、攻击、锁定和拾取"],
	[3,"เสบียงเพื่อความอยู่รอด","Survival supplies","生存补给","เรียนรู้ร้านค้าและยา","Learn shops and potions","了解商店和药剂"],
	[5,"เตรียมอุปกรณ์","Prepare equipment","装备准备","เรียนรู้การสวมใส่และตีบวก","Learn equipment and upgrading","了解装备和强化"],
	[7,"สำรวจนอกค่าย","Explore beyond camp","营地外探索","เรียนรู้พื้นที่มอนสเตอร์","Learn monster areas","了解怪物区域"],
	[15,"คู่หูผู้รอดชีวิต","Survivor companion","幸存伙伴","รับแคปซูลสัตว์เลี้ยงและเรียนรู้การเลี้ยง","Receive a mutant capsule and learn pet care","领取宠物胶囊并了解养成"],
	[22,"รวมพลผู้รอดชีวิต","Survivor guild","幸存者公会","แนะนำการสร้างและเข้าร่วมกิลด์ ไม่บังคับสร้าง","Learn guild creation and joining; optional","了解公会创建及加入"],
	[25,"สำรวจพื้นที่อันตราย","Dangerous territory","危险地带","แนะนำมอนสเตอร์ Elite","Learn elite monsters","了解精英怪"],
	[30,"ศัตรูที่แข็งแกร่ง","Powerful enemies","强敌","แนะนำบอสและการร่วมทีม","Learn bosses and teamwork","了解首领和组队"],
	[35,"ก้าวเข้าสู่สนามรบ","Enter the battlefield","进入战场","แนะนำ Combat Core และช่องสกิลที่ 4","Learn Combat Core and fourth skill slot","了解核心和第四技能栏"],
	[40,"เตรียมพร้อมก่อนสงคราม","Prepare for war","战前准备","แนะนำช่องสกิลที่ 5 และการพัฒนาอุปกรณ์","Learn fifth skill slot and equipment growth","了解第五技能栏和装备成长"],
	[50,"เชี่ยวชาญอาชีพ","Class mastery","职业精通","ทบทวนอาชีพและสาย AOE / Single","Review class and AOE / Single path","复习职业及群体和单体路线"]
]

func claim_progression_guide(lv: int):
	if not side_access() or not core_access() or lv>character_level or progression_guides.has(str(lv)):
		return
	var found := false
	for guide in PROGRESSION_GUIDES:
		if int(guide[0])==lv:
			found=true
			break
	if not found:
		return
	if lv==15:
		if not add_item_count(bag_items,{"item":"Mutant capsule","stackable":false,"character_bound":true},1):
			core_feedback(tr3("กระเป๋าเต็ม","Bag full","背包已满"))
			return
	progression_guides[str(lv)]=true
	grant_progression_reward(lv,3,true)
	draw_hud_menu()

func draw_progression_guides(list: VBoxContainer):
	social_label(list,tr3("คู่มือเควสหลักตามเลเวล","Main quest milestone guides","主线等级指引"))
	for guide in PROGRESSION_GUIDES:
		var lv := int(guide[0])
		var done := progression_guides.has(str(lv))
		social_label(list,"Lv."+str(lv)+" · "+str(guide[1+bag_lang])+(" ✓" if done else "")+"\n"+str(guide[4+bag_lang]))
		if lv<=character_level and not done:
			social_button(list,tr3("อ่านแล้ว / รับรางวัล","Read / claim reward","阅读并领取")+" · "+progression_reward_text(lv,3,true),func(): claim_progression_guide(lv),not side_access() or not core_access())
	social_label(list,tr3("แผนอนาคต (ยังไม่เปิด): Lv.45 อัปเกรดฝ่าย · Lv.55 Clone · Lv.60/70/80/90/100 PP I–V","Planned, not open: Lv.45 faction upgrade · Lv.55 Clone · Lv.60/70/80/90/100 PP I–V","规划未开放：45级阵营升级、55级克隆、60/70/80/90/100级 PP I–V"))

func refresh_quick_quests():
	if not is_instance_valid(quest_tracker_list) or quest_tracker_headers.size()!=5:
		return
	var is_quest := hud_tracker_tab==0
	quest_tracker_list.visible=is_quest
	hud_tracker_text.visible=not is_quest
	var names := quest_category_names()
	var counts := [1 if character_job==0 or story_chapter<STORY_CHAPTERS.size() or character_faction.is_empty() else 0,(1 if side_level>0 else 0)+(1 if character_job>0 and character_level>=CORE_REQUIRED_LEVEL and not core_quest_claimed else 0),1 if hunt_data.has("special") else 0,int(hunt_data.get("done",0)),int(hunt_data.get("claimed",[]).size())]
	var texts := [quest_main_text(),quest_side_text(),hunt_text("special"),hunt_text("daily"),str(floori(float(hunt_data.get("online",0.0))/60.0))+"/60 min"]
	for i in range(5):
		quest_tracker_headers[i].text=("▼ " if quest_sections[i] else "▶ ")+str(names[i])+" ("+str(counts[i])+")"
		quest_tracker_rows[i].visible=bool(quest_sections[i])
		quest_tracker_labels[i].text=texts[i]
		quest_tracker_labels[i].add_theme_color_override("font_color",Color("#98e9aa") if (i==0 and character_level>=10) or (i==1 and core_quest_kills>=CORE_QUEST_KILLS) else Color.WHITE)
		quest_tracker_go[i].visible=true
		quest_tracker_go[i].disabled=false
	if is_instance_valid(tracker_detail_button):
		tracker_detail_button.text=tr3("รายละเอียดเควส","Quest details","任务详情") if is_quest else tr3("เปิดหน้ารายชื่อ","Open social menu","打开社交")

func open_tracker_details():
	set_tracker_focus(true)
	if hud_tracker_tab==0:
		open_hud_menu(1)
	else:
		hud_social_tab=[0,1,2,0][hud_tracker_tab]
		open_hud_menu(2)

func quest_run_to(category: int, core_only: bool = false):
	if in_training_map or not active or player_dead or trade_active or category<0 or category>4:
		return
	if category>=2 or (category==1 and not core_only) or (category==0 and (character_job>0 or character_level<10)):
		quest_page_tab=category
		open_hud_menu(1)
		return
	if category==0 and character_level<10:
		return
	if category==1 and (character_job==0 or character_level<CORE_REQUIRED_LEVEL or core_quest_claimed):
		return
	close_hud_menu()
	set_tracker_focus(false)
	cancel_pointer_move()
	follow_player=null
	if category==0 or core_quest_kills>=CORE_QUEST_KILLS:
		pointer_destination=Vector3.ZERO
		if in_safe_zone(player.position):
			quest_page_tab=category
			open_hud_menu(1)
			return
	else:
		var best: Node3D=null
		var d := INF
		for mob in combat_mobs:
			if is_live_mob(mob) and not bool(mob.get_meta("practice",false)) and not bool(mob.get_meta("is_elite",false)) and not bool(mob.get_meta("is_boss",false)):
				var current := player.position.distance_squared_to(mob.position)
				if current<d:
					d=current
					best=mob
		if not is_instance_valid(best):
			return
		pointer_destination=best.position
		select_world_target(best)
		pointer_destination=best.position
	pointer_move_active=true

func draw_full_quest_page():
	var p := hud_menu_content
	var list := settings_scroll(p,Vector2(12,57),Vector2(p.size.x-24,p.size.y-69))
	social_tabs(list,quest_category_names(),quest_page_tab,func(i): quest_page_tab=i; draw_hud_menu())
	if quest_page_tab==0:
		social_label(list,quest_main_text())
		if character_job==0:
			social_label(list,tr3("เงื่อนไข: Lv.10 และอยู่ในเซฟโซน","Requirement: Lv.10 and inside safe zone","条件：10级且在安全区"))
		if character_job==0:
			draw_job_selection(list)
			social_button(list,tr3("วิ่งกลับเซฟโซน","Run to safe zone","前往安全区"),func(): quest_run_to(0),character_level<10)
		else:
			social_button(list,tr3("รับอาวุธเริ่มต้น","Claim starter weapon","领取初始武器"),func(): claim_test_weapons(),not core_access() or test_weapons_claimed)
			social_label(list,tr3("เควสเนื้อเรื่องทดลอง · กลับเซฟโซนเมื่อทำครบ","Prototype story · return to safe zone when complete","测试剧情 · 完成后返回安全区"))
			social_button(list,tr3("ส่งเควสและเปิดบทถัดไป","Complete chapter","提交任务并开启下一章"),claim_story_chapter,not story_ready() or not core_access())
			social_label(list,tr3("สายที่เลือก: ","Chosen path: ","所选路线：")+quest_branch_name(character_branch))
			draw_faction_quest(list)
			draw_hunt_tutorial(list)
		draw_progression_guides(list)
	elif quest_page_tab==1:
		draw_level_side(list)
		social_label(list,quest_core_text())
		social_label(list,tr3("รางวัล: Combat Core ขั้น 1 · กำจัดมอนสเตอร์ปกติ 10 ตัว หลัง Lv.35","Reward: Combat Core tier 1 · defeat 10 normal monsters after Lv.35","奖励：核心1阶 · 35级后击败10只普通怪物"))
		social_button(list,tr3("วิ่งไปเป้าหมาย","Run to objective","前往目标"),func(): quest_run_to(1,true),character_job==0 or character_level<CORE_REQUIRED_LEVEL or core_quest_claimed)
		social_button(list,tr3("รับรางวัล Core 1","Claim Core 1 reward","领取核心1奖励"),func(): claim_core_quest(),not core_access() or character_level<CORE_REQUIRED_LEVEL or character_job==0 or core_quest_claimed or core_quest_kills<CORE_QUEST_KILLS)
	elif quest_page_tab==2:
		draw_hunt_page(list,"special")
	elif quest_page_tab==3:
		draw_hunt_page(list,"daily")
	else:
		draw_online_rewards(list)
	if not core_status.is_empty():
		social_label(list,core_status)

# World-space combat numbers, independent of the target's visibility on a lethal hit.
func damage_number_color(job: int, critical: bool) -> Color:
	if critical:
		return Color("#ff9b37")
	return [Color("#fff3d9"),Color("#ff6262"),Color("#65e28b"),Color("#68c9ff"),Color("#ffe16a")][clampi(job,0,4)]

func show_floating_number(unit: Node3D, value: String, tint: Color, critical := false, extra_height: float = 0.0, small: bool = false, lane: float = 0.0):
	if not is_instance_valid(world) or not is_instance_valid(unit) or not unit.is_visible_in_tree():
		return
	for i in range(floating_numbers.size()-1,-1,-1):
		if not is_instance_valid(floating_numbers[i]) or floating_numbers[i].is_queued_for_deletion():
			floating_numbers.remove_at(i)
	if floating_numbers.size()>=FLOATING_NUMBER_LIMIT:
		var old: Label3D=floating_numbers.pop_front()
		if is_instance_valid(old):
			old.queue_free()
	var l := Label3D.new()
	l.text=value
	l.font_size=25 if small else (44 if critical else 34)
	l.outline_size=6 if small else (9 if critical else 7)
	l.modulate=tint
	l.outline_modulate=Color("#181b1e")
	l.pixel_size=0.0075
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test=true
	l.fixed_size=true
	l.render_priority=12
	world.add_child(l)
	var height := 2.7*maxf(1.0,unit.global_transform.basis.get_scale().y)
	var drift := lane
	l.global_position=unit.global_position+Vector3(drift,height+extra_height,0)
	floating_numbers.append(l)
	var tween := l.create_tween().set_parallel(true)
	tween.tween_property(l,"position:y",l.position.y+(1.2 if critical else 0.9),1.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(l,"modulate:a",0.0,0.36).set_delay(0.69)
	tween.tween_property(l,"outline_modulate:a",0.0,0.36).set_delay(0.69)
	tween.chain().tween_callback(l.queue_free)

# Display-only accounting. Defense reduction is not a separate armor HP pool.
# All three figures reuse exactly the same damage roll and rounding.
func class_counter_multiplier(attacker_job: int, defender_job: int, pvp: bool = true) -> float:
	if not pvp or not PVP_CLASS_COUNTERS.has(attacker_job):
		return 1.0
	return 1.0+PVP_CLASS_COUNTER_BONUS if int(PVP_CLASS_COUNTERS[attacker_job])==defender_job else 1.0

# Apply exactly once before defense, crit, block and final damage reduction.
# Future authoritative PvP callers must supply the actual attacker and defender jobs.
func pvp_damage_breakdown(raw: float, attacker_job: int, defender_job: int, defense: float, flat_pen: float = 0.0, pct_pen: float = 0.0, variance: float = 1.0, crit_mult: float = 1.0, block_pct: float = 0.0) -> Dictionary:
	var counter := class_counter_multiplier(attacker_job,defender_job,true)
	var result := damage_breakdown(raw*counter,defense,flat_pen,pct_pen,variance,crit_mult,block_pct)
	result["class_counter_percent"]=(counter-1.0)*100.0
	return result

func damage_breakdown(raw: float, defense: float, flat_pen: float = 0.0, pct_pen: float = 0.0, variance: float = 1.0, crit_mult: float = 1.0, block_pct: float = 0.0) -> Dictionary:
	var before := calculate_damage(raw,0.0,0.0,0.0,variance,crit_mult)
	var defended := calculate_damage(raw,defense,flat_pen,pct_pen,variance,crit_mult)
	var actual := calculate_damage(raw,defense,flat_pen,pct_pen,variance,crit_mult,block_pct)
	return {"actual":actual,"armor":maxi(0,before-defended),"blocked":maxi(0,defended-actual)}

func show_damage_breakdown(unit: Node3D, actual: int, job: int, critical: bool, armor_saved: int, block_pct: float, incoming: bool):
	# A visual lane shared by the damage and the smaller labels above it.
	# Use a separate deterministic visual offset so the combat RNG is unchanged.
	var lane := float((Time.get_ticks_msec()/100)%5-2)*0.12
	show_floating_number(unit,("-" if incoming else "")+str(actual),damage_number_color(job,critical),critical,0.0,false,lane)
	var height := 0.40
	if block_pct>0.0:
		show_floating_number(unit,"BLOCK "+str(roundi(block_pct))+"%",Color("#b9dfff"),false,height,true,lane)
		height+=0.36
	if armor_saved>0:
		show_floating_number(unit,"ARMOR "+str(armor_saved),Color("#b9c1cb"),false,height,true,lane)

# Current split-mode prototype caps; final class DPS tuning is separate.
func surge_bonus_percent(strength: float, is_self: bool, pvp: bool = false) -> float:
	var cap := (10.0 if is_self else 15.0) if pvp else (30.0 if is_self else 70.0)
	return cap*clampf(strength/100.0,0.0,1.0)

func surge_percent_text(strength: float, is_self: bool, pvp: bool) -> String:
	return "+"+str(snappedf(surge_bonus_percent(strength,is_self,pvp),0.01))+"%"


# Local survival prototype. Prices and mutant pacing are adjustable.
const GUILD_EXP_COST := [500,1000,2000,4000,10000,20000,40000,80000,160000]
const GUILD_GOLD_COST := [10000,20000,40000,80000,200000,400000,800000,1600000,3200000]
const GUILD_CAPACITY := [50,75,100,125,150,200,250,300,350,400]
const GUILD_MEMBERS := [20,25,30,35,40,45,50,60,70,80]
const GUILD_MATERIALS := {"Supply fragment":1,"Supply crate":10,"Mutant virus core":100,"Strategic supply":500}
const MUTANT_TYPES := ["STR","STA","INT","DEX","AGI"]

func has_vip() -> bool:
	return vip_test or float(survival.get("vip",0.0))>0.0

func survival_access() -> bool:
	return active and not player_dead and not in_training_map and not trade_active and recent_combat<=0.0 and (near_city_shop(3) or has_vip())

func survival_refresh():
	save_character_progress()
	if hud_menu_open():
		draw_hud_menu()

func survival_pay(price: int, cash: bool) -> bool:
	if not active or player_dead or trade_active or recent_combat>0.0 or (not cash and not survival_access()):
		return false
	if cash:
		if test_cash<price:
			return false
		test_cash-=price
	else:
		if gold<price:
			return false
		gold-=price
	return true

func survival_timer(key: String, hours: int, price: int, cash: bool):
	if survival_pay(price,cash):
		survival[key]=float(survival.get(key,0.0))+hours*3600.0
		survival_refresh()

func survival_owned(key: String, name: String, price: int, cash: bool, speed: int=0):
	if not active or player_dead or trade_active or recent_combat>0.0:
		return
	var owned: Array=survival.get(key+"_owned",[])
	if not owned.has(name):
		if not survival_pay(price,cash):
			return
		owned.append(name)
		survival[key+"_owned"]=owned
	survival[key]=true
	survival[key+"_name"]=name
	if key=="mount":
		survival["mount_speed"]=speed
		riding=false
	survival_refresh()

func survival_buy(name: String, price: int):
	if survival_access() and gold>=price and add_item_count(bag_items,name,1):
		gold-=price
		survival_refresh()

func take_named_amount(items: Dictionary, name: String, qty: int) -> bool:
	if qty<1 or item_total(items,name)<qty:
		return false
	for k in items.keys():
		if item_name(items[k])==name:
			var n := mini(qty,item_count(items[k]))
			take_item_count(items,int(k),n)
			qty-=n
			if qty==0:
				return true
	return false

func mutant_pet() -> Dictionary:
	return survival.get("pet",{})

func mutant_stat(key: String) -> float:
	var pet := mutant_pet()
	return float(int(pet.get("rank",1))*10) if str(pet.get("type",""))==key and float(pet.get("energy",0.0))>0.0 else 0.0

func mutant_entry(pet: Dictionary) -> Dictionary:
	return {"item":"Mutant "+str(pet.get("type",""))+" R"+str(pet.get("rank",1)),"stackable":false,"mutant":pet.duplicate(true)}

func mutant_equip(idx: int):
	if player_dead or trade_active or recent_combat>0.0 or not bag_items.has(idx):
		return
	var entry: Variant=bag_items[idx]
	var name := item_name(entry)
	if name not in ["Mutant capsule","Special mutant capsule"] and not (entry is Dictionary and entry.has("mutant")):
		return
	var next := bag_items.duplicate(true)
	if not take_item_count(next,idx,1):
		return
	var old := mutant_pet()
	if not old.is_empty() and not add_item_count(next,mutant_entry(old),1):
		return
	var pet: Dictionary=entry.get("mutant",{}).duplicate(true) if entry is Dictionary else {}
	if pet.is_empty():
		pet={"type":"","rank":1,"special":name=="Special mutant capsule","exp":0.0,"energy":100.0}
	bag_items=next
	survival["pet"]=pet
	survival_refresh()

func mutant_stow():
	var pet := mutant_pet()
	if not player_dead and not trade_active and recent_combat<=0.0 and not pet.is_empty() and add_item_count(bag_items,mutant_entry(pet),1):
		survival.erase("pet")
		survival_refresh()

func mutant_feed():
	var pet := mutant_pet()
	if not pet.is_empty() and float(pet.get("energy",0.0))<100.0 and consume_named_item("Bio nutrient"):
		pet["energy"]=minf(100.0,float(pet["energy"])+25.0)
		survival_refresh()

func mutant_exchange():
	if not survival_access() or gold<100:
		return
	var next := bag_items.duplicate(true)
	if take_named_amount(next,"Zombie remains",10) and add_item_count(next,"Bio nutrient",1):
		bag_items=next
		gold-=100
		survival_refresh()

func mutant_hatch():
	var pet := mutant_pet()
	if not pet.is_empty() and str(pet.get("type",""))=="" and float(pet.get("exp",0.0))>=99.99:
		pet["type"]=MUTANT_TYPES[randi_range(0,4)]
		pet["exp"]=0.0
		survival_refresh()

func mutant_craft(idx: int):
	var pet := mutant_pet()
	if not survival_access() or not bool(pet.get("special",false)) or str(pet.get("type",""))=="" or int(pet.get("rank",1))>=5 or not bag_items.has(idx):
		return
	var entry: Variant=bag_items[idx]
	if not entry is Dictionary:
		return
	var other: Dictionary=entry.get("mutant",{})
	if not bool(other.get("special",false)) or other.get("type","")!=pet.get("type","") or other.get("rank",1)!=pet.get("rank",1):
		return
	var fee := int(pet.get("rank",1))*10000
	if gold>=fee and take_item_count(bag_items,idx,1):
		gold-=fee
		pet["rank"]=int(pet["rank"])+1
		pet["exp"]=maxf(float(pet["exp"]),float(other.get("exp",0.0)))
		pet["energy"]=maxf(float(pet["energy"]),float(other.get("energy",0.0)))
		survival_refresh()

func survival_drop(mob: Node3D, level: int):
	var boss := bool(mob.get_meta("is_boss",false))
	var elite := bool(mob.get_meta("is_elite",false))
	add_item_count(bag_items,"Zombie remains",5 if boss else 2 if elite else 1)
	if boss or elite or randf()<0.25:
		add_item_count(bag_items,"Mutant virus core" if boss else "Supply crate" if elite else "Supply fragment",1)
	if randf()<(0.10 if boss else 0.01 if elite else 0.001):
		add_item_count(bag_items,"Special mutant capsule",1)
	if boss and level>=40 and level<=100 and character_level<=level+20 and randf()<(0.20 if level==100 else 0.05+float(level-40)*0.002):
		add_item_count(bag_items,"Robot boost 1h",1)
	var pet := mutant_pet()
	if not pet.is_empty() and float(pet.get("energy",0.0))>0.0:
		pet["exp"]=minf(99.99,float(pet.get("exp",0.0))+(5.0 if boss else 1.0 if elite else 0.25))

func survival_tick(delta: float):
	var changed := false
	var expired := false
	var pots: Dictionary=survival.get("potions",{})
	for key in pots.keys():
		var remaining := float(pots[key].get("remaining",0.0))
		if remaining>0.0:
			pots[key]["remaining"]=maxf(0.0,remaining-delta)
			changed=true
			if float(pots[key]["remaining"])<=0.0:
				pots.erase(key)
				expired=true
	if float(survival.get("exp_remaining",0.0))>0.0 and character_level<OPEN_LEVEL_CAP and not bool(survival.get("exp_paused",false)):
		survival["exp_remaining"]=maxf(0.0,float(survival["exp_remaining"])-delta)
		changed=true
		expired=expired or float(survival["exp_remaining"])<=0.0
	survival["heal_cd"]=maxf(0.0,float(survival.get("heal_cd",0.0))-delta)
	for key in ["vip","robot_buff"]:
		var old := float(survival.get(key,0.0))
		if old>0.0:
			survival[key]=maxf(0.0,old-delta)
			expired=expired or float(survival[key])<=0.0
			changed=true
	var pet := mutant_pet()
	if not pet.is_empty() and not player_dead and float(pet.get("energy",0.0))>0.0:
		pet["energy"]=maxf(0.0,float(pet.get("energy",0.0))-delta/36.0)
		changed=true
	if riding and (recent_combat>0.0 or player_dead):
		riding=false
	if is_instance_valid(player):
		if not pet.is_empty():
			if not is_instance_valid(mutant_visual) or mutant_visual.get_parent()!=player.get_parent():
				if is_instance_valid(mutant_visual):
					mutant_visual.queue_free()
				mutant_visual=MeshInstance3D.new()
				var mesh := CapsuleMesh.new()
				mesh.radius=0.22
				mesh.height=0.65
				mutant_visual.mesh=mesh
				var mat := StandardMaterial3D.new()
				mat.albedo_color=Color("#76d9aa")
				mat.emission_enabled=true
				mat.emission=Color("#326e4b")
				mutant_visual.material_override=mat
				player.get_parent().add_child(mutant_visual)
				mutant_visual.position=player.position
			var offset := Vector3(0.8,0.75,-1.1).rotated(Vector3.UP,player.rotation.y)
			mutant_visual.position=mutant_visual.position.lerp(player.position+offset,minf(1.0,delta*6.0))
			mutant_visual.rotation.y+=delta
			mutant_visual.scale=Vector3.ONE*(1.0 if str(pet.get("type",""))=="" else 1.3)
		elif is_instance_valid(mutant_visual):
			mutant_visual.queue_free()
			mutant_visual=null
	if changed:
		survival_elapsed+=delta
	if survival_elapsed>=10.0 or expired:
		survival_elapsed=0.0
		save_character_progress()

func growth_stage() -> int:
	if growth_points >= GROWTH_ADULT:
		return 2
	if growth_points >= GROWTH_YOUTH:
		return 1
	return 0

func growth_stage_name() -> String:
	return ["วัยเด็ก","วัยเด็กโต","วัยผู้ใหญ่"][growth_stage()]

func growth_pve_bonus() -> float:
	return [0.0,0.075,0.15][growth_stage()]

func growth_damage_multiplier(target: Node3D) -> float:
	# Explicit monster membership + player exclusion; never applied in PvP.
	if not is_instance_valid(target) or target_is_player(target) or not combat_mobs.has(target):
		return 1.0
	return 1.0+growth_pve_bonus()

func growth_food_index(name: String) -> int:
	for i in range(GROWTH_FOOD.size()):
		if name==str(GROWTH_FOOD[i][0]):
			return i
	return -1

func can_eat_growth_food() -> bool:
	return active and not player_dead and not trade_active and not in_training_map and recent_combat<=0.0 and growth_points<GROWTH_ADULT

func buy_growth_food(tier: int) -> bool:
	if tier<0 or tier>=GROWTH_FOOD.size() or not survival_access() or growth_points>=GROWTH_ADULT:
		return false
	var name := str(GROWTH_FOOD[tier][0])
	var price := int(GROWTH_FOOD[tier][2])
	if gold<price:
		return false
	var next_bag := bag_items.duplicate(true)
	if not add_item_count(next_bag,name,1):
		return false
	var old_bag := bag_items
	var old_gold := gold
	bag_items=next_bag
	gold-=price
	if not save_character_progress():
		bag_items=old_bag
		gold=old_gold
		save_character_progress()
		core_feedback("บันทึกการซื้อไม่สำเร็จ")
		return false
	if hud_menu_open():
		draw_hud_menu()
	return true

func eat_growth_food(index: int) -> bool:
	if not can_eat_growth_food() or not bag_items.has(index):
		return false
	var tier := growth_food_index(item_name(bag_items[index]))
	if tier<0:
		return false
	var next_bag := bag_items.duplicate(true)
	if not take_item_count(next_bag,index,1):
		return false
	var old_bag := bag_items
	var old_points := growth_points
	var old_stage := growth_stage()
	bag_items=next_bag
	growth_points=mini(GROWTH_ADULT,growth_points+int(GROWTH_FOOD[tier][1]))
	if not save_character_progress():
		bag_items=old_bag
		growth_points=old_points
		save_character_progress()
		core_feedback("บันทึกการเติบโตไม่สำเร็จ")
		return false
	core_feedback(("เติบโตเป็น "+growth_stage_name()) if growth_stage()!=old_stage else "ได้รับค่าการเติบโต")
	refresh_core_hud()
	if is_instance_valid(bag) and bag.visible:
		draw_bag()
	if hud_menu_open():
		draw_hud_menu()
	return true

func eat_growth_food_by_tier(tier: int):
	if tier<0 or tier>=GROWTH_FOOD.size():
		return
	for key in bag_items.keys():
		if item_name(bag_items[key])==str(GROWTH_FOOD[tier][0]):
			eat_growth_food(int(key))
			return

func draw_growth_food(list: VBoxContainer):
	var next_goal := GROWTH_YOUTH if growth_stage()==0 else GROWTH_ADULT
	social_label(list,growth_stage_name()+" | การเติบโต "+str(growth_points)+"/"+str(next_goal))
	social_label(list,"โบนัสโจมตี PvE +%.1f%% | PvP +0%%" % (growth_pve_bonus()*100.0))
	social_label(list,"ซื้อที่ NPC ร้านทั่วไปหรือ VIP • กินนอกการต่อสู้ • ไม่ขึ้นกับเลเวล")
	for i in range(GROWTH_FOOD.size()):
		var tier := i
		var name := str(GROWTH_FOOD[tier][0])
		var amount := int(GROWTH_FOOD[tier][1])
		var price := int(GROWTH_FOOD[tier][2])
		var owned := item_total(bag_items,name)
		social_label(list,name+" | เติบโต +"+str(amount)+" | มี "+str(owned))
		social_button(list,"ซื้อ "+str(price)+" G",func(): buy_growth_food(tier),not survival_access() or gold<price or growth_points>=GROWTH_ADULT)
		social_button(list,"กิน 1 ชิ้น",func(): eat_growth_food_by_tier(tier),owned<=0 or not can_eat_growth_food())
	if growth_stage()==2:
		social_label(list,"เติบโตเต็มที่แล้ว • โบนัส PvE +15% ถาวร")

func draw_survival():
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	at(hud_menu_content,scroll,Vector2(12,57),Vector2(hud_menu_content.size.x-24,hud_menu_content.size.y-69))
	var list := VBoxContainer.new()
	list.custom_minimum_size.x=hud_menu_content.size.x-48
	scroll.add_child(list)
	social_tabs(list,["VIP","การเติบโต","Mutant","Mount"],survival_tab,func(i): survival_tab=i; draw_hud_menu())
	social_label(list,"G: "+str(gold)+" | Test Cash: "+str(test_cash)+" | "+("NPC / VIP" if survival_access() else "Visit General NPC"))
	if survival_tab==0:
		social_label(list,"VIP remaining: "+str(ceili(float(survival.get("vip",0.0))/60.0))+" min")
		for row in [[1,50000],[3,130000],[5,200000],[24,800000]]:
			var h := int(row[0])
			var price := int(row[1])
			social_button(list,"VIP "+str(h)+"h / "+str(price)+" G",func(): survival_timer("vip",h,price,false),not survival_access() or gold<price)
		for row in [[3,150],[7,300],[15,550],[30,1000]]:
			var d := int(row[0])
			var price := int(row[1])
			social_button(list,"VIP "+str(d)+"d / "+str(price)+" test Cash",func(): survival_timer("vip",d*24,price,true),test_cash<price)
	elif survival_tab==1:
		draw_growth_food(list)
	elif survival_tab==2:
		var pet := mutant_pet()
		social_label(list,"Mutant "+str(pet.get("type","None"))+" R"+str(pet.get("rank",1))+" | EXP "+("%.2f" % float(pet.get("exp",0.0)))+"% | Energy "+str(roundi(float(pet.get("energy",0.0))))+"%")
		social_button(list,"Buy mutant capsule / 10,000 G",func(): survival_buy("Mutant capsule",10000),not survival_access() or gold<10000)
		social_button(list,"10 Zombie remains + 100 G -> Bio nutrient",mutant_exchange,not survival_access() or item_total(bag_items,"Zombie remains")<10 or gold<100)
		social_button(list,"Feed +25 energy ("+str(item_total(bag_items,"Bio nutrient"))+")",mutant_feed,pet.is_empty() or item_total(bag_items,"Bio nutrient")==0)
		social_button(list,"Hatch (random stat)",mutant_hatch,pet.is_empty() or str(pet.get("type",""))!="" or float(pet.get("exp",0.0))<99.99)
		social_button(list,"Stow mutant",mutant_stow,pet.is_empty())
		for k in bag_items.keys():
			var idx := int(k)
			var entry: Variant=bag_items[k]
			if item_name(entry) in ["Mutant capsule","Special mutant capsule"] or (entry is Dictionary and entry.has("mutant")):
				social_button(list,"Equip: "+item_name(entry),func(): mutant_equip(idx))
				if entry is Dictionary and entry.has("mutant") and bool(pet.get("special",false)):
					social_button(list,"Combine: "+item_name(entry),func(): mutant_craft(idx))
	else:
		social_label(list,"Mount "+str(survival.get("mount_name","None"))+" +"+str(survival.get("mount_speed",0))+"%")
		social_button(list,"Mount / Dismount",func():
			if recent_combat<=0.0 and bool(survival.get("mount",false)):
				riding=not riding
				close_hud_menu(),not bool(survival.get("mount",false)) or recent_combat>0.0)
		for row in [["Scrap bike",25,50000],["Dirt bike",35,250000],["Armored bike",50,1000000]]:
			var n := str(row[0])
			var speed := int(row[1])
			var price := int(row[2])
			social_button(list,n+" +"+str(speed)+"% / "+str(price)+" G",func(): survival_owned("mount",n,price,false,speed))
		social_button(list,"Cyber mount +50% / 300 test Cash",func(): survival_owned("mount","Cyber mount",300,true,50))

func guild_rank() -> int:
	return clampi(int(local_guild.get("level",1)),1,10)

func guild_member_cap() -> int:
	return int(GUILD_MEMBERS[guild_rank()-1])

func guild_permissions() -> Dictionary:
	if not local_guild.has("permissions"):
		local_guild["permissions"]={}
	return local_guild["permissions"]

func guild_log(message: String):
	var logs: Array=local_guild.get("vault_log",[])
	logs.push_front(Time.get_datetime_string_from_system()+" | "+character_name+" | "+message)
	if logs.size()>200:
		logs.resize(200)
	local_guild["vault_log"]=logs

func guild_can_withdraw() -> bool:
	return local_guild.get("members",{}).has(character_name) and (social_guild_leader() or bool(guild_permissions().get(character_name,false)))

func guild_donate(name: String, qty: int):
	if local_guild.is_empty() or not local_guild.get("members",{}).has(character_name) or not GUILD_MATERIALS.has(name) or trade_active or player_dead:
		return
	if take_named_amount(bag_items,name,qty):
		local_guild["exp"]=int(local_guild.get("exp",0))+qty*int(GUILD_MATERIALS[name])
		guild_log("Donate "+name+" x"+str(qty))
		social_update()

func guild_fund(qty: int):
	if local_guild.is_empty() or not local_guild.get("members",{}).has(character_name) or qty<1 or gold<qty or player_dead or trade_active:
		return
	gold-=qty
	local_guild["fund"]=int(local_guild.get("fund",0))+qty
	guild_log("Fund +"+str(qty)+" G")
	social_update()

func guild_upgrade():
	var rank := guild_rank()
	if not social_guild_leader() or rank>=10:
		return
	var exp_cost := int(GUILD_EXP_COST[rank-1])
	var fund_cost := int(GUILD_GOLD_COST[rank-1])
	if int(local_guild.get("exp",0))<exp_cost or int(local_guild.get("fund",0))<fund_cost:
		return
	local_guild["exp"]=int(local_guild["exp"])-exp_cost
	local_guild["fund"]=int(local_guild["fund"])-fund_cost
	local_guild["level"]=rank+1
	guild_log("Guild Lv."+str(rank+1))
	social_update()

func draw_guild_upgrade(list: VBoxContainer):
	var rank := guild_rank()
	social_label(list,"Lv."+str(rank)+" | EXP "+str(local_guild.get("exp",0))+" | Fund "+str(local_guild.get("fund",0))+" G")
	if rank<10:
		social_button(list,"Upgrade: "+str(GUILD_EXP_COST[rank-1])+" EXP + "+str(GUILD_GOLD_COST[rank-1])+" G",guild_upgrade,not social_guild_leader() or int(local_guild.get("exp",0))<int(GUILD_EXP_COST[rank-1]) or int(local_guild.get("fund",0))<int(GUILD_GOLD_COST[rank-1]))
	for item in GUILD_MATERIALS:
		var n := str(item)
		var count := item_total(bag_items,n)
		social_button(list,"Donate "+n+" ("+str(count)+")",func(): quantity_popup("Donate "+n,count,func(q): guild_donate(n,q)),count<=0)
	social_button(list,"Donate G",func(): quantity_popup("Guild fund",mini(gold,1000000000),guild_fund),gold<=0)

func draw_guild_permissions(list: VBoxContainer):
	social_label(list,tr3("สิทธิ์ถอนคลังรายบุคคล","Individual vault permissions","个人仓库权限"))
	for member in local_guild.get("members",{}):
		var n := str(member)
		if n==str(local_guild.get("leader","")):
			continue
		var check := CheckBox.new()
		check.text=n
		check.button_pressed=bool(guild_permissions().get(n,false))
		check.disabled=not social_guild_leader()
		check.toggled.connect(func(on):
			if social_guild_leader() and local_guild.get("members",{}).has(n):
				guild_permissions()[n]=on
				guild_log("Withdraw permission "+n+": "+str(on))
				save_character_progress())
		list.add_child(check)

func guild_vault_transfer(index: int, qty: int, withdraw: bool):
	if not can_open_storage() or local_guild.is_empty() or not local_guild.get("members",{}).has(character_name) or (withdraw and not guild_can_withdraw()):
		return
	var vault: Dictionary=local_guild.get("vault",{}).duplicate(true)
	var bag_copy := bag_items.duplicate(true)
	var source := vault if withdraw else bag_copy
	var dest := bag_copy if withdraw else vault
	if not source.has(index) or item_bound(source[index]) or qty<1 or item_count(source[index])<qty:
		return
	var entry: Variant=source[index]
	if not add_item_count(dest,entry,qty):
		return
	if not withdraw and dest.size()>int(GUILD_CAPACITY[guild_rank()-1]):
		return
	if not take_item_count(source,index,qty):
		return
	bag_items=bag_copy
	local_guild["vault"]=vault
	guild_log(("Withdraw " if withdraw else "Deposit ")+item_name(entry)+" x"+str(qty))
	social_update()

func draw_guild_vault(list: VBoxContainer):
	var vault: Dictionary=local_guild.get("vault",{})
	social_label(list,"Vault "+str(vault.size())+"/"+str(GUILD_CAPACITY[guild_rank()-1])+" | Withdraw: "+str(guild_can_withdraw()))
	if not can_open_storage():
		social_label(list,"Visit storage NPC or use VIP (out of combat).")
		return
	for k in vault.keys():
		var idx := int(k)
		var count := item_count(vault[k])
		var n := item_name(vault[k])
		social_button(list,"Withdraw "+n+" x"+str(count),func(): quantity_popup(n,count,func(q): guild_vault_transfer(idx,q,true)),not guild_can_withdraw())
	for k in bag_items.keys():
		var idx := int(k)
		var count := item_count(bag_items[k])
		var n := item_name(bag_items[k])
		if not item_bound(bag_items[k]):
			social_button(list,"Deposit "+n+" x"+str(count),func(): quantity_popup(n,count,func(q): guild_vault_transfer(idx,q,false)))
	social_label(list,"History")
	for log in local_guild.get("vault_log",[]):
		social_label(list,str(log))


# Shop inventory definitions: normal armor has no enhancement/crafting eligibility.
func normal_armor_name(job: int, level: int, part: String) -> String:
	return "Normal "+str(CORE_JOB_NAMES[job])+" Lv."+str(level)+" "+part

func armor_part_name_th(slot: String, sex: int) -> String:
	match slot:
		"Mask": return "หน้ากาก"
		"Shirt": return "เสื้อเกราะ"
		"Gloves": return "ปลอกแขน"
		"Pants": return "กระโปรง" if sex==1 else "กางเกง"
		"Boots": return "รองเท้า"
		"Helmet": return "หมวก"
	return slot

func item_display_name(item: String) -> String:
	var weapon:=weapon_data(item)
	if not weapon.is_empty() and weapon.has("names"):
		var lv:=int(weapon.get("level",10))
		var label:="%s · %s %d · Lv.%d" % [weapon.names[bag_lang],tr3("ขั้น","Tier","阶"),weapon_tier(lv),lv]
		var upgraded:=special_data(item)
		if not upgraded.is_empty():
			label+=" · R%d +%d" % [upgraded.rank,upgraded.plus]
		return label
	var data := visual_armor_data(item)
	if data.is_empty() or bag_lang!=0:
		return item
	var level := int(data["level"])
	var title := "ชุด Lv.%d / %s / %s / %s" % [level,ARMORY_JOB_NAMES_TH[int(data["job"])],ARMORY_TIER_NAMES[armory_tier(level)-1],armor_part_name_th(str(data["slot"]),gender)]
	var special := special_data(item)
	if not special.is_empty():
		title+=" / %s +%d" % [["ขาว","เขียว","ม่วง","ส้ม","แดง"][int(special["rank"])-1],int(special["plus"])]
	else:
		title+=" / ขาว"
	return title

func normal_armor_price(level: int) -> int:
	return level*100

func normal_armor_data(item: String) -> Dictionary:
	if not item.begins_with("Normal "):
		return {}
	var bits := item.split(" ")
	if bits.size()!=4 or not bits[2].begins_with("Lv."):
		return {}
	var job := CORE_JOB_NAMES.find(bits[1])
	var level := int(bits[2].substr(3))
	var part := str(bits[3])
	if job<1 or level<1 or level>OPEN_LEVEL_CAP or not (level in ARMOR_LEVELS or level%10==0) or not part in ARMOR_PARTS or item!=normal_armor_name(job,level,part):
		return {}
	var stats := phase_armor_stats(level,part,1,0)
	stats.merge({"slot":part,"job":job,"level":level,"normal":true,"rarity":1},true)
	return stats

func phase_armor_stats(level: int, part: String, rank: int, plus: int) -> Dictionary:
	var t := armory_tier(level)-1
	var r := clampi(rank,1,5)
	var q := float(ARMOR_RARITY[r-1])*(1.0+0.08*clampi(plus,0,10))
	var i := ARMOR_PARTS.find(part)
	if i<0:
		return {}
	var shares := [[10,35,15,25,15],[10,35,10,30,15],[25,25,20,20,10]]
	var out := {}
	for j in range(3):
		var total := roundi(float(ARMOR_BASE[t][j])*q)
		var weights: Array=shares[j]
		var before := 0
		for k in range(i):
			before+=int(weights[k])
		var value := roundi(total*(before+int(weights[i]))/100.0)-roundi(total*before/100.0)
		out[["DEF","HP","MP"][j]]=value
	out["CHEM_DEF"]=out["DEF"]
	out["ATK"]=0
	out["CHEM_ATK"]=0
	out["rarity"]=r
	out["class_option_slots"]=0 if r==1 else 1
	out["sub_option_slots"]=[1,1,2,3,4][r-1]
	return out

func normal_equipment_data(item: String) -> Dictionary:
	if EQUIPMENT_STATS.has(item):
		return EQUIPMENT_STATS[item]
	var special := special_data(item)
	if not special.is_empty():
		var base := str(special["base"])
		var lv := int(special["level"])
		var c := int(special["category"])
		var stats: Dictionary = TEST_WEAPONS[base].duplicate(true) if c==0 else normal_equipment_data(base).duplicate(true)
		var job := int(stats.get("job",0))
		stats["slot"]="Right weapon" if c==0 else stats.get("slot","")
		stats["level"]=lv
		if c==1:
			stats.merge(phase_armor_stats(lv,str(stats["slot"]),int(special["rank"]),int(special["plus"])),true)
		else:
			stats.merge(gear_budget_stats(lv,job,c,int(special["rank"]),int(special["plus"])),true)
			if c==0:
				var key:="CHEM_ATK" if job==3 else "ATK"
				var floor_power:=float(WEAPON_TIER_ATTACK[weapon_tier(lv)-1])*gear_quality_bonus(int(special.rank),int(special.plus),0)
				stats[key]=maxf(float(stats.get(key,0.0)),floor_power)
		return stats
	var weapon := normal_weapon_data(item)
	if not weapon.is_empty():
		return weapon
	if item.begins_with("Normal Lv."):
		var bits := item.split(" ")
		if bits.size()==3:
			var lv := int(bits[1].substr(3))
			var part := str(bits[2])
			if lv>=10 and lv<=MAX_CHARACTER_LEVEL and lv%10==0 and ACCESSORY_PARTS.has(part) and item=="Normal Lv."+str(lv)+" "+part:
				var stats := gear_budget_stats(lv,0,2,0,0)
				stats.merge({"slot":part,"level":lv,"job":0},true)
				return stats
	return normal_armor_data(item)

func shop_switch_cash(cash: bool):
	if not city_access() or shop_session not in [1,2]:
		return
	shop_cash=cash
	shop_mode=3 if cash else 0
	shop_reset_filter()
	draw_bag()

func shop_switch_category(id: int):
	if not city_access() or not (CASH_CATEGORIES if shop_cash else SHOP_IDS).has(id) or (shop_session==0 and shop_group(shop_mode)!=shop_group(id)):
		return
	shop_mode=id
	shop_reset_filter()
	draw_bag()

func shop_offer(name: String, price: int, kind: String="item", data: Dictionary={}) -> Dictionary:
	return {"name":name,"price":price,"kind":kind,"data":data}

func shop_catalog() -> Array:
	var out: Array=[]
	if shop_cash:
		match shop_mode:
			3:
				out.append(shop_offer(REVIVE_SCROLL,TEST_SCROLL_PRICE))
				out.append(shop_offer(SLOT_UNLOCK_SCROLL,SLOT_UNLOCK_TEST_PRICE))
				for i in range(3):
					out.append(shop_offer(FORGE_TYPES[i]+" luck",[10,5,5][i]))
			2:
				for row in POTION_STOCK:
					for h in [1,3,5,24]:
						out.append(shop_offer(str(row[0])+" "+str(h)+"h",h*5))
			6:
				for mult in [2,3,5]:
					for h in ([1,2,5,10,24] if mult==5 else [1,2,5,10]):
						out.append(shop_offer("EXP x"+str(mult)+" "+str(h)+"h",mult*h*5))
			7:
				out.append(shop_offer("Cyber robot",100,"owned",{"key":"robot","speed":0}))
				out.append(shop_offer("Cyber mount +50%",300,"owned",{"key":"mount","speed":50}))
			8:
				for row in [[3,150],[7,300],[15,550],[30,1000]]:
					out.append(shop_offer("VIP "+str(row[0])+"d",int(row[1]),"timer",{"key":"vip","hours":int(row[0])*24}))
	elif shop_mode==1:
		for job in range(1,5):
			if shop_job>0 and shop_job!=job:
				continue
			for tier in range(1,5):
				for i in range(ARMOR_PARTS.size()):
					var part: String=ARMOR_PARTS[i]
					if shop_part>0 and shop_part!=i+1:
						continue
					if armory_available(job,gender,part,tier):
						var level := int(ARMOR_LEVELS[tier-1])
						out.append(shop_offer(normal_armor_name(job,level,part),normal_armor_price(level)))
	else:
		for row in city_stock(shop_mode):
			var name := str(row[0])
			if shop_mode==0 and shop_job>0 and int(weapon_data(name).get("job",0))!=shop_job:
				continue
			if shop_mode==0 and shop_part>0 and int(weapon_data(name).get("branch",-1))!=shop_part-1:
				continue
			out.append(shop_offer(name,int(row[1])))
		if shop_mode==7:
			out.append(shop_offer("Basic robot",50000,"owned",{"key":"robot","speed":0}))
			for row in [["Scrap bike",25,50000],["Dirt bike",35,250000],["Armored bike",50,1000000]]:
				out.append(shop_offer(str(row[0])+" +"+str(row[1])+"%",int(row[2]),"owned",{"key":"mount","speed":int(row[1])}))
		if shop_mode in [2,8]:
			for row in [[1,50000],[3,130000],[5,200000],[24,800000]]:
				out.append(shop_offer("VIP "+str(row[0])+"h",int(row[1]),"timer",{"key":"vip","hours":int(row[0])}))
	if not shop_cash and shop_mode==2:
		out.append(shop_offer("Bio nutrient (10 remains)",100,"food"))
	if (not shop_cash and shop_mode in [2,7,6]) or (shop_cash and shop_mode==7):
		var filtered: Array=[]
		for offer in out:
			if shop_offer_group(offer)==shop_sub:
				filtered.append(offer)
		out=filtered
	if not shop_search.is_empty():
		var result: Array=[]
		for offer in out:
			if str(offer["name"]).to_lower().contains(shop_search.to_lower()):
				result.append(offer)
		return result
	return out

func shop_buy_offer(offer: Dictionary, qty: int) -> bool:
	if not city_access() or not shop_catalog().has(offer) or qty<1:
		return false
	var kind := str(offer["kind"])
	var price := int(offer["price"])
	var name := str(offer["name"])
	var data: Dictionary=offer["data"]
	if qty>999 or price<1 or (test_cash if shop_cash else gold)<price*qty or (kind=="owned" and qty!=1) or (kind=="set" and qty!=1):
		return false
	if kind=="item" and not shop_cash:
		return city_buy(name,price,qty)
	if kind=="item":
		if not add_item_count(bag_items,name,qty):
			return false
	elif kind=="set":
		var next := bag_items.duplicate(true)
		for part in ARMOR_PARTS:
			if not add_item_count(next,normal_armor_name(int(data["job"]),int(data["level"]),str(part)),1):
				return false
		bag_items=next
	elif kind=="food":
		var next := bag_items.duplicate(true)
		if not take_named_amount(next,"Zombie remains",qty*10) or not add_item_count(next,"Bio nutrient",qty):
			return false
		bag_items=next
	elif kind=="timer":
		var key := str(data["key"])
		survival[key]=float(survival.get(key,0.0))+int(data["hours"])*3600.0*qty
	elif kind=="owned":
		var key := str(data["key"])
		var owned: Array=survival.get(key+"_owned",[])
		var owned_name := name.split(" +")[0]
		if owned.has(owned_name):
			return false
		owned.append(owned_name)
		survival[key+"_owned"]=owned
		survival[key]=true
		survival[key+"_name"]=owned_name
		if key=="mount":
			survival["mount_speed"]=int(data["speed"])
			riding=false
	else:
		return false
	if shop_cash:
		test_cash-=price*qty
	else:
		gold-=price*qty
	save_character_progress()
	draw_bag()
	return true

func shop_filter_changed():
	shop_catalog_page=0
	shop_selected=-1
	draw_bag()

func shop_short_name(offer: Dictionary) -> String:
	var name := str(offer["name"])
	if str(offer["kind"])=="set":
		return name.split(" ")[0].left(3)+" Set\nLv."+str(offer["data"]["level"])
	var data := normal_armor_data(name)
	if not data.is_empty():
		return str(CORE_JOB_NAMES[int(data["job"])]).left(3)+" "+str(data["slot"]).left(3)+"\nLv."+str(data["level"])
	if not weapon_data(name).is_empty():
		var weapon_info := weapon_data(name)
		return str(weapon_info["names"][bag_lang])+"\nT%d · Lv.%d" % [weapon_tier(int(weapon_info.get("level",10))),int(weapon_info.get("level",10))]
	return name.left(18)

func draw_shop_catalog(p: Control):
	var y := 74.0
	if shop_session in [1,2]:
		fixed_button(p,tr3("ร้านค้า","NPC Shop","普通商店"),Vector2(12,y),Vector2(276,36),func(): shop_switch_cash(false)).add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if not shop_cash else Color.WHITE))
		fixed_button(p,tr3("ร้าน Cash","Cash Shop","现金商店"),Vector2(296,y),Vector2(276,36),func(): shop_switch_cash(true)).add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if shop_cash else Color.WHITE))
		y+=40
	if shop_session!=0:
		var ids: Array=CASH_CATEGORIES if shop_cash else [0,2,7]
		var labels: Array=[tr3("ไอเทม","Items","道具"),tr3("บัฟ","Buffs","增益"),"EXP",tr3("แฟชั่น","Fashion","时装"),tr3("สัตว์","Pets","宠物"),"VIP"] if shop_cash else [tr3("อุปกรณ์","Equipment","装备"),tr3("ยาและไอเทม","Potions & items","药品道具"),tr3("สัตว์","Pets","宠物")]
		for i in range(ids.size()):
			var id := int(ids[i])
			var btn := fixed_button(p,str(labels[i]),Vector2(12+(i%3)*188,y+floori(float(i)/3)*35),Vector2(184,32),func(): shop_switch_category(id))
			btn.add_theme_font_size_override("font_size",14)
			if (shop_mode if shop_cash else shop_group(shop_mode))==id:
				btn.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
		y+=70 if shop_cash else 35
	if not shop_cash and shop_group(shop_mode)==0:
		var ids := [0,1,6]
		var names := [tr3("อาวุธ","Weapons","武器"),tr3("ชุดเกราะ","Armor","防具"),tr3("เครื่องประดับ","Accessories","饰品")]
		for i in range(3):
			var id := int(ids[i])
			var btn := fixed_button(p,str(names[i]),Vector2(12+i*188,y),Vector2(184,32),func(): shop_switch_category(id))
			if shop_mode==id:
				btn.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
		y+=36
	if shop_mode==7:
		var names := shop_sub_names()
		for i in range(3):
			var btn := fixed_button(p,str(names[i]),Vector2(12+i*188,y),Vector2(184,34),func(): shop_sub=i; shop_filter_changed())
			if shop_sub==i:
				btn.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
		y+=38
	elif not shop_cash and shop_mode in [2,6]:
		var filter := OptionButton.new()
		var names := shop_sub_names()
		for name in names:
			filter.add_item(str(name))
		filter.select(clampi(shop_sub,0,names.size()-1))
		filter.item_selected.connect(func(i): shop_sub=i; shop_filter_changed())
		at(p,filter,Vector2(12,y),Vector2(560,34))
		y+=38

	if not shop_cash and shop_mode in [0,1]:
		var jobs := OptionButton.new()
		jobs.add_item(tr3("ทุกอาชีพ","All classes","全部职业"))
		for job in [1,3,2,4]:
			jobs.add_item(str(CORE_JOB_NAMES[job]),job)
		for i in range(jobs.item_count):
			if jobs.get_item_id(i)==shop_job:
				jobs.select(i)
		jobs.item_selected.connect(func(i): shop_job=jobs.get_item_id(i); shop_filter_changed())
		at(p,jobs,Vector2(12,y),Vector2(276,34))
		var parts := OptionButton.new()
		var names := [tr3("ทั้งหมด","All weapons","全部武器"),"AOE","Single"] if shop_mode==0 else [tr3("ทุกชิ้น","All pieces","全部部件"),tr3("หน้ากาก","Mask","面具"),tr3("เสื้อ","Shirt","上衣"),tr3("ถุงมือ","Gloves","手套"),tr3("กางเกง / กระโปรง","Pants / skirt","裤子 / 裙子"),tr3("รองเท้า","Boots","鞋子")]
		for n in names:
			parts.add_item(str(n))
		parts.select(clampi(shop_part,0,names.size()-1))
		parts.item_selected.connect(func(i): shop_part=i; shop_filter_changed())
		at(p,parts,Vector2(296,y),Vector2(276,34))
		y+=38
	var search := LineEdit.new()
	search.placeholder_text=tr3("ค้นหาสินค้า","Search item","搜索商品")
	search.text=shop_search
	at(p,search,Vector2(12,y),Vector2(415,32))
	search.text_submitted.connect(func(value): shop_search=value.strip_edges(); shop_filter_changed())
	fixed_button(p,tr3("ค้นหา","Search","搜索"),Vector2(435,y),Vector2(137,32),func(): shop_search=search.text.strip_edges(); shop_filter_changed())
	y+=36
	var offers := shop_catalog()
	var rows := clampi(floori((466.0-y)/68.0),1,5)
	var per_page := rows*8
	var pages := maxi(1,ceili(float(offers.size())/per_page))
	shop_catalog_page=clampi(shop_catalog_page,0,pages-1)
	for i in range(per_page):
		var index := shop_catalog_page*per_page+i
		var offer: Dictionary=offers[index] if index<offers.size() else {}
		var pos := Vector2(18+(i%8)*68,y+floori(float(i)/8)*68)
		var btn := fixed_button(p,shop_short_name(offer) if not offer.is_empty() else "",pos,Vector2(INVENTORY_SLOT,INVENTORY_SLOT),func(): shop_selected=index; draw_bag())
		btn.add_theme_font_size_override("font_size",13)
		btn.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if index==shop_selected else Color.WHITE))
		btn.disabled=offer.is_empty()
		if not offer.is_empty():
			style_armor_button(btn,str(offer["name"]),index==shop_selected)
			btn.tooltip_text=item_display_name(str(offer["name"]))+" | "+str(offer["price"])+(" Cash" if shop_cash else " G")
	if offers.is_empty():
		label_at(p,tr3("ยังไม่มีสินค้าในหมวดนี้","No stock in this category yet","此分类暂无商品"),Vector2(18,y+10),Vector2(550,38)).mouse_filter=Control.MOUSE_FILTER_IGNORE
	fixed_button(p,"‹",Vector2(18,468),Vector2(65,40),func(): shop_catalog_page=maxi(0,shop_catalog_page-1); shop_selected=-1; draw_bag())
	label_at(p,str(shop_catalog_page+1)+"/"+str(pages),Vector2(115,468),Vector2(220,40))
	fixed_button(p,"›",Vector2(305,468),Vector2(65,40),func(): shop_catalog_page=mini(pages-1,shop_catalog_page+1); shop_selected=-1; draw_bag())
	var offer: Dictionary=offers[shop_selected] if shop_selected>=0 and shop_selected<offers.size() else {}
	var detail := tr3("เลือกสินค้าเพื่อดูราคา","Select an item for details","选择商品查看详情")
	if not offer.is_empty():
		detail=item_display_name(str(offer["name"]))+" · "+str(offer["price"])+(" Cash" if shop_cash else " G")
		var data := normal_armor_data(str(offer["name"]))
		if not data.is_empty():
			detail+=" | DEF "+str(data["DEF"])
		elif offer["kind"]=="set":
			detail+=" | 5 pieces | DEF "+str(int(offer["data"]["level"]))
	var info := label_at(p,detail,Vector2(18,508),Vector2(552,44))
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	info.clip_text=true
	info.add_theme_font_size_override("font_size",14)
	var buy := fixed_button(p,tr3("ซื้อสินค้า","Buy item","购买"),Vector2(18,554),Vector2(552,44),func():
		if offer.is_empty() or not city_access():
			return
		var maximum := mini(999,floori(float(test_cash if shop_cash else gold)/int(offer["price"])))
		if offer["kind"] in ["owned","set"] or (offer["kind"]=="item" and not item_stackable(offer["name"])):
			maximum=mini(1,maximum)
		quantity_popup(item_display_name(str(offer["name"]))+" · "+str(offer["price"])+(" Cash" if shop_cash else " G"),maximum,func(q): shop_buy_offer(offer,q)))
	buy.disabled=offer.is_empty() or not city_access() or int(offer.get("price",0))>(test_cash if shop_cash else gold)
	label_at(p,tr3("ราคาทดสอบ · ใช้ข้อมูลกระเป๋าเดียวกัน","Test prices · shared inventory","测试价格 · 共用背包"),Vector2(18,604),Vector2(552,30))


func shop_sub_names() -> Array:
	if shop_mode==7:
		return [tr3("แคปซูล","Capsules","培养舱"),tr3("สัตว์เก็บของ","Loot robots","拾取宠物"),tr3("สัตว์ขี่","Mounts","坐骑")]
	if shop_mode==6:
		return [tr3("แหวน","Rings","戒指"),tr3("สร้อย","Necklaces","项链"),tr3("กำไล","Bracelets","手镯")]
	return [tr3("ยาฟื้นฟู","Recovery","恢复"),tr3("ยาบัฟ","Buff potions","增益药水"),tr3("อาหารสัตว์","Pet food","宠物食品"),"VIP",tr3("ใบสกิล","Skill scrolls","技能券"),tr3("หินตีบวก","Enhancement stones","强化石"),tr3("ใบกันแตก","Protection","保护券"),tr3("ใบชุบ","Revive","复活券"),tr3("ใบวาร์ป","Warp","传送券"),tr3("ใบเปิดบริการ","Access","服务券"),"EXP",tr3("แกนพลัง / อื่นๆ","Cores / other","核心与其他")]

func shop_offer_group(offer: Dictionary) -> int:
	var name := str(offer["name"])
	if shop_mode==7:
		if name.contains("capsule"):
			return 0
		return 1 if str(offer["data"].get("key",""))=="robot" else 2
	if shop_mode==6:
		return maxi(0,ACCESSORY_PARTS.find(name.split(" ")[2]))
	if name in ["HP potion","MP potion"]:
		return 0
	if name.ends_with(" buff"):
		return 1
	if name.begins_with("Bio nutrient"):
		return 2
	if name=="Robot boost 1h":
		return 1
	if name.begins_with("VIP "):
		return 3
	if SKILL_SCROLLS.has(name) or name==SKILL_EXP_ITEM:
		return 4
	if name.ends_with(" stone"):
		return 5
	if name.ends_with(" protection"):
		return 6
	if name==REVIVE_SCROLL:
		return 7
	if name in [CITY_WARP,"Friend warp scroll"]:
		return 8
	if name in [SHOP_PASS,STORAGE_PASS]:
		return 9
	if name.contains("EXP"):
		return 10
	return 11

func special_name(base: String, lv: int, rank: int, plus: int) -> String:
	return "Special|"+base+"|"+str(lv)+"|"+str(rank)+"|"+str(plus)

func special_data(name: String) -> Dictionary:
	var bits := name.split("|")
	if bits.size()!=5 or bits[0]!="Special":
		return {}
	var base := str(bits[1])
	var lv := int(bits[2])
	var rank := int(bits[3])
	var plus := int(bits[4])
	var category := 0 if TEST_WEAPONS.has(base) else 1 if not normal_armor_data(base).is_empty() else 2 if base in ["Normal Lv."+str(lv)+" Ring","Normal Lv."+str(lv)+" Necklace","Normal Lv."+str(lv)+" Bracelet"] else -1
	if category<0 or lv<1 or lv>OPEN_LEVEL_CAP or (category!=1 and (lv<10 or (lv%10!=0 and not (category==0 and lv in WEAPON_TIER_LEVELS)))) or rank<1 or rank>5 or plus<0 or plus>(15 if category==0 else 10) or name!=special_name(base,lv,rank,plus):
		return {}
	if category==1 and int(normal_armor_data(base)["level"])!=lv:
		return {}
	return {"base":base,"level":lv,"rank":rank,"plus":plus,"category":category}

func is_special_weapon(name: String) -> bool:
	return int(special_data(name).get("category",-1))==0

func weapon_data(name: String) -> Dictionary:
	if TEST_WEAPONS.has(name):
		return TEST_WEAPONS[name]
	return normal_equipment_data(name) if is_special_weapon(name) else normal_weapon_data(name)

func forge_drop(mob: Node3D, lv: int):
	if in_training_map or lv<1:
		return
	var boss := bool(mob.get_meta("is_boss",false))
	var elite := bool(mob.get_meta("is_elite",false))
	var t := armory_tier(lv)
	var level := int(ARMOR_LEVELS[t-1])
	var roll := randf()
	var rank := 0
	if boss:
		rank=5 if roll<(0.002 if t==4 else 0.008) else 4 if roll<0.04 else 3 if roll<0.14 else 0
	elif elite:
		rank=3 if roll<0.025 else 2 if roll<0.08 else 0
	else:
		rank=2 if roll<0.004 else 1 if roll<0.015 else 0
	if rank>0:
		var job := randi_range(1,4)
		var part := str(ARMOR_PARTS[randi_range(0,4)])
		if armory_available(job,gender,part,t):
			add_item_count(bag_items,special_name(normal_armor_name(job,level,part),level,rank,0),1)
	if lv>=10 and randf()<(0.08 if boss else 0.018 if elite else 0.003):
		var old_level := clampi(floori(float(lv)/10.0)*10,10,OPEN_LEVEL_CAP)
		var base := str(TEST_WEAPONS.keys().pick_random()) if randf()<0.5 else "Normal Lv."+str(old_level)+" "+str(ACCESSORY_PARTS.pick_random())
		if TEST_WEAPONS.has(base):
			old_level=int(WEAPON_TIER_LEVELS[mini(weapon_tier(lv),RELEASE_WEAPON_TIERS)-1])
		add_item_count(bag_items,special_name(base,old_level,1,0),1)
	if randf()<(0.5 if boss else 0.15 if elite else 0.02):
		add_item_count(bag_items,FORGE_TYPES[randi_range(0,2)]+" stone",1)
	if boss and randf()<0.08:
		add_item_count(bag_items,FORGE_TYPES[randi_range(0,2)]+" luck",1)
	if t==4:
		if boss and randf()<0.12:
			add_item_count(bag_items,"Legendary core",1)
		if (boss and randf()<0.4) or (elite and randf()<0.08):
			add_item_count(bag_items,"Boss soul fragment",1)
		if randf()<(0.6 if boss else 0.12 if elite else 0.006):
			add_item_count(bag_items,"Advanced crystal",1)

func forge_access() -> bool:
	return shop_base_access() and not in_training_map and shop_mode in [BLACKSMITH,CRAFTER] and shop_session==0 and not shop_cash and bag.visible and near_city_shop(shop_mode)

func forge_item_data(item: String) -> Dictionary:
	var d := special_data(item)
	if not d.is_empty():
		return d
	var armor := normal_armor_data(item)
	if armor.is_empty():
		return {}
	return {"base":item,"level":armor["level"],"rank":1,"plus":0,"category":1}

func forge_preview() -> Dictionary:
	if not bag_items.has(forge_primary) or item_bound(bag_items[forge_primary]):
		return {}
	var data := forge_item_data(item_name(bag_items[forge_primary]))
	if data.is_empty():
		return {}
	var c := int(data["category"])
	var rank := int(data["rank"])
	var plus := int(data["plus"])
	var lv := int(data["level"])
	var result := {"data":data,"stone":FORGE_TYPES[c]+" stone","protection":FORGE_TYPES[c]+" protection","luck":FORGE_TYPES[c]+" luck"}
	if forge_mode==0:
		var rates := WEAPON_RATE if c==0 else OTHER_RATE
		if plus>=rates.size():
			return {}
		result["chance"]=int(rates[plus])
		result["count"]=int((WEAPON_STONES if c==0 else OTHER_STONES)[plus])
		result["fee"]=lv*(plus+1)*10
	else:
		if (c==1 and armory_tier(lv)==4 and rank==4) or rank>=5 or forge_secondary==forge_primary or not bag_items.has(forge_secondary) or item_bound(bag_items[forge_secondary]):
			return {}
		var other := forge_item_data(item_name(bag_items[forge_secondary]))
		if other.is_empty() or other["base"]!=data["base"] or other["rank"]!=rank or other["level"]!=lv:
			return {}
		result["chance"]=int(CRAFT_RATE[rank-1])
		result["count"]=0
		result["fee"]=lv*100*int(CRAFT_FEE[rank-1])
	result["chance"]=mini(100,int(result["chance"])+(5 if forge_luck else 0))
	return result

func forge_attempt() -> bool:
	if not forge_access():
		return false
	var preview := forge_preview()
	if preview.is_empty() or gold<int(preview["fee"]):
		return false
	var next := bag_items.duplicate(true)
	if int(preview["count"])>0 and not take_named_amount(next,str(preview["stone"]),int(preview["count"])):
		return false
	if (forge_protect or forge_mode==1) and not take_named_amount(next,str(preview["protection"]),1):
		return false
	if forge_luck and not take_named_amount(next,str(preview["luck"]),1):
		return false
	var d: Dictionary=preview["data"]
	var base := str(d["base"])
	var lv := int(d["level"])
	var rank := int(d["rank"])
	var plus := int(d["plus"])
	var c := int(d["category"])
	var success := randf()*100.0<float(preview["chance"])
	if success:
		if forge_mode==0:
			next[forge_primary]=special_name(base,lv,rank,plus+1)
		else:
			var other := forge_item_data(item_name(next[forge_secondary]))
			next[forge_primary]=special_name(base,lv,rank+1,maxi(plus,int(other["plus"])))
			next.erase(forge_secondary)
		forge_notice="SUCCESS"
	elif not (forge_protect or forge_mode==1):
		if forge_mode==0:
			var target := plus+1
			if target>=(12 if c==0 else 8):
				next.erase(forge_primary)
				forge_notice="FAILED: destroyed"
			elif target>=(7 if c==0 else 5):
				next[forge_primary]=special_name(base,lv,rank,maxi(0,plus-1))
				forge_notice="FAILED: -1"
			else:
				forge_notice="FAILED: unchanged"
		else:
			next.erase(forge_secondary)
			forge_notice="FAILED: secondary lost"
	else:
		forge_notice="FAILED: protected; equipment unchanged"
	bag_items=next
	gold-=int(preview["fee"])
	forge_secondary=-1
	forge_protect=false
	forge_luck=false
	save_character_progress()
	draw_bag()
	return true

func draw_forge(p: Control):
	fixed_button(p,tr3("ตีบวก","Enhance","强化"),Vector2(16,78),Vector2(276,42),func(): forge_mode=0; forge_secondary=-1; draw_bag())
	fixed_button(p,tr3("คราฟเพิ่มขั้น","Craft rank","合成升阶"),Vector2(300,78),Vector2(276,42),func(): open_city_picker(CRAFTER))
	forge_mode=0
	label_at(p,tr3("เลือกอุปกรณ์พิเศษจากกระเป๋าด้านขวา","Select special equipment from the right bag","从右侧背包选择特殊装备"),Vector2(16,126),Vector2(560,38))
	var main := item_name(bag_items.get(forge_primary,""))
	var second := item_name(bag_items.get(forge_secondary,""))
	fixed_button(p,tr3("เลือกอุปกรณ์หลัก","Set primary","选择主装备")+" | "+forge_display(main),Vector2(16,168),Vector2(560,52),func():
		if bag_items.has(selected) and not forge_item_data(item_name(bag_items[selected])).is_empty():
			forge_primary=selected
			forge_secondary=-1
			draw_bag())
	if forge_mode==1:
		fixed_button(p,tr3("เลือกอุปกรณ์ที่สอง","Set secondary","选择副装备")+" | "+forge_display(second),Vector2(16,226),Vector2(560,44),func():
			if selected!=forge_primary and bag_items.has(selected) and not forge_item_data(item_name(bag_items[selected])).is_empty():
				forge_secondary=selected
				draw_bag())
	var protect := CheckBox.new()
	protect.text=tr3("ใช้ใบกันแตก","Use protection","使用保护券")
	protect.button_pressed=forge_protect
	protect.toggled.connect(func(on): forge_protect=on; draw_bag())
	at(p,protect,Vector2(16,280),Vector2(270,40))
	var luck := CheckBox.new()
	luck.text=tr3("ใช้ใบเพิ่มโชค","Use luck","使用幸运券")
	luck.button_pressed=forge_luck
	luck.toggled.connect(func(on): forge_luck=on; draw_bag())
	at(p,luck,Vector2(300,280),Vector2(270,40))
	var preview := forge_preview()
	var detail := tr3("ต้องใช้อุปกรณ์พิเศษที่ตรงเงื่อนไข","Matching special gear required","需要符合条件的特殊装备")
	if not preview.is_empty():
		detail=str(preview["chance"])+"% | "+str(preview["fee"])+" G\n"+str(preview["stone"])+" x"+str(preview["count"])+" ("+str(item_total(bag_items,str(preview["stone"])))+")\n"+str(preview["protection"])+" ("+str(item_total(bag_items,str(preview["protection"])))+") | "+str(preview["luck"])+" ("+str(item_total(bag_items,str(preview["luck"])))+")"
	label_at(p,detail,Vector2(16,330),Vector2(560,114))
	label_at(p,forge_notice,Vector2(16,452),Vector2(560,42))
	var btn := fixed_button(p,tr3("ยืนยัน","Confirm","确认"),Vector2(16,554),Vector2(560,44),func(): social_confirm(tr3("ยืนยันใช้เงินและวัตถุดิบ?","Consume gold and materials?","确认消耗金币与材料？"),func(): forge_attempt()))
	btn.disabled=preview.is_empty() or not forge_access() or gold<int(preview.get("fee",0))

func forge_display(name: String) -> String:
	var d := forge_item_data(name)
	return str(d["base"])+" R"+str(d["rank"])+" +"+str(d["plus"]) if not d.is_empty() else name


func potion_value(key: String) -> float:
	var pots: Dictionary=survival.get("potions",{})
	var record: Dictionary=pots.get(key,{})
	return float(record.get("value",0.0)) if float(record.get("remaining",0.0))>0.0 else 0.0

func usable_consumable(name: String) -> bool:
	if growth_food_index(name)>=0:
		return true
	if name in ["HP potion","MP potion","EXP x2 30m",HUNT_SCROLL]:
		return true
	for row in POTION_STOCK:
		if name==str(row[0]):
			return true
		for h in [1,3,5,24]:
			if name==str(row[0])+" "+str(h)+"h":
				return true
	for mult in [2,3,5]:
		for h in ([1,2,5,10,24] if mult==5 else [1,2,5,10]):
			if name=="EXP x"+str(mult)+" "+str(h)+"h":
				return true
	return false

func use_consumable(index: int) -> bool:
	if not active or player_dead or trade_active or not bag_items.has(index):
		return false
	var name := item_name(bag_items[index])
	if growth_food_index(name)>=0:
		return eat_growth_food(index)
	if not usable_consumable(name):
		return false
	if name==HUNT_SCROLL:
		if int(hunt_data.get("tutorial",0))<2 or character_level<20:
			return false
		bag.hide()
		shop_mode=-1
		quest_page_tab=2
		open_hud_menu(1)
		return true
	if name in ["HP potion","MP potion"]:
		if float(survival.get("heal_cd",0.0))>0.0 or (combat_health>=max_health() if name=="HP potion" else combat_energy>=max_mana()):
			return false
		if not take_item_count(bag_items,index,1):
			return false
		survival["heal_cd"]=5.0
		if name=="HP potion":
			combat_health=minf(max_health(),combat_health+max_health()*0.25)
		else:
			combat_energy=minf(max_mana(),combat_energy+max_mana()*0.25)
	elif name=="Robot boost 1h":
		if not bool(survival.get("robot",false)) or not take_item_count(bag_items,index,1):
			return false
		survival["robot_buff"]=float(survival.get("robot_buff",0.0))+3600.0
	elif name.begins_with("EXP x"):
		var bits := name.split(" ")
		var mult := int(bits[1].substr(1))
		var duration := 1800 if bits[2]=="30m" else int(bits[2].trim_suffix("h"))*3600
		var remaining := float(survival.get("exp_remaining",0.0))
		if remaining>0.0 and int(survival.get("exp_multiplier",1))!=mult:
			combat_message(tr3("ยังมีใบ EXP ระดับอื่นทำงานอยู่","A different EXP multiplier is active","其他经验倍率仍有效"))
			return false
		if not take_item_count(bag_items,index,1):
			return false
		survival["exp_multiplier"]=mult
		survival["exp_remaining"]=remaining+duration
	else:
		for row in POTION_STOCK:
			var prefix := str(row[0])
			if name!=prefix and not name.begins_with(prefix+" "):
				continue
			var duration := 1800 if name==prefix else int(name.substr(prefix.length()+1).trim_suffix("h"))*3600
			if not take_item_count(bag_items,index,1):
				return false
			var pots: Dictionary=survival.get("potions",{})
			var key := str(row[2])
			var old: Dictionary=pots.get(key,{})
			pots[key]={"value":int(row[3]),"remaining":float(old.get("remaining",0.0))+duration}
			survival["potions"]=pots
			break
	save_character_progress()
	draw_bag()
	return true


# Endgame equipment budget, independent of meshes and temporary buffs.
# Only the class's principal attack is budgeted to six times naked attack.
func naked_power_at(level: int, job: int = 1) -> Dictionary:
	var str_delta := core_attribute("STR",level,job)-10.0
	var sta_delta := core_attribute("STA",level,job)-10.0
	var int_delta := core_attribute("INT",level,job)-10.0
	return {"HP":100.0+sta_delta*4.0,"MP":100.0+int_delta*3.0,"ATK":5.0+roundi(str_delta*0.2),"CHEM_ATK":5.0+roundi(int_delta*0.2),"DEF":floorf(sta_delta*0.2),"CHEM_DEF":floorf(int_delta*0.15)}

func full_gear_budget(level: int, job: int = 1) -> Dictionary:
	var base := naked_power_at(level,job)
	for key in base.keys():
		base[key]=float(base[key])*(ENDGAME_GEAR_POWER-1.0)
	return base

# A rank or enhancement contributes to the total gear budget, not a hard cap on HP or ATK.
func gear_quality_bonus(rank: int, plus: int, category: int) -> float:
	var quality := float(GEAR_QUALITY_BONUS[clampi(rank,0,5)])
	if rank==0:
		return quality
	var maximum := 15 if category==0 else 10
	return quality*(1.0+0.8*float(clampi(plus,0,maximum))/float(maximum))

func gear_budget_stats(level: int, job: int, category: int, rank: int, plus: int) -> Dictionary:
	var b := naked_power_at(level,job)
	var q := gear_quality_bonus(rank,plus,category)
	var stats: Dictionary={}
	if category==0:
		var key := "CHEM_ATK" if job==3 else "ATK"
		stats[key]=float(b[key])*0.8*q
	elif category==1:
		stats={"HP":float(b["HP"])*0.8/5.0*q,"MP":float(b["MP"])*0.7/5.0*q,"DEF":float(b["DEF"])*0.9/5.0*q,"CHEM_DEF":float(b["CHEM_DEF"])*0.9/5.0*q}
	else:
		stats={"HP":float(b["HP"])*0.2/3.0*q,"MP":float(b["MP"])*0.3/3.0*q,"ATK":float(b["ATK"])*0.2/3.0*q,"CHEM_ATK":float(b["CHEM_ATK"])*0.2/3.0*q,"DEF":float(b["DEF"])*0.1/3.0*q,"CHEM_DEF":float(b["CHEM_DEF"])*0.1/3.0*q}
	# Secondary ratings grow with level, favor class play style but share common caps.
	var scale := float(level)/float(MAX_CHARACTER_LEVEL)*q/9.0
	if category==0:
		match job:
			1: stats.merge({"ATK_SPEED":110.0*scale,"CRIT_RATE":15.0*scale,"CRIT_DMG":30.0*scale,"CDR":8.0*scale})
			2: stats.merge({"ATK_SPEED":35.0*scale,"CRIT_RATE":65.0*scale,"CRIT_DMG":190.0*scale,"CDR":10.0*scale})
			3: stats.merge({"ATK_SPEED":8.0*scale,"CRIT_RATE":8.0*scale,"CRIT_DMG":20.0*scale,"CDR":55.0*scale})
			4: stats.merge({"ATK_SPEED":12.0*scale,"CRIT_RATE":8.0*scale,"CRIT_DMG":20.0*scale,"CDR":65.0*scale})
	elif category==1:
		stats.merge({"BLOCK_RATE":4.0*scale,"RESISTANCE":5.0*scale,"DAMAGE_REDUCTION":3.0*scale})
	else:
		stats.merge({"ATK_SPEED":8.0*scale,"CRIT_RATE":5.0*scale,"CRIT_DMG":20.0*scale,"CDR":6.0*scale,"PEN_PCT":12.0*scale,"CHEM_PEN_PCT":12.0*scale,"LIFESTEAL":2.0*scale,"REFLECT":1.0*scale,"SPEED":5.0*scale})
	return stats

const WEAPON_TIER_LEVELS := [10,28,46,64,82,100,120,140,160,180]
const WEAPON_TIER_ATTACK := [18,25,33,42,52,63,75,88,102,117]
const RELEASE_WEAPON_TIERS := 6

func weapon_tier(level:int)->int:
	var tier:=1
	for i in range(1,WEAPON_TIER_LEVELS.size()):
		if level<int(WEAPON_TIER_LEVELS[i]):
			break
		tier=i+1
	return tier

func normal_weapon_name(base: String, level: int) -> String:
	return "Normal weapon|"+base+"|"+str(level)

func normal_weapon_data(name: String) -> Dictionary:
	var bits := name.split("|")
	if bits.size()!=3 or bits[0]!="Normal weapon" or not TEST_WEAPONS.has(bits[1]):
		return {}
	var level := int(bits[2])
	if level<10 or level>MAX_CHARACTER_LEVEL or (level%10!=0 and not level in WEAPON_TIER_LEVELS) or name!=normal_weapon_name(bits[1],level):
		return {}
	var data: Dictionary=TEST_WEAPONS[bits[1]].duplicate(true)
	data.merge(gear_budget_stats(level,int(data["job"]),0,0,0),true)
	data["slot"]="Right weapon"
	data["level"]=level
	var key:="CHEM_ATK" if int(data.job)==3 else "ATK"
	data[key]=maxf(float(data.get(key,0.0)),float(WEAPON_TIER_ATTACK[weapon_tier(level)-1]))
	return data

func reference_mob_profile(level: int, kind: String) -> Dictionary:
	# Fixed reference equipment and rotation assumptions, never reads current player gear.
	var b := naked_power_at(level)
	var reference_attack := float(b["ATK"])*2.0
	var reference_dps := reference_attack/REFERENCE_ATTACK_INTERVAL*1.35
	var def := float(b["DEF"])*0.7
	var seconds := 8.0
	var hit := float(b["HP"])*0.07
	match kind:
		"elite":
			seconds=45.0
			def*=1.25
			hit*=2.0
		"boss":
			seconds=300.0
			def*=1.5
			hit*=3.0
		"world_boss":
			seconds=900.0*5.0
			def*=1.5
			hit*=4.0
	return {"hp":maxi(1,roundi(reference_dps*100.0/(100.0+def)*seconds)),"def":def,"damage":maxi(1,roundi(hit))}

# Main quest faction selection, persisted per character. Network membership is not implemented in offline prototype.
func draw_faction_quest(list: VBoxContainer):
	if not character_faction.is_empty():
		social_label(list,tr3("ฝ่ายของคุณ: ","Your faction: ","你的阵营：")+character_faction)
		return
	social_label(list,tr3("[Lv.18] เควสหลัก: เลือกฝ่าย · พบหัวหน้าค่าย","[Lv.18] Main quest: choose faction · Camp leader","[18级] 主线：选择阵营 · 营地队长"))
	social_label(list,tr3("Eden: ฟื้นฟูมนุษยชาติ | Hades: วิวัฒนาการเพื่ออยู่รอด","Eden: restore humanity | Hades: evolve to survive","Eden：恢复人类 | Hades：进化求生"))
	for faction in ["Eden","Hades"]:
		social_button(list,faction,func(): social_confirm(tr3("ยืนยันเลือกฝ่ายถาวร ","Confirm permanent faction ","确认永久阵营 ")+faction,func(): choose_faction(faction)),character_level<FACTION_UNLOCK_LEVEL or not core_access())

func choose_faction(faction: String):
	if character_job==0 or character_level<FACTION_UNLOCK_LEVEL or not core_access() or not character_faction.is_empty() or not faction in ["Eden","Hades"]:
		return
	character_faction=faction
	save_character_progress()
	refresh_hud_profile()
	draw_hud_menu()


# Offline hunt prototype; production requires authoritative server identity,
# clock, RNG, purchases and kill validation.
func hunt_reset_day():
	var today := floori((Time.get_unix_time_from_system()+25200.0)/86400.0)
	if today<=int(hunt_data.get("day",-1)):
		return
	hunt_data["day"]=today
	hunt_data["done"]=0
	hunt_data["rolls"]=0
	hunt_data["online"]=0.0
	hunt_data["claimed"]=[]
	var q: Dictionary=hunt_data.get("daily",{})
	if not bool(q.get("accepted",false)):
		hunt_data.erase("daily")
	save_character_progress()

func hunt_tick(delta: float):
	hunt_reset_day()
	if not gm_sandbox_mode and not progression_debug_override:
		hunt_data["online"]=minf(3600.0,float(hunt_data.get("online",0.0))+delta)
		hunt_clock+=delta
		if hunt_clock>=10.0:
			hunt_clock=0.0
			save_character_progress()
	if character_level>=10 and int(hunt_data.get("done",0))<3 and not hunt_data.has("daily"):
		hunt_data["daily"]=new_hunt("daily")
		save_character_progress()
	if not in_training_map and not player_dead and is_instance_valid(field_map) and not is_instance_valid(main_city_ground):
		for mode in ["special","daily"]:
			var q: Dictionary=hunt_data.get(mode,{})
			if bool(q.get("accepted",false)) and int(q.get("kills",0))>=hunt_goal(q) and not is_instance_valid(hunt_bosses.get(mode)):
				spawn_hunt_boss(mode,q)

func hunt_tier(mode: String) -> int:
	var weights: Array=DAILY_WEIGHTS if mode=="daily" else SPECIAL_WEIGHTS
	var value := randf()*100.0
	var total := 0.0
	for i in range(weights.size()):
		total+=float(weights[i])
		if value<total:
			return i+5
	return weights.size()+4

func special_hunt_goal(lv: int, tutorial: bool = false) -> int:
	if tutorial:
		return 5
	return int(SPECIAL_HUNT_KILLS_BY_BAND[clampi(ceili(float(lv)/10.0)-1,0,9)])

func hunt_goal(q: Dictionary) -> int:
	# Keep old saved offers and accepted hunts at 20; never change a live target.
	return clampi(int(q.get("goal",HUNT_KILLS)),5,100)

func new_hunt(mode: String) -> Dictionary:
	var level := progression_mob_level(character_level) if mode=="special" else clampi(floori(float(character_level+2)/10.0)*10,10,100)
	var goal := special_hunt_goal(character_level,int(hunt_data.get("tutorial",0))==2) if mode=="special" else HUNT_KILLS
	return {"level":level,"kind":floori(float(level)/10.0)-1,"tier":hunt_tier(mode),"kills":0,"goal":goal,"accepted":false}

func hunt_text(mode: String) -> String:
	var q: Dictionary=hunt_data.get(mode,{})
	if mode=="special" and int(hunt_data.get("tutorial",0))<2:
		return tr3("ปลดล็อกเควสหลัก Lv.20","Unlock main quest Lv.20","20级主线解锁")
	if mode=="daily" and character_level<10:
		return "Lv.10"
	if mode=="daily" and int(hunt_data.get("done",0))>=3:
		return "3/3 · "+tr3("ครบโควต้า","Quota complete","次数已满")
	if q.is_empty():
		return tr3("ยังไม่เปิดภารกิจ","No mission yet","尚未开启任务")
	var desc := str(q.get("tier",5))+" ★ · Zombie "+str(int(q.get("kind",0))+1)+" Lv."+str(q.get("level",10))
	if bool(q.get("accepted",false)):
		desc+="\n"+(tr3("กำจัดบอสเควส","Defeat quest boss","击败任务首领") if int(q.get("kills",0))>=hunt_goal(q) else str(q.get("kills",0))+"/"+str(hunt_goal(q)))
	else:
		desc+=" · "+str(hunt_goal(q))+" "+tr3("ตัว","kills","只")
	return desc

func hunt_can_roll(mode: String) -> bool:
	var q: Dictionary=hunt_data.get(mode,{})
	if not active or player_dead or trade_active or bool(q.get("accepted",false)):
		return false
	if mode=="special":
		return character_level>=20 and int(hunt_data.get("tutorial",0))>=2 and (int(hunt_data.get("charges",0))>0 or item_total(bag_items,HUNT_SCROLL)>0)
	return character_level>=10 and int(hunt_data.get("done",0))<3 and int(hunt_data.get("rolls",0))<5

func hunt_roll(mode: String):
	if not hunt_can_roll(mode):
		return
	if mode=="special":
		var charges := int(hunt_data.get("charges",0))
		if charges<=0:
			if not consume_named_item(HUNT_SCROLL):
				return
			charges=10
		hunt_data["charges"]=charges-1
	else:
		hunt_data["rolls"]=int(hunt_data.get("rolls",0))+1
	var q: Dictionary=hunt_data.get(mode,{})
	if q.is_empty():
		q=new_hunt(mode)
	else:
		q["tier"]=hunt_tier(mode)
	hunt_data[mode]=q
	save_character_progress()
	draw_hud_menu()

func hunt_request_roll(mode: String):
	if not hunt_can_roll(mode):
		return
	var q: Dictionary=hunt_data.get(mode,{})
	var stars := int(q.get("tier",0))
	if stars>=8:
		social_confirm(str(stars)+" ★ · "+tr3("สุ่มใหม่อาจได้สีต่ำกว่าเดิม ยืนยันหรือไม่?","Reroll may lower the tier. Confirm?","重抽可能降低星级，确认？"),func(): hunt_roll(mode))
	else:
		hunt_roll(mode)

func hunt_accept(mode: String):
	var q: Dictionary=hunt_data.get(mode,{})
	if not active or player_dead or trade_active or q.is_empty() or bool(q.get("accepted",false)):
		return
	if mode=="special" and (character_level<20 or int(hunt_data.get("tutorial",0))<2):
		return
	if mode=="daily" and (character_level<10 or int(hunt_data.get("done",0))>=3):
		return
	q["accepted"]=true
	hunt_data[mode]=q
	save_character_progress()
	draw_hud_menu()

func advance_hunt(mob: Node3D):
	if in_training_map or bool(mob.get_meta("practice",false)) or bool(mob.get_meta("is_elite",false)) or bool(mob.get_meta("is_boss",false)):
		return
	for mode in ["special","daily"]:
		var q: Dictionary=hunt_data.get(mode,{})
		if bool(q.get("accepted",false)) and int(q.get("kind",-1))==int(mob.get_meta("hunt_kind",-2)) and int(q.get("kills",0))<hunt_goal(q):
			q["kills"]=int(q.get("kills",0))+1
			q["pos"]=[mob.position.x,mob.position.z]
			hunt_data[mode]=q

func spawn_hunt_boss(mode: String,q: Dictionary):
	var kind := int(q.get("kind",0))
	var pos: Array=q.get("pos",[22.0,22.0])
	var point := Vector3(float(pos[0]),0,float(pos[1]))
	if mode=="special":
		point+=Vector3(3,0,0)
	var old_world := world
	world=field_map
	spawn_mob(point,kind,1.35)
	world=old_world
	var mob: Node3D=combat_mobs.back()
	var profile := reference_mob_profile(int(q.get("level",10)),"normal")
	var hp := roundi(float(profile["hp"])*1.2)
	mob.set_meta("max_hp",hp)
	mob.set_meta("hp",hp)
	mob.set_meta("base_def",float(profile["def"])*1.2)
	mob.set_meta("chem_def",float(profile["def"])*1.2)
	mob.set_meta("attack_damage",roundi(float(profile["damage"])*1.2))
	mob.set_meta("is_elite",false)
	mob.set_meta("is_boss",false)
	mob.set_meta("quest_hunt",mode)
	var stars := clampi(int(q.get("tier",5)),5,15)
	var title := ("Special Hunt" if mode=="special" else "Hunt")+" "+str(stars)+" ★"
	mob.set_meta("title",title)
	var label := mob.get_node_or_null("CombatHP") as Label3D
	if label:
		label.text=title+" "+str(hp)+"/"+str(hp)
		label.modulate=Color(HUNT_COLORS[stars-5])
	hunt_bosses[mode]=mob

func finish_hunt(mob: Node3D):
	var mode := str(mob.get_meta("quest_hunt",""))
	var q: Dictionary=hunt_data.get(mode,{})
	if not bool(q.get("accepted",false)) or hunt_bosses.get(mode)!=mob:
		return
	var reward := (25+5*int(q.get("level",10)))*int(q.get("tier",5))
	hunt_data.erase(mode)
	hunt_bosses.erase(mode)
	if mode=="daily":
		hunt_data["done"]=mini(3,int(hunt_data.get("done",0))+1)
	elif int(hunt_data.get("tutorial",0))==2:
		hunt_data["tutorial"]=3
	combat_mobs.erase(mob)
	if combat_target==mob:
		combat_target=null
	clear_mob_windup(mob)
	mob.hide()
	mob.queue_free()
	grant_exp(reward,false)
	save_character_progress()

func draw_hunt_page(list: VBoxContainer,mode: String):
	hunt_reset_day()
	var q: Dictionary=hunt_data.get(mode,{})
	social_label(list,hunt_text(mode))
	if mode=="daily":
		social_label(list,str(hunt_data.get("done",0))+"/3 · "+tr3("สุ่มฟรีคงเหลือ ","Free rerolls left ","剩余免费重抽 ")+str(5-int(hunt_data.get("rolls",0))))
		social_label(list,tr3("สุ่มเพิ่มหลังหมดสิทธิ์: ยังไม่เปิด","Paid rerolls: not enabled yet","付费重抽尚未开放"))
	else:
		social_label(list,tr3("สิทธิ์ในใบที่เปิดแล้ว ","Loaded permit charges ","当前狩猎券次数 ")+str(hunt_data.get("charges",0))+"/10 · "+str(item_total(bag_items,HUNT_SCROLL))+" permit")
	if not q.is_empty():
		var tier := int(q.get("tier",5))
		var label := social_label(list,"EXP ×"+str(tier)+" · "+str(tier)+" ★ · "+str(hunt_goal(q))+" kills")
		label.add_theme_color_override("font_color",Color(HUNT_COLORS[tier-5]))
	social_label(list,tr3("อัตราสุ่ม (%)","Roll odds (%)","抽取概率 (%)")+": "+str(DAILY_WEIGHTS if mode=="daily" else SPECIAL_WEIGHTS))
	social_button(list,tr3("เปิด/สุ่มสี (-1)","Open / reroll (-1)","开启 / 重抽 (-1)"),func(): hunt_request_roll(mode),not hunt_can_roll(mode))
	social_button(list,tr3("รับภารกิจ","Accept","接受任务"),func(): hunt_accept(mode),q.is_empty() or bool(q.get("accepted",false)))
	social_button(list,tr3("นำทางไปเป้าหมาย","Navigate to target","前往目标"),func(): hunt_navigate(mode),not bool(q.get("accepted",false)))

func hunt_navigate(mode: String):
	var q: Dictionary=hunt_data.get(mode,{})
	if in_training_map or not bool(q.get("accepted",false)):
		return
	var best: Node3D=null
	var distance := INF
	for mob in combat_mobs:
		if not is_live_mob(mob):
			continue
		if int(q.get("kills",0))>=hunt_goal(q):
			if mob!=hunt_bosses.get(mode):
				continue
		elif mob.has_meta("quest_hunt") or bool(mob.get_meta("is_elite",false)) or bool(mob.get_meta("is_boss",false)) or int(mob.get_meta("hunt_kind",-1))!=int(q.get("kind",-2)):
			continue
		var d := player.position.distance_squared_to(mob.position)
		if d<distance:
			distance=d
			best=mob
	if is_instance_valid(best):
		close_hud_menu()
		set_tracker_focus(false)
		select_world_target(best)
		pointer_destination=best.position
		pointer_move_active=true

func draw_hunt_tutorial(list: VBoxContainer):
	var stage := int(hunt_data.get("tutorial",0))
	social_label(list,tr3("[Lv.20] เรียนรู้เควสล่าพิเศษ","[Lv.20] Learn special hunt","[20级] 特别狩猎教学"))
	if stage==0:
		social_button(list,tr3("เริ่มฝึก","Begin tutorial","开始教学"),func(): hunt_data["tutorial"]=1; save_character_progress(); draw_hud_menu(),character_level<20 or not core_access())
	elif stage==1:
		social_label(list,tr3("ไปร้านไอเทม ดูใบภารกิจ ราคา 5,000 Gold (ทดสอบ)","Visit item merchant. Permit costs 5,000 Gold (test)","前往道具商人，测试价5000金币"))
		social_button(list,tr3("นำทางไปร้าน","Go to shop","前往商店"),func(): open_city_picker(2))
		social_button(list,tr3("รับใบทดลองผูกตัวละคร","Claim bound trial permit","领取绑定试用券"),claim_hunt_trial,not bool(hunt_data.get("visited",false)))
	elif stage==2:
		social_label(list,tr3("ใช้ใบภารกิจ สุ่มสี รับเควส ฆ่ามอนและบอสให้ครบ","Use permit, reroll, accept, defeat mobs and boss","使用任务券、抽色、接受并击杀首领"))
		social_button(list,tr3("เปิดเควสล่าพิเศษ","Open special hunt","打开特别狩猎"),func(): quest_page_tab=2; draw_hud_menu())
	else:
		social_label(list,tr3("ฝึกสำเร็จ ✓","Tutorial complete ✓","教学完成 ✓"))

func claim_hunt_trial():
	if int(hunt_data.get("tutorial",0))!=1 or not bool(hunt_data.get("visited",false)) or character_level<20:
		return
	if not add_item_count(bag_items,{"item":HUNT_SCROLL,"stackable":true,"character_bound":true},1):
		return
	hunt_data["tutorial"]=2
	save_character_progress()
	draw_hud_menu()

func draw_online_rewards(list: VBoxContainer):
	hunt_reset_day()
	var seconds := float(hunt_data.get("online",0.0))
	var claimed: Array=hunt_data.get("claimed",[])
	social_label(list,str(floori(seconds/60.0))+"/60 min · "+tr3("ผูกตัวละคร","Character bound","角色绑定"))
	for i in range(6):
		social_button(list,str((i+1)*10)+" min · "+ONLINE_REWARDS[i]+(" ✓" if claimed.has(i) else ""),func(): claim_online(i),gm_sandbox_mode or progression_debug_override or seconds<(i+1)*600 or claimed.has(i))

func claim_online(index: int):
	hunt_reset_day()
	if index<0 or index>=6 or gm_sandbox_mode or progression_debug_override or not active or player_dead or trade_active or float(hunt_data.get("online",0.0))<(index+1)*600:
		return
	var claimed: Array=hunt_data.get("claimed",[])
	if claimed.has(index):
		return
	if not add_item_count(bag_items,{"item":ONLINE_REWARDS[index],"stackable":true,"character_bound":true},1):
		return
	claimed.append(index)
	hunt_data["claimed"]=claimed
	save_character_progress()
	draw_hud_menu()


func quest_branch_name(branch: int) -> String:
	if branch<0:
		return tr3("ยังไม่กำหนดสาย","Unassigned","未选路线")
	return tr3("AoE · โจมตีหมู่","AoE · Area attack","AoE · 群攻") if branch==0 else tr3("Single · โจมตีเดี่ยว","Single · Single target","Single · 单体")

func quest_weapon_key(job: int,branch: int) -> String:
	for key in TEST_WEAPONS:
		if int(TEST_WEAPONS[key]["job"])==job and int(TEST_WEAPONS[key]["branch"])==branch:
			return str(key)
	return ""

func quest_weapon_preview(parent: Node,job: int,branch: int):
	var key := quest_weapon_key(job,branch)
	var data: Dictionary=TEST_WEAPONS[key]
	var shapes: Array=[
		['<path d="M10 65 L68 10 L85 5 L80 22 L27 76 L35 84 L27 92 L7 72 Z"/>','<path d="M5 65 L45 10 L55 5 L50 20 L15 77 Z M40 75 L80 20 L90 15 L85 30 L50 87 Z"/>'],
		['<path d="M5 30 H60 V20 H87 V45 H60 V55 H45 L36 75 H22 L30 55 H5 Z"/>','<path d="M5 35 H65 V38 H95 V45 H65 V50 H45 L35 70 H24 L30 50 H5 Z M25 22 H55 V29 H25 Z"/>'],
		['<path d="M13 87L62 34L49 24L54 9L65 24L82 8L90 16L75 31L90 30L82 43L68 41L20 91Z"/>','<path d="M20 90L64 37L60 22L86 5L80 32L70 42L27 91Z"/>'],
		['<path d="M37 25 H55 V90 H37 Z M5 8 H88 V42 H5 Z"/>','<rect x="5" y="27" width="36" height="45" rx="8"/><rect x="55" y="27" width="36" height="45" rx="8"/><path d="M9 20 H37 V38 H9 Z M59 20 H87 V38 H59 Z"/>']
	]
	var color: String=["#d64b48","#9867d9","#72ba59","#e2ad43"][job-1]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 96 96"><g fill="'+color+'" stroke="#f2f2f2" stroke-width="2">'+str(shapes[job-1][branch])+'</g></svg>'
	var img := Image.new()
	var row := HBoxContainer.new()
	parent.add_child(row)
	if img.load_svg_from_string(svg)==OK:
		var pic := TextureRect.new()
		pic.texture=ImageTexture.create_from_image(img)
		pic.custom_minimum_size=Vector2(64,64)
		pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(pic)
	var detail := VBoxContainer.new()
	detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(detail)
	social_label(detail,quest_branch_name(branch)+" · "+str(data["names"][bag_lang]))
	social_label(detail,tr3("ระยะโจมตี ","Range ","射程 ")+str(data["range"])+" m · "+tr3("รัศมี ","Radius ","范围 ")+str(data["radius"])+" m")
	social_label(detail,tr3("ฟาร์มกลุ่ม / คุมพื้นที่","Farm groups / control areas","群怪与控场") if branch==0 else tr3("ล่าบอส / เน้นเป้าหมายใน PvP","Boss hunts / focused PvP","首领与单体PvP"))

func draw_job_selection(list: VBoxContainer):
	var blocked := character_level<10 or not core_access()
	social_label(list,tr3("เลือกได้ทันที ไม่ต้องฆ่ามอนหรือทดสอบบังคับ","Choose immediately; no mandatory combat or trial","直接选择，无需击杀或强制试炼"))
	if quest_preview_job==0:
		social_label(list,tr3("ขั้น 1/2 · เลือกอาชีพจาก 4 อาชีพ (8 รูปแบบ)","Step 1/2 · 4 classes (8 paths)","第1/2步 · 4职业（8路线）"))
		for job in range(1,5):
			social_label(list,str(CORE_JOB_NAMES[job]))
			quest_weapon_preview(list,job,0)
			quest_weapon_preview(list,job,1)
			social_button(list,tr3("เลือก ","Choose ","选择 ")+str(CORE_JOB_NAMES[job]),func(): quest_preview_job=job; quest_preview_branch=-1; draw_hud_menu(),blocked)
	else:
		social_label(list,tr3("ขั้น 2/2 · เลือกสายและอาวุธ","Step 2/2 · Select path and weapon","第2/2步 · 选择路线和武器")+" · "+str(CORE_JOB_NAMES[quest_preview_job]))
		for branch in range(2):
			quest_weapon_preview(list,quest_preview_job,branch)
			social_button(list,("✓ " if quest_preview_branch==branch else "")+quest_branch_name(branch),func(): quest_preview_branch=branch; draw_hud_menu(),blocked)
		if quest_preview_branch>=0:
			social_label(list,tr3("ยืนยันแล้วจะได้รับและสวมอาวุธทันที พร้อมปลดล็อกเลเวลต่อ","Confirm to equip starter weapon and unlock leveling","确认后装备初始武器并解锁升级"))
			social_button(list,tr3("ยืนยันเปลี่ยนอาชีพ","Confirm class change","确认转职"),func(): choose_character_job(quest_preview_job,quest_preview_branch),blocked)
		social_button(list,tr3("ย้อนกลับเลือกอาชีพ","Back to classes","返回职业选择"),func(): quest_preview_job=0; quest_preview_branch=-1; draw_hud_menu())

func phase_craft_ready(index: int) -> bool:
	if not forge_access() or shop_mode!=CRAFTER or character_level<76 or not bag_items.has(index) or item_bound(bag_items[index]) or gold<LEGENDARY_FEE:
		return false
	var d := special_data(item_name(bag_items[index]))
	if int(d.get("category",-1))!=1 or int(d.get("rank",0))!=4 or armory_tier(int(d.get("level",1)))!=4 or int(d.get("plus",-1))!=0:
		return false
	for name in LEGENDARY_MATERIALS:
		if item_total(bag_items,str(name))<int(LEGENDARY_MATERIALS[name]):
			return false
	return true

func phase_craft_legendary(index: int) -> bool:
	if not phase_craft_ready(index):
		return false
	var d := special_data(item_name(bag_items[index]))
	var next := bag_items.duplicate(true)
	for name in LEGENDARY_MATERIALS:
		if not take_named_amount(next,str(name),int(LEGENDARY_MATERIALS[name])):
			return false
	next[index]=special_name(str(d["base"]),int(d["level"]),5,0)
	bag_items=next
	gold-=LEGENDARY_FEE
	forge_notice="คราฟต์สำเร็จ / SUCCESS"
	save_character_progress()
	draw_bag()
	return true

func phase_salvage(index: int) -> bool:
	if not forge_access() or shop_mode!=CRAFTER or not bag_items.has(index) or item_bound(bag_items[index]):
		return false
	var item := item_name(bag_items[index])
	var d := visual_armor_data(item)
	if d.is_empty():
		return false
	var rank := int(special_data(item).get("rank",1))
	var next := bag_items.duplicate(true)
	next.erase(index)
	if not add_item_count(next,"Armor salvage T"+str(armory_tier(int(d["level"]))),int(ARMOR_SALVAGE[rank-1])):
		return false
	bag_items=next
	selected=-1
	forge_notice="ย่อยชุดสำเร็จ / SALVAGED"
	save_character_progress()
	draw_bag()
	return true

func draw_phase_crafter(p: Control):
	fixed_button(p,"คราฟต์แดงขั้น 4",Vector2(16,78),Vector2(276,42),func(): forge_mode=0; draw_bag())
	fixed_button(p,"เลื่อนคลาสทั่วไป",Vector2(300,78),Vector2(276,42),func(): forge_mode=1; draw_bag())
	if forge_mode==1:
		draw_phase_rank(p)
		return
	var item := item_name(bag_items.get(selected,""))
	var d := special_data(item)
	var eligible := int(d.get("category",-1))==1 and int(d.get("rank",0))==4 and armory_tier(int(d.get("level",1)))==4 and int(d.get("plus",-1))==0
	label_at(p,"เลือกชุดส้มขั้น 4 +0 ในกระเป๋าด้านขวา",Vector2(16,128),Vector2(560,36))
	label_at(p,item_display_name(item),Vector2(16,165),Vector2(560,38))
	var y := 210
	for name in LEGENDARY_MATERIALS:
		var need := int(LEGENDARY_MATERIALS[name])
		var have := item_total(bag_items,str(name))
		var names := {"Legendary core":"แกนพลังตำนาน","Boss soul fragment":"เศษวิญญาณบอส","Advanced crystal":"ผลึกพลังขั้นสูง","Armor salvage T4":"วัตถุดิบย่อยขั้น 4","Armor protection":"ใบกันแตก"}
		var l := label_at(p,str(names[name])+"  "+str(have)+"/"+str(need),Vector2(16,y),Vector2(560,34))
		l.add_theme_color_override("font_color",Color("#187a3d") if have>=need else Color("#a22e2e"))
		y+=35
	label_at(p,"เงิน 8,000,000 | สำเร็จ 100% | Lv.76+",Vector2(16,390),Vector2(560,38))
	var idx := selected
	var b := fixed_button(p,"คราฟต์ชุดแดง",Vector2(16,436),Vector2(560,44),func(): social_confirm("ยืนยันคราฟต์และใช้ใบกันแตก 1 ใบ?",func(): phase_craft_legendary(idx)))
	b.disabled=not eligible or not phase_craft_ready(idx)
	var salvage := fixed_button(p,"ย่อยชุดที่เลือก",Vector2(16,490),Vector2(560,44),func(): social_confirm("ยืนยันย่อยอุปกรณ์ถาวร?",func(): phase_salvage(idx)))
	salvage.disabled=visual_armor_data(item).is_empty() or item_bound(bag_items.get(idx,""))
	label_at(p,forge_notice,Vector2(16,554),Vector2(560,42))

func draw_phase_rank(p: Control):
	label_at(p,"ใช้อุปกรณ์คลาสเดียวกัน 2 ชิ้น + ใบกันแตก 1 ใบ",Vector2(16,128),Vector2(560,36))
	fixed_button(p,"เลือกชิ้นหลัก | "+forge_display(item_name(bag_items.get(forge_primary,""))),Vector2(16,168),Vector2(560,48),func():
		if not forge_item_data(item_name(bag_items.get(selected,""))).is_empty():
			forge_primary=selected
			forge_secondary=-1
			draw_bag())
	fixed_button(p,"เลือกชิ้นที่สอง | "+forge_display(item_name(bag_items.get(forge_secondary,""))),Vector2(16,226),Vector2(560,48),func():
		if selected!=forge_primary and not forge_item_data(item_name(bag_items.get(selected,""))).is_empty():
			forge_secondary=selected
			draw_bag())
	var preview := forge_preview()
	var detail := "ชุดแดงขั้น 4 ต้องใช้สูตรตำนานเท่านั้น"
	var ready := false
	if not preview.is_empty():
		var prot := str(preview["protection"])
		detail="สำเร็จ "+str(preview["chance"])+"% | เงิน "+str(preview["fee"])+"\nใบกันแตก "+str(item_total(bag_items,prot))+"/1"
		ready=gold>=int(preview["fee"]) and item_total(bag_items,prot)>=1
	label_at(p,detail,Vector2(16,310),Vector2(560,110))
	label_at(p,forge_notice,Vector2(16,452),Vector2(560,42))
	fixed_button(p,"ยืนยันคราฟต์",Vector2(16,554),Vector2(560,44),func(): social_confirm("ยืนยันใช้เงินและใบกันแตก?",func(): forge_attempt())).disabled=not ready

func toggle_free_fashion():
	if player_dead or character_job<1 or not fashion:
		return
	if str(fashion_equipped.get("Shirt",""))==str(character_job):
		fashion_equipped.clear()
	else:
		fashion_equipped.clear()
		for slot in ARMOR_PARTS:
			fashion_equipped[slot]=str(character_job)
	if is_instance_valid(player):
		set_model_test_mode(1)
	save_character_progress()
	draw_bag()

func gm_grant_phase_armor(rank: int):
	if not gm_sandbox_mode or not gm_allowed() or character_job<1 or rank<1 or rank>5:
		return
	var t := armory_tier(character_level)
	var level := int(ARMOR_LEVELS[t-1])
	var next := bag_items.duplicate(true)
	for part in ARMOR_PARTS:
		if not armory_available(character_job,gender,str(part),t):
			return
		var base := normal_armor_name(character_job,level,str(part))
		if not add_item_count(next,special_name(base,level,rank,0),1):
			return
	bag_items=next
	draw_bag()
