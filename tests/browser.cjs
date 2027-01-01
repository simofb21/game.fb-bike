const {chromium}=require('../.localdev/node_modules/playwright');
const fs=require('node:fs'),http=require('node:http');
const portrait=process.argv.includes('--portrait');
const demo=process.argv.includes('--dev-demo');
const server=http.createServer((req,res)=>{
 let f=req.url.slice(1);
 if(f==='web/') f+='index.html';
 if(demo) f=f.replace(/^web\//,'demo/');
 if(!/^(web|demo)\/index[.\w]+$/.test(f)||!fs.existsSync('builds/'+f)){res.writeHead(404);res.end();return}
 res.setHeader('Content-Type',({js:'application/javascript',html:'text/html',wasm:'application/wasm',png:'image/png'})[f.split('.').pop()]||'application/octet-stream');
 if(portrait && f.endsWith('.wasm')){
  res.setHeader('Content-Encoding','gzip');
  fs.createReadStream('builds/'+f).pipe(require('node:zlib').createGzip({level:9})).pipe(res);
 }else fs.createReadStream('builds/'+f).pipe(res);
});
(async()=>{
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
 const browser=await chromium.launch({args:['--enable-unsafe-swiftshader']});
 const errors=[];
 try{
 const page=await browser.newPage({viewport:portrait?{width:390,height:844}:{width:960,height:540},hasTouch:true});
 page.on('crash',()=>errors.push('renderer crashed'));
 page.on('console',m=>{if(m.type()==='error'){errors.push(m.text());console.error(m.text().slice(0,320))}});
 page.on('pageerror',e=>errors.push(e.message));
 page.on('request',req=>{if(/^https?:/.test(req.url())&&!req.url().startsWith('http://127.0.0.1:')) errors.push(req.url())});
 const screen=name=>page.waitForFunction(value=>document.querySelector('canvas').dataset.screen===value,name,{timeout:90000});
 const wait=ms=>page.waitForTimeout(ms)
 const shot=async n=>{await wait(1050);await page.screenshot({timeout:90000,path:'/tmp/'+n+'.png'});console.log(n)}
 if(demo){
  // A temporary demo must boot even if the browser never opens IndexedDB.
  await page.addInitScript(()=>{
   window.storageRequests=0;
   IDBFactory.prototype.open=()=>{window.storageRequests++;return {}};
  });
 }
 await page.goto(process.env.FB_LOCAL_URL || 'http://127.0.0.1:'+server.address().port+'/web/');
 await page.waitForFunction(()=>window.storageRequests>0 || !document.querySelector('#status'),null,{timeout:60000});
 if(demo && await page.evaluate(()=>window.storageRequests))throw Error('Demo blocked waiting for IndexedDB');
 await page.waitForSelector('#status',{state:'detached',timeout:60000});
 await screen('home');
 await wait(1300);
 if(process.argv.includes('--layout')){
  const {PNG}=require('../.localdev/node_modules/playwright-core/lib/utilsBundle.js');
  for(const [width,height] of [[1040,730],[1280,540]]){
   await page.setViewportSize({width,height});
   await shot('layout-'+width);
   const img=PNG.sync.read(fs.readFileSync('/tmp/layout-'+width+'.png'));
   for(const [x,y] of [[1,height>>1],[width-2,height>>1],[width>>1,1],[width>>1,height-2]]){
    const i=4*(y*width+x);
    if(img.data[i+1]<100) throw Error('Black margin at '+[width,x,y]);
   }
  }
  await page.keyboard.press('f');
  await page.waitForFunction(()=>!!document.fullscreenElement);
  await page.keyboard.press('f');
  await page.waitForFunction(()=>!document.fullscreenElement);
  await page.setViewportSize({width:960,height:540});
  await wait(1000);
  await page.mouse.click(907,33);
  await screen('settings');
  await page.mouse.click(190,340);
  await shot('theme-dark');
  const img=PNG.sync.read(fs.readFileSync('/tmp/theme-dark.png'));
  if(img.data[4*(img.width*50+10)+1]>90) throw Error('Theme did not change');
  if(errors.length)throw Error(errors.join('\n').slice(0,800));
  return;
 }
 if(demo && !process.argv.includes('--faces')){
  await shot('demo-home');
  await page.touchscreen.tap(89,490);
  await shot('demo-workshop');
  for(const [x,y,name] of [[448,112,'visor'],[235,580,'helmets'],[150,230,'classic'],
      [680,660,'equipped'],[448,112,'frames'],[150,390,'icons'],[250,510,'tint'],[240,580,'applied']]){
   await page.touchscreen.tap(Math.round(x*.75),Math.round(y*.75));
   await shot('demo-'+name);
  }
  if(errors.length)throw Error(errors.join('\n').slice(0,800));
  return;
 }
 if(portrait){
  await shot('portrait-home');
  await page.touchscreen.tap(191,787);
  await screen('ride');await shot('portrait-ride');
  const input=await page.context().newCDPSession(page);
  for(const [type,x] of [['touchStart',115],['touchMove',252],['touchEnd',252]])
   await input.send('Input.dispatchTouchEvent',{type,touchPoints:type==='touchEnd'?[]:[{x,y:430}]});
  await shot('portrait-swipe');
  await page.touchscreen.tap(354,36);
  await screen('pause');await shot('portrait-pause');
  await page.setViewportSize({width:360,height:640});
  await shot('portrait-small');
  if(errors.length)throw Error(errors.join('\n').slice(0,800));
  return;
 }
 await shot('home')
 if(process.argv.includes('--faces')){
  const {PNG}=require('../.localdev/node_modules/playwright-core/lib/utilsBundle.js');
  const green=(img,x,y)=>{
   const i=(img.width*y+x)*4;
   return img.data[i+1]>145 && img.data[i]<135 && img.data[i+2]<165;
  };
  for(const [x,y,name] of [[437,655,'portrait'],[386,105,'female'],[240,336,'hair'],[240,336,'waves'],[350,39,'full'],[122,653,'menu']]){
   await page.touchscreen.tap(Math.round(x*.75),Math.round(y*.75));
   const id=(demo?'demo-face-':'face-')+name;
   await shot(id);
   const img=PNG.sync.read(fs.readFileSync('/tmp/'+id+'.png'));
   const selected=name==='portrait'?green(img,120,68):green(img,240,68);
   if(name==='menu' ? !green(img,710,480)||selected : !selected)
    throw Error('Rider navigation stalled at '+name);
   if(name==='hair' && img.data[(110*img.width+640)*4]>125)
    throw Error('Hair choice did not update the portrait');
  }
  if(errors.length)throw Error(errors.join('\n').slice(0,800));
  return;
 }
 if(process.argv.includes('--workshop')){
  const tap=async(x,y,name)=>{
   await page.touchscreen.tap(Math.round(x*.75),Math.round(y*.75));
   await shot(name);
  }
  await tap(275,655,'store');
  await page.mouse.move(160,280);
  await page.mouse.wheel(0,600);
  await wait(500);
  await tap(193,570,'last-bike');
  await tap(1047,36,'bike3d');
  await tap(123,48,'return-store');
  await tap(122,653,'menu');
  await tap(437,655,'rider');
  await tap(218,570,'glasses');
  await tap(218,325,'icons');
  await tap(122,653,'back-rider');
  await tap(122,653,'back');
  await tap(275,655,'catalog');
  await tap(448,112,'shop-glasses');
  await tap(205,388,'shop-icons');
  await tap(371,112,'kits');
  await tap(339,660,'owned');
  await tap(1038,661,'finish');
  await tap(263,461,'colour');
  await tap(902,545,'checker');
  await tap(402,115,'drawing');
  await tap(143,226,'pixel');
  await tap(112,656,'cancelled');
  if(errors.length)throw Error(errors.join('\n').slice(0,800));
  return;
 }
 await page.mouse.click(622,493);await screen('ride');await shot('ride')
 const cdp=await page.context().newCDPSession(page);
 for(const [type,x] of [['touchStart',320],['touchMove',475],['touchEnd',475]])
  await cdp.send('Input.dispatchTouchEvent',{type,touchPoints:type==='touchEnd'?[]:[{x,y:260}]});
 await shot('swipe')
 await page.keyboard.press('w');await wait(1200)
 await page.keyboard.press('s');await wait(1200)
 await page.mouse.click(849,478);await wait(700)
 console.log('RAF 960',await page.evaluate(()=>new Promise(resolve=>{let start=performance.now(),n=0;function frame(t){n++;if(t-start>=5000)resolve(n*1000/(t-start));else requestAnimationFrame(frame)}requestAnimationFrame(frame)})))
 await shot('road')
 await page.keyboard.press('Escape');await screen('pause');await shot('pause')
 await page.setViewportSize({width:1280,height:720});await shot('desktop')
 await page.setViewportSize({width:1040,height:730});await shot('letterbox')
 if(errors.length)throw Error(errors.join('\n').slice(0,800))
 }finally{await browser.close()}
})().finally(()=>server.close())
