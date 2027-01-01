const {chromium,firefox}=require('playwright-core'), fs=require('fs')
;(async()=>{
const ff=process.argv.includes('--firefox'), name=ff?'ff':'chrome'
const b=await (ff?firefox.launch({headless:false}):chromium.launch({channel:'chrome',headless:false}))
try{
const capture=process.argv.includes('--video')
const independent=process.argv.includes('--independent')
const dir='builds/010-review/'+(process.argv.includes('--baseline')?'before':'after')+'/'
const epoch=Date.now()
const p=await b.newPage({viewport:{width:1360,height:768},...(capture?{recordVideo:{dir:dir,size:{width:1360,height:768}}}:{})})
const movie=p.video()
const wait=n=>p.waitForTimeout(n)
p.on('pageerror',e=>console.log('ERROR',e.message))
p.on('console',m=>{if(m.type()==='error'||/error|fail/i.test(m.text()))console.log(m.text().slice(0,180))})
p.on('response',r=>{if(r.status()>=400)console.log(r.status(),r.url())})
const shot=async n=>p.screenshot({path:dir+name+n+'.png'})
await p.addInitScript(record=>{
window.recordMix=record
window.deltas=[]
window.rooms=[]
window.targets={}
const viewport=WebGL2RenderingContext.prototype.viewport
WebGL2RenderingContext.prototype.viewport=function(x,y,width,height){
 if(window.bellQA && ['walk','mara','press','adrian','before_booth'].includes(bellQA[0])){
  const key=width+'x'+height
  targets[key]=(targets[key]||0)+1
 }
 return viewport.call(this,x,y,width,height)
}
window.stalls=[]
window.scoreEvents=[]
for(const name of ['play','pause','seeking','waiting','ended'])document.addEventListener(name,e=>{if(e.target instanceof HTMLMediaElement)scoreEvents.push([name,e.target.currentTime])},true)
const orig=AudioNode.prototype.connect
window.mixes=[]
window.tracks=[]
AudioNode.prototype.connect=function(node,...args){
 if(node instanceof AudioDestinationNode){
  const ctx=this.context
  if(window.recordMix && window.MediaRecorder && !ctx.tap){
    ctx.tap=ctx.createMediaStreamDestination()
    const rec=new MediaRecorder(ctx.tap.stream),parts=[]
    tracks.push({rec,parts,time:Date.now()})
    rec.ondataavailable=e=>parts.push(e.data)
    rec.start(1000)
  }
  if(ctx.tap)orig.call(this,ctx.tap)
  const meter=this.context.createAnalyser()
  orig.call(this,meter)
  const data=new Float32Array(512)
  setInterval(()=>{meter.getFloatTimeDomainData(data);if(data.some(v=>Math.abs(v)>0.0003))mixes.push(performance.now())},120)
 }
 return orig.call(this,node,...args)
}
let prev=0
function tick(t){if(prev)window.deltas.push(t-prev);if(prev && window.bellQA && ['walk','mara','press','adrian','before_booth'].includes(bellQA[0]))rooms.push(t-prev);if(prev && t-prev>100 && window.bellQA)stalls.push([window.bellQA[0],Math.round(t-prev)]);prev=t;requestAnimationFrame(tick)}
requestAnimationFrame(tick)
},capture)
if(ff)await p.addInitScript(()=>localStorage.setItem("thv.economy","true"))
let start=Date.now()
await p.goto((process.env.BELL_URL || 'http://127.0.0.1:8072/')+'?qa')
await p.waitForSelector('#start',{timeout:100000})
console.log('cold',Date.now()-start,await p.evaluate(()=>performance.getEntriesByType('resource').reduce((a,b)=>a+b.transferSize,0)))
await shot('menu')
await p.evaluate(()=>{for(const n of ['play','pause','waiting','seeking','ended'])theme.addEventListener(n,()=>scoreEvents.push([n,theme.currentTime]))})
console.log('startOffset',Date.now()-epoch)
await p.click('#start')
await wait(1300)
await p.evaluate(()=>{deltas.length=0;stalls.length=0})
await shot('start')
start=Date.now()
let single=0, multi=0
const plan=independent?'joke photo challenge_record logs desk index summon public records notice source appeal board share petition expose run_item hold cert recuse minutes_check disqualify names union reply_right interrupt veto warn':'trim pad desk shift summon private records time source seal ring share trace quiet admit break hide names union voice veto stay'
for(let i=0;i<110;i++){
 let state=await p.evaluate(()=>window.bellQA)
 if(!state)throw Error('no qa')
 let [scene,ids,actor,step]=state
 if(!ff)await shot("take"+step+scene)
 if(scene==='mara' || scene==='walk')console.log("arrival",scene,Date.now()-start)
 if(!i||ids.length>1||['credits','end'].includes(scene))console.log(scene,step,ids[0])
 if(['walk','mara','press','before_booth','test','challenge','switch','last','end','fall','credits'].includes(scene))await shot(scene)
 if(scene==='before_booth')await shot('booth'+step)
 if(scene==='end')break
 if(scene==='walk' && step===21){
  await p.keyboard.down('w')
  await wait(450)
  await p.keyboard.up('w')
  await wait(280)
  await shot('advance')
 }
 if(ids.length===1)single++;else multi++
 if(scene==='arrange'){
  await shot('appointments')
  const moves=[[450,190],[440,290],[independent?1350:450,390],[1300,490],[450,590]]
  if(independent)moves.push([720,695])
  moves.push([1570,695])
  for(const [x,y] of moves){
   await p.mouse.click(x*1360/1920,y*1360/1920)
   await wait(160)
  }
  await shot('booked')
  await p.waitForFunction(()=>bellQA[0]!=='arrange',null,{timeout:4500})
  await wait(500)
  continue
 }
 let pick=ids.findIndex(x=>plan.split(' ').includes(x))
 if(pick<0)pick=0
 await p.keyboard.press('Digit'+(pick+1),{delay:80})
 try{await p.waitForFunction(k=>!window.bellPresenting && window.bellQA[3]>k,step,{timeout:25000})}
 catch(e){console.log(await p.evaluate(()=>[document.hasFocus(),terraceActive,bellQA]));await shot('blocked');throw e}
 await wait(process.argv.includes('--read')?Math.max(2500,await p.evaluate(()=>bellReading*315)):360)
 if(['mara','press','adrian','walk','outside'].includes(await p.evaluate(()=>bellQA[0]))){
  await shot('transition'+i)
  await wait(2000)
 }
}
console.log("paths",single,multi)
console.log('rooms',await p.evaluate(()=>{
 rooms.sort((x,y)=>x-y)
 return [targets,rooms.length,rooms[Math.floor(rooms.length*.95)],rooms.at(-1)]
}))
console.log("stalls",await p.evaluate(()=>stalls))
console.log("sound",await p.evaluate(()=>[mixes.length,scoreEvents,deltas.filter(t=>t>50).length,Math.max(...deltas.slice(-50000))]))
console.log('run',Date.now()-start,await p.evaluate(()=>{let a=deltas.sort((x,y)=>x-y);return [a[a.length>>1],a[Math.floor(a.length*.95)],theme.currentTime,theme.paused,window.bellQA]}))
if(capture){
 const files=await p.evaluate(()=>Promise.all(tracks.map(({rec,parts,time})=>new Promise(resolve=>{
 rec.onstop=()=>{const f=new FileReader();f.onload=()=>resolve([time,f.result.split(',')[1]]);f.readAsDataURL(new Blob(parts))}
 rec.stop()
 }))))
 fs.writeFileSync(dir+'tracks.json',JSON.stringify({end:Date.now()-epoch,tracks:files.map(([t],i)=>'mix'+i+'-'+(t-epoch)+'.webm')}))
 console.log("mixes",files.map(([t,d])=>[t-epoch,d.length]))
 files.forEach(([t,data],i)=>require('fs').writeFileSync(dir+'mix'+i+'-'+(t-epoch)+'.webm',Buffer.from(data,'base64')))
}
start=Date.now()
await p.reload()
await p.waitForSelector('#continueGame',{timeout:60000})
console.log('warm',Date.now()-start)
await p.click('#continueGame')
await wait(900)
console.log('restored',await p.evaluate(()=>window.bellQA))
await p.reload()
await p.click('#replay',{timeout:100000})
await wait(1000)
await p.keyboard.press('Digit2',{delay:100})
await wait(800)
console.log('replay',await p.evaluate(()=>[bellQA, JSON.parse(localStorage.getItem('thv.bell.1.0').slice(68)).length]))
await shot('replay')
await p.keyboard.press('Escape')
await p.waitForSelector('#start',{state:'visible',timeout:3000})
await p.click('#start')
await wait(600)
console.log('resume',await p.evaluate(()=>[terraceActive,inRelay,theme.paused,bellQA[0]]))
await p.evaluate(()=>localStorage.setItem('thv.bell.1.0','bad data'))
await p.reload()
await p.waitForSelector('#continueGame',{timeout:100000})
console.log('recovery',await p.locator('#notice').textContent())
await p.click('#continueGame')
await wait(1000)
console.log('backup',await p.evaluate(()=>bellQA))
if(!await p.evaluate(()=>bellQA[0]==='last'))throw Error('Expected backup at last scene')
if(movie){await p.close(); await movie.saveAs(dir+'playthrough.webm')}
}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
