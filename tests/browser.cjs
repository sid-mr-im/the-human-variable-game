const {chromium,firefox}=require('playwright-core'),fs=require('fs')
;(async()=>{
const gecko=process.argv.includes('--firefox')
const folder=gecko?'builds/browser/firefox/':'builds/browser/'
fs.mkdirSync(folder,{recursive:true})
const log=console.log
const out=fs.createWriteStream(folder+'performance.log')
console.log=(...args)=>{log(...args);out.write(args.map(x=>typeof x==='object'?JSON.stringify(x):x).join(' ')+'\n')}
let errors=0
const b=gecko?await firefox.launch({headless:false}):await chromium.launch({channel:'chrome',headless:false,args:['--window-size=1360,880']})
try{
const context=await b.newContext({viewport:{width:1280,height:720}})
const p=await context.newPage()
p.on('console',m=>{if(m.type()==='error')errors++;if(m.type()!='debug')console.log(m.type(),m.text().slice(0,380))})
p.on('pageerror',e=>{errors++;console.log(e.message)})
p.on('response',r=>{if(r.status()>=400)errors++;console.log(r.status(),r.url())})
p.on('requestfailed',r=>{errors++;console.log(r.url(),r.failure())})
const wait=n=>p.waitForTimeout(n),shot=async name=>{await wait(350);await p.screenshot({path:folder+name+'.png'})}
await p.addInitScript(()=>{
 const connect=AudioNode.prototype.connect
 window.peak=0
 AudioNode.prototype.connect=function(destination,...args){
  if(destination===this.context.destination && !window.thvMeter){
   const meter=this.context.createAnalyser();window.ctx=this.context
   window.thvMeter=meter
   connect.call(this,meter)
   const data=new Float32Array(meter.fftSize)
   setInterval(()=>{
    meter.getFloatTimeDomainData(data)
    window.peak=Math.max(window.peak,...data)
   },100)
  }
  return connect.call(this,destination,...args)
 }
 window.framesMs=[];let last;function tick(t){if(last)framesMs.push(t-last);last=t;requestAnimationFrame(tick)}requestAnimationFrame(tick)})
const state=()=>p.evaluate(()=>window.thv)
const until=async condition=>p.waitForFunction(condition,null,{timeout:65000})
const click=async id=>{
 await p.waitForFunction(id=>window.thv?.buttons[id],id,{timeout:12000})
 const [x,y]=(await state()).buttons[id]
 await p.mouse.click(1280*x,720*y)
 await wait(350)
}
const explore=async (name,skip=false)=>{
 await until(()=>thv.mode===3)
 if(!skip){
  await until(()=>thv.elapsed>2.4)
  await shot(name+'-tower')
  await until(()=>thv.elapsed>4.2)
  await shot(name+'-arrival')
  await until(()=>thv.elapsed>6.85)
  await shot(name+'-eyes')
 }else await p.keyboard.press('Space')
 await until(()=>thv.mode===1)
 for(let retry=0; retry<3 && !await p.evaluate(()=>!!document.pointerLockElement);retry++){
  await p.mouse.move(640,360)
  await p.mouse.click(640,360)
  await wait(400)
 }
 await until(()=>thv.captured)
 await shot(name+'-room')
 await p.evaluate(()=>framesMs.length=0)
 console.log('entry',name,await state())
 await p.keyboard.down('w')
 await wait(600)
 if(!(await state()).w && !(await state()).station){
  await p.keyboard.up('w')
  await p.bringToFront()
  if(await p.isVisible('#start'))await p.click('#start')
  await p.mouse.click(640,360)
  await until(()=>thv.captured)
  await p.keyboard.down('w')
  await wait(400)
 }
 console.log('approach',await state())
 try{await p.waitForFunction(station=>thv.station===station,name==='adrian'?'notice':'decision',{timeout:12000})}catch(e){console.log('stalled',await state());throw e}
 await p.keyboard.up('w')
 const frames=await p.evaluate(()=>framesMs.sort((a,b)=>a-b))
 console.log('indoor ms',name,frames.length,frames[Math.floor(frames.length*.5)],frames[Math.floor(frames.length*.95)])
 await wait(300)
 await p.keyboard.press('e')
 await until(()=>thv.mode===2)
}
const listen=async ()=>{
 await until(()=>thv.mode===1)
 for(let retry=0; retry<3 && !await p.evaluate(()=>!!document.pointerLockElement);retry++){
  await p.mouse.move(640,360)
  await p.mouse.click(640,360)
  await wait(400)
 }
 await until(()=>thv.captured && thv.door>2.2)
 await p.keyboard.down('w')
 await until(()=>thv.station==='deck')
 await p.keyboard.up('w')
 await wait(250)
 await p.keyboard.press('e')
 await until(()=>thv.buttons?.listen)
 await shot('transport')
 await click('listen')
}
const review=async skip=>{
 await until(()=>thv.mode===3)
 if(skip)await p.keyboard.press('Space')
 await until(()=>thv.mode===2)
}
const finish=async (full,withTape=true,ending=full?'proof':'inquiry')=>{
 await click('finale')
 await click(full?'lift':'cradle')
 await click(full?'open':'escrow')
 await shot('strategy'+(full?'':'-private'))
 await click('broadcast')
 if(ending==='inquiry' && (await state()).buttons.publish)throw Error('Unauthorised audio')
 await click(withTape?'publish':'protect')
 await until(()=>thv.chapter==='confrontation')
 if(full && !process.argv.includes("--fast")){
  await shot('contingency')
  await until(()=>thv.shot===3)
  await shot('accusation')
  await until(()=>thv.shot===13)
  await shot('edge')
  await until(()=>thv.chapter==='credits')
 }else{
  await p.keyboard.press('Space')
  await until(()=>thv.chapter==='credits')
 }
 await shot('credits')
 if(!full || process.argv.includes("--fast"))await p.keyboard.press('Space')
 await until(()=>thv.chapter==='reveal')
 await shot('reveal-'+ending)
 if(!full || process.argv.includes("--fast"))await p.keyboard.press('Space')
 await until(()=>thv.mode===2 && thv.buttons.replay)
 await shot('ending-'+ending)
 console.log('PASS finale',ending)
}
let t=Date.now()
await p.goto((process.env.THV_URL || 'http://127.0.0.1:8072/')+'index.html?qa')
await p.waitForSelector('#start:visible',{timeout:65000})
console.log('ready ms',Date.now()-t,await p.evaluate(()=>{
 const gl=document.querySelector('canvas').getContext('webgl2')
 return [gl.getParameter(navigator.userAgent.includes('Firefox') ? gl.RENDERER : gl.getExtension('WEBGL_debug_renderer_info')?.UNMASKED_RENDERER_WEBGL || gl.RENDERER),performance.getEntriesByType('resource').map(r=>r.encodedBodySize)]
}))
await p.bringToFront()
await shot('start')
const entry=Date.now()
await p.click('#start')
await shot('opening')
for(const [seconds,name] of [[5,'vesper'],[17,'surge'],[23,'eastbank'],[35,'inquiry'],[48,'reel'],[53,'today'],[59,'relay-frame'],[68,'title']]){
 await p.waitForFunction(t=>thv.elapsed>t,seconds)
 await shot(name)
}
await until(()=>window.thv?.mode===1)
console.log('lock',await p.evaluate(()=>!!document.pointerLockElement))
console.log('walk',await state(), 'audio peak',await p.evaluate(()=>[window.peak,window.ctx?.state,window.ctx?.currentTime]))
if((await state()).audio<=0)throw Error('Music did not advance after entry')
if(!(await p.evaluate(()=>!!document.pointerLockElement)))await p.mouse.click(640,360)
await until(()=>thv.captured)
await shot('walk')
await p.evaluate(()=>framesMs.length=0)
await p.keyboard.down('w')
await wait(380)
console.log('w down',await state())
await until(()=>thv.z<1.6)
await p.keyboard.down('Shift')
await until(()=>thv.near)
await p.keyboard.up('Shift')
await p.keyboard.up('w')
console.log('relay',await state(),await p.evaluate(()=>(()=>{const a=framesMs.sort((a,b)=>a-b);return [a.length,1000*a.length/a.reduce((v,n)=>v+n),...[.5,.95,.99].map(q=>a[Math.floor(q*a.length)])]})()))
await shot('relay')
await p.keyboard.press('Escape')
await until(()=>!thv.captured)
await wait(1400)
await p.mouse.click(640,360)
if(!(await p.evaluate(()=>!!document.pointerLockElement)))await p.mouse.click(640,360)
await until(()=>thv.captured)
console.log("PASS recapture")
const cdp=gecko?null:await context.newCDPSession(p)
await cdp?.send('Emulation.setFocusEmulationEnabled',{enabled:false})
const other=await p.context().newPage()
await other.bringToFront()
await wait(400)
await p.bringToFront()
if(!await p.isVisible('#start')){
 console.log('Tab switch masked, dispatching blur')
 await p.evaluate(()=>window.dispatchEvent(new Event('blur')))
}
await p.click('#start',{timeout:5000})
await until(()=>thv.captured && thv.near)
await other.close()
console.log("PASS focus")
await p.keyboard.press('e')
await until(()=>thv.mode===2)
await shot('plan')
console.log('planning', (await state()).stage)
await click('cut_mara')
await click('later_receipt')
await click('commit')
await until(()=>thv.stage===1)
await explore('mara')
await shot('mara')
await click('file');await click('commit')
await until(()=>thv.stage===2)
await review(true)
await shot('revision')
await click('later_case');await click('commit')
await until(()=>thv.stage===3)
await explore('nia')
await shot('nia')
await click('audit');await click('commit')
await listen()
await until(()=>thv.stage===4)
await review(false)
await shot('success')
await click("adrian")
await explore("adrian")
await shot("notice")
await click("request")
await finish(true)
console.log('first round seconds',(Date.now()-entry)/1000)
await click('replay')
await until(()=>thv.stage===0)
await click('shelf_mara');await click('later_receipt');await click('commit')
await until(()=>thv.stage===1)
await explore('refusal',true)
await click('leave');await click('commit')
await until(()=>thv.stage===2)
await review(true)
await click('commit')
await until(()=>thv.stage===3)
await explore('closed',true)
await click('decline');await click('commit')
await until(()=>thv.stage===4)
await review(true)
await shot('failure')
await click('adrian')
await explore('adrian',true)
await click('retain')
await finish(false,false)
for(const [first,queued,engineer,followup,press] of [
 ['shelf_mara','receipt','seal','receipt','claim'],
 ['booth','cut_nia','host','cut_nia','witness'],
 ['cut_nia','receipt','hold','shelf_nia','desk']
]){
 await click('replay')
 await until(()=>thv.stage===0)
 await click(first)
 await click('later_'+queued)
 if(engineer==='hold')await click('backup_shelf_nia')
 await click('commit')
 await explore(engineer,true)
 await click(engineer)
 await click('commit')
 await review(true)
 if(followup!==queued && engineer!=='hold') await click('later_'+followup)
 await click('commit')
 await explore(press,true)
 await click(press)
 await click('commit')
 await listen()
 if(press==='witness'){
  await wait(5700)
  await shot('witness-cut')
 }
 await review(true)
 console.log('PASS',engineer,press)
 if(press!=='claim'){
  await click('adrian')
  await explore('adrian',true)
  await click(press==='witness'?'retain':'request')
  await finish(false,press==='witness',press==='witness'?'voices':'order')
 }
}
console.log('output peak',await p.evaluate(()=>window.peak))
if(await p.evaluate(()=>window.peak<=0))throw Error("Silent master output")
console.log('PASS routes',await cdp?.send('Runtime.getHeapUsage'))
t=Date.now()
await p.goto((process.env.THV_URL || 'http://127.0.0.1:8072/')+'index.html?qa',{waitUntil:'commit'})
await p.waitForSelector('#start:visible',{timeout:65000})
console.log('cached ms',Date.now()-t,await p.evaluate(()=>performance.getEntriesByType('resource').map(r=>[r.name.split('/').pop(),r.transferSize,r.encodedBodySize,r.deliveryType])))
console.log('cached payloads',await p.evaluate(async()=> (await (await caches.open('thv-runtime')).keys()).map(r=>r.url)))
await p.setViewportSize({width:1024,height:768})
await wait(450)
console.log('responsive',await p.evaluate(()=>[canvas.clientWidth,canvas.clientHeight,document.body.scrollHeight]))
if(await p.isVisible('#full')){
 await p.click('#full')
 await wait(500)
 console.log('fullscreen',await p.evaluate(()=>!!document.fullscreenElement))
}
console.log('browser errors',errors)
if(errors)throw new Error('Browser errors detected')
} finally{await b.close();out.end()}
})().catch(e=>{console.error(e);process.exitCode=1})
