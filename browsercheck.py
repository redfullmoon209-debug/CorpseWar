from playwright.sync_api import sync_playwright
from PIL import Image
import io,time,urllib.request
url='https://redfullmoon209-debug.github.io/CorpseWar/'
for _ in range(58):
 try:
  if urllib.request.urlopen(url+'version.txt?build=263',timeout=10).read().strip()==b'b9def2ceb62df7b53e1a8394f194b84d9706825d':break
 except OSError: pass
 time.sleep(6)
else: raise RuntimeError('target version unavailable')
def audit(browser,mobile):
 w,h=(896,504) if mobile else (1280,720)
 name='touch' if mobile else 'desktop'
 page=browser.new_page(viewport={'width':w,'height':h},has_touch=mobile,is_mobile=mobile,device_scale_factor=1)
 page.on('console',lambda msg:print(name,msg.type,msg.text[:450],flush=True) if msg.type in ('error','warning') or 'Godot' in msg.text else None)
 page.on('response',lambda res:print(name,'HTTP',res.status,res.url,flush=True) if res.status>=400 else None)
 page.on('pageerror' ,lambda err:print(name,'FAIL',err,flush=True))
 def snap(stage):
  data=page.screenshot(path='/tmp/review/'+name+stage+'.png',timeout=90000)
  return Image.open(io.BytesIO(data)).convert('RGB')
 def tap(x,y):
  if mobile:page.touchscreen.tap(x,y)
  else:page.mouse.click(x,y)
 def brown(img):
  pts=[]
  for y in range(0,h,2):
   for x in range(0,w,3):
    r,g,b=img.getpixel((x,y))
    if abs(r-135)+abs(g-94)+abs(b-54)<12:pts.append((x,y))
  if len(pts)<40:return None
  return tuple(sum(s)/len(s) for s in zip(*pts))
 page.goto(url+'?build=263',timeout=120000)
 page.wait_for_timeout(3000)
 print(page.url,flush=True)
 assert '/v263/' in page.url
 for j in range(30):
  page.wait_for_timeout(2000)
  loc=brown(snap('0-login'))
  if loc:break
 if not loc:
  print('no login');page.close();return
 print(name,'login',loc,flush=True);tap(*loc)
 page.wait_for_timeout(9000)
 snap('1-game')
 tap(1028*w/1280,26*h/720)
 page.wait_for_timeout(1700)
 loc=brown(snap('2-menu'))
 print(name,'GM',loc,flush=True)
 if loc:tap(*loc)
 else:tap(958*w/1280,211*h/720)
 page.wait_for_timeout(2000)
 snap('3-gm')
 tap(1012*w/1280,279*h/720)
 page.wait_for_timeout(13000)
 snap('4-city')
 if mobile:
  c=page.context.new_cdp_session(page)
  def finger(k,y):
   c.send('Input.dispatchTouchEvent',{'type':k,'touchPoints':[{'x':102,'y':y,'id':1}] if y else []})
  finger('touchStart',416)
  finger('touchMove',350)
  page.wait_for_timeout(3300)
  finger('touchEnd',0)
 else:
  page.keyboard.down('w')
  page.wait_for_timeout(3200)
  page.keyboard.up('w')
 page.wait_for_timeout(1200)
 snap('5-walk')
 print(name,'frame timing and JS heap',page.evaluate('''async()=>{let a=performance.now();for(let i=0;i<16;i++)await new Promise(requestAnimationFrame);return [16000/(performance.now()-a),performance.memory?.usedJSHeapSize]}'''),flush=True)
 if not mobile:
  page.mouse.move(730,370)
  page.mouse.down()
  page.mouse.move(490,355,steps=6)
  page.mouse.up()
  page.wait_for_timeout(1300)
  snap('6-pan')
 page.close()
with sync_playwright() as p:
 b=p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--enable-unsafe-swiftshader','--use-gl=angle','--use-angle=swiftshader','--enable-precise-memory-info'])
 for mobile in [False,True]:
  audit(b,mobile)
 b.close()
