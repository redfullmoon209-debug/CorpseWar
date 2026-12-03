const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const fs=require('node:fs');
(async()=>{
 fs.mkdirSync('evidence',{recursive:true});
 const browser=await chromium.launch({args:['--no-sandbox','--enable-webgl','--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
 try{
 const desktop=await browser.newPage({viewport:{width:1280,height:720}});
 desktop.on('console',m=>{if(m.type()==='error')console.log('DESKTOP CONSOLE',m.text())});
 desktop.on('pageerror',e=>console.log('DESKTOP ERROR',String(e)));
 async function clickAndVerify(page,x,y,predicate,label){
  try{
   await page.mouse.click(x,y,{delay:150});
   await page.waitForFunction(predicate,null,{timeout:20000});
  }catch(e){
   console.log('FAILED CONTROL',label,JSON.stringify(await page.evaluate(()=>window.corpseWar)));
   await page.screenshot({path:'evidence/failed-'+label+'.png'});
   throw e;
  }
 }
 await desktop.goto(process.env.CORPSE_TEST_URL || 'http://127.0.0.1:8080/');
 await desktop.locator('canvas').waitFor({timeout:60000});
 console.log('TEST URL',desktop.url());
 await desktop.waitForTimeout(8000);
 await desktop.waitForFunction(()=>window.corpseWar?.screen==='selection',null,{timeout:60000});
 assert.equal(await desktop.evaluate(()=>window.corpseWar.hud),false);
 await desktop.screenshot({path:'evidence/character-selection.png'});
 await desktop.mouse.click(970,647,{delay:150});
 await desktop.waitForFunction(()=>window.corpseWar?.screen==='creation');
 assert.equal(await desktop.evaluate(()=>window.corpseWar.hud),false);
 await desktop.mouse.click(950,184);
 await desktop.keyboard.type('Desktop Survivor',{delay:80});
 await clickAndVerify(desktop,1198,321,()=>window.corpseWar.draft_face===1,'face');
 await clickAndVerify(desktop,1198,376,()=>window.corpseWar.draft_hair===1,'hair');
 await clickAndVerify(desktop,1198,431,()=>window.corpseWar.draft_skin===2,'skin');
 await clickAndVerify(desktop,1198,486,()=>window.corpseWar.draft_height>1.04,'height');
 await desktop.screenshot({path:'evidence/character-creation.png'});
 await desktop.mouse.click(970,647,{delay:150});
 await desktop.waitForFunction(()=>window.corpseWar?.started,{},{timeout:60000});
 const d=await desktop.evaluate(()=>window.corpseWar);
 assert.equal(d.mobs,111);assert.equal(d.gender,'Male');assert.equal(d.hud,true);assert.equal(d.character_name,'Desktop Survivor');
 await desktop.keyboard.down('w');
 await desktop.waitForFunction(p=>Math.hypot(window.corpseWar.position[0]-p[0],window.corpseWar.position[1]-p[1])>1,d.position,{timeout:15000});
 await desktop.keyboard.up('w');
 await desktop.mouse.click(1190,45);
 await desktop.waitForFunction(()=>window.corpseWar?.ui&&window.corpseWar.visible_slots===100);
 await desktop.mouse.click(815,589);
 await desktop.waitForFunction(()=>window.corpseWar?.page===4&&window.corpseWar.visible_slots===100);
 await desktop.screenshot({path:'evidence/bag-page-4.png'});
 for(const [x,t] of [[370,1],[550,2],[730,3]]){
  await desktop.mouse.click(x,100);
  await desktop.waitForFunction(t=>window.corpseWar?.tab===t,t);
  await desktop.screenshot({path:'evidence/tab-'+t+'.png'});
 }
 await desktop.close();
 const mobile=await browser.newPage({viewport:{width:1280,height:720},hasTouch:true,isMobile:true,deviceScaleFactor:1});
 await mobile.goto(process.env.CORPSE_TEST_URL || 'http://127.0.0.1:8080/');
 await mobile.locator('canvas').waitFor({timeout:60000});
 await mobile.waitForTimeout(8000);
 await mobile.waitForFunction(()=>window.corpseWar?.screen==='selection',null,{timeout:60000});
 await mobile.touchscreen.tap(970,647);
 await mobile.waitForFunction(()=>window.corpseWar?.screen==='creation');
 await mobile.touchscreen.tap(950,184);
 await mobile.keyboard.type('Mobile Survivor',{delay:80});
 await mobile.touchscreen.tap(1100,240);
 await mobile.waitForFunction(()=>window.corpseWar.draft_gender==='Female');
 await mobile.touchscreen.tap(970,647);
 await mobile.waitForFunction(()=>window.corpseWar?.started,{},{timeout:60000});
 assert.equal(await mobile.evaluate(()=>window.corpseWar.gender),'Female');
 const cdp=await mobile.context().newCDPSession(mobile);
 const touch=(type,points)=>cdp.send('Input.dispatchTouchEvent',{type,touchPoints:points});
 const p=(id,x,y)=>({id,x,y});
 let before=await mobile.evaluate(()=>window.corpseWar);
 await touch('touchStart',[p(1,95,590)]);
 await touch('touchMove',[p(1,95,525)]);
 await mobile.waitForFunction(p=>Math.hypot(window.corpseWar.position[0]-p[0],window.corpseWar.position[1]-p[1])>1,before.position,{timeout:15000});
 await touch('touchEnd',[]);
 before=await mobile.evaluate(()=>window.corpseWar);
 await touch('touchStart',[p(1,650,300),p(2,800,300)]);
 await touch('touchMove',[p(1,630,300),p(2,820,300)]);
 await touch('touchMove',[p(1,590,300),p(2,860,300)]);
 await mobile.waitForFunction(d=>window.corpseWar.distance<d-.5,before.distance,{timeout:15000});
 await touch('touchEnd',[]);
 await mobile.screenshot({path:'evidence/mobile.png'});
 console.log('CORPSE WAR DESKTOP AND TOUCH PASS');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exit(1)});
