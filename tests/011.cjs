const {chromium,firefox}=require('playwright-core'), fs=require('fs')
;(async()=>{
const ff=process.argv.includes('--firefox'), name=ff?'ff':'chrome'
const b=await (ff?firefox.launch({headless:true}):chromium.launch({channel:'chrome',headless:true}))
try{
const capture=process.argv.includes('--video')
const independent=process.argv.includes('--independent')
const dir=process.env.REVIEW_DIR || 'builds/shoulder/'
fs.mkdirSync(dir,{recursive:true})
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
 if(window.fieldQA && ['home','hall','cart','floor','law','press','studio','records','roof'].includes(fieldQA[0])){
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
function tick(t){if(prev)window.deltas.push(t-prev);if(prev && window.fieldQA && ['home','hall','cart','floor','law','press','studio','records','roof'].includes(fieldQA[0]))rooms.push(t-prev);if(prev && t-prev>100 && window.fieldQA)stalls.push([window.fieldQA[0],Math.round(t-prev)]);prev=t;requestAnimationFrame(tick)}
requestAnimationFrame(tick)
},capture)
if(ff)await p.addInitScript(()=>{localStorage.setItem("thv.economy","true");localStorage.setItem("thv.motion","true")})
let start=Date.now()
await p.goto((process.env.BELL_URL || 'http://127.0.0.1:8072/')+'?qa')
await p.waitForSelector('#start',{timeout:180000})
console.log('cold',Date.now()-start,await p.evaluate(()=>performance.getEntriesByType('resource').reduce((a,b)=>a+b.transferSize,0)))
await shot('menu')
await p.evaluate(()=>{for(const n of ['play','pause','waiting','seeking','ended'])theme.addEventListener(n,()=>scoreEvents.push([n,theme.currentTime]))})
console.log('startOffset',Date.now()-epoch)
await p.click('#start')
const seen=new Set()
const state=async()=>{
 const s=await p.evaluate(()=>window.fieldQA)
 if(s && !s[2] && !s[7] && !s[9] && s[0]!=='end'){
  if(!s[12] || s[13]<0.35)throw Error('missing external body '+JSON.stringify(s))
  seen.add(s[8])
 }
 return s
}
const press=key=>p.keyboard.press(key,{delay:85})
const free=async()=>{await p.waitForFunction(()=>fieldQA && !fieldQA[7],null,{timeout:10000});await wait(180)}
await wait(1400)
console.log('intro',await state())
await shot('intro')
if(process.argv.includes('--full')){
 await p.waitForFunction(()=>fieldQA[2]===0,null,{timeout:420000})
}else{
 await p.keyboard.down('k');await wait(940);await p.keyboard.up('k')
}
await free()
await shot('home')
if(process.argv.includes('--wall')){
 await p.keyboard.down('s');await wait(1750);await p.keyboard.up('s');await wait(300)
 await shot('wall')
 const pinned=await state()
 if(pinned[4]<6 || pinned[13]>2.3)throw Error('wall clearance')
 await p.keyboard.down('ArrowRight');await wait(1500);await p.keyboard.up('ArrowRight');await wait(550)
 await shot('turn')
 if((await state())[13]<2.4)throw Error('boom failed to recover')
}
const go=async(x,z,id='')=>{
 let keys=[],s
 for(let i=0;i<70;i++){
  s=await state()
  const dx=x-s[3],dz=z-s[4],yaw=s[10]
  const right=Math.cos(yaw)*dx-Math.sin(yaw)*dz, back=Math.sin(yaw)*dx+Math.cos(yaw)*dz
  if(Math.hypot(dx,dz)<.33 || (id && s[5]===id && Math.hypot(dx,dz)<.64))break
  let next=[]
  if(Math.abs(right)>.21)next.push(right<0?'a':'d')
  if(Math.abs(back)>.21)next.push(back<0?'w':'s')
  for(const k of keys)if(!next.includes(k))await p.keyboard.up(k)
  for(const k of next)if(!keys.includes(k))await p.keyboard.down(k)
  keys=next
  await wait(83)
 }
 for(const k of keys)await p.keyboard.up(k)
 await wait(280)
 if(!id)return
 s=await state()
 if(s[5]!==id){await shot('blocked');throw Error('miss '+id+' '+JSON.stringify(s))}
 await press('e');await wait(520)
 let t=await state()
 if(t[6]===s[6]){await shot('blocked');throw Error('gate '+id+' '+JSON.stringify(t))}
 console.log('action',id,t[0],t[6],Date.now()-start)
 if(t[7])await shot('over'+t[0])
 await free()
 await shot(id)
}
const route=async steps=>{for(const a of steps)await go(...a)}
await route([[-2.5,2,'keys'],[-2.5,-.6,'test'],[0,-3.45,'phone'],[2.5,-.6,'nia'],[0,4.96,'depart']])
await press('n');await wait(400);await shot('notes');await press('n')
if(ff)await route([[-2.5,2,'family'],[2.5,-.6,'witness'],[0,-3.35,'enter'],[.85,-.89,'overhear'],[-.74,-.7,'leave'],[0,4.89,'window'],[-.8,-.7,'inspect_tag'],[.8,-.9,'ask_leon'],[2.58,1.7,'secure']])
else await route([[2.5,2,'book'],[-2.5,-3.3,'minutes'],[0,-3.38,'enter'],[-2.55,1.7,'load'],[2.55,1.7,'presscopy'],[-2.42,4,'file'],[0,4.9,'window'],[-.8,-.7,'inspect_tag'],[.83,-.9,'ask_leon'],[2.38,4,'release']])
await go(-2.5,2,'receipt')
if(ff)await go(2.5,2,'fallback')
await route([[0,-3.35,'forward'],[.45,-.72,'inez'],[-.53,-2.44,'open_booth'],[-.26,-4.7,'listen'],[-.32,-.28],[2.4,4,'send']])
if(ff)await route([[2.5,-.6,'carbon'],[-2.5,2,'privacy'],[2.5,-3.3,'quiet'],[0,-3.4,'appeal'],[0,-1.35,'booking'],[-2.42,4,'strike'],[-2.5,2,'offer'],[0,-3.4,'deal']])
else await route([[-2.5,2,'privacy'],[2.5,2,'petition'],[2.5,-.6,'carbon'],[-2.5,-.6,'post'],[0,-3.35,'appeal'],[-2.55,1.7,'advice'],[2.44,4,'confess'],[2.5,2,'contract'],[-2.5,2,'offer'],[-2.5,-.6,'authorization'],[2.5,-.6,'verify'],[-2.5,-3.3,'broadcast']])
await route([[-2.45,2,'bookings'],[2.45,2,'trace'],[-2.45,-.6,'ruth'],[2.45,-.6,'celia']])
if(ff)await route([[2.5,-3.3,'record'],[1.32,-2.48,'cut']])
else await route([[-2.45,-3.3,'joint'],[0,4.72,'warn']])
let prev=-1
for(let i=0;i<250;i++){
 const a=await state()
 if(a[0]!=='end')throw Error('missing ending')
 if(a[1]!==prev){prev=a[1];await shot('end'+prev)}
 if(a[1]===a[2]-1)break
 if(!process.argv.includes('--full'))await press('Space')
 await wait(610)
}
if(seen.size!==4 || (await state())[1] !== (await state())[2]-1)throw Error('incomplete campaign')
console.log('actors',Array.from(seen))
console.log('end',await state(),'ms',Date.now()-start)
console.log('timing',await p.evaluate(()=>{const r=rooms.sort((a,b)=>a-b);return [targets,r.length,r[r.length>>1],r[Math.floor(r.length*.95)],r.at(-1),mixes.length,theme.currentTime,scoreEvents.slice(-6)]}))
if(capture){
 const files=await p.evaluate(()=>Promise.all(tracks.map(({rec,parts,time})=>new Promise(resolve=>{
 rec.onstop=()=>{const f=new FileReader();f.onload=()=>resolve([time,f.result.split(',')[1]]);f.readAsDataURL(new Blob(parts))}
 rec.stop()
 }))))
 fs.writeFileSync(dir+'tracks.json',JSON.stringify({end:Date.now()-epoch,tracks:files.map(([t],i)=>'mix'+i+'-'+(t-epoch)+'.webm')}))
 console.log("mixes",files.map(([t,d])=>[t-epoch,d.length]))
 files.forEach(([t,data],i)=>require('fs').writeFileSync(dir+'mix'+i+'-'+(t-epoch)+'.webm',Buffer.from(data,'base64')))
}

const original=await p.evaluate(()=>loadCampaign(0))
async function reload(){
 start=Date.now()
 await p.reload()
 await p.waitForSelector('#continueGame',{timeout:180000})
 console.log('warm',Date.now()-start)
}
await reload()
await p.click('#continueGame');await wait(1400)
if((await state())[0]!=='end')throw Error('resume failed')
await press('Escape');await wait(450)
await p.click('#start');await wait(500)
console.log('resume',await state())
await reload()
await p.click('#replay');await wait(900);await press('Digit3');await wait(3100)
console.log('replay',await state());await shot('replay')
if((await state())[0]!=='law'||await p.evaluate(()=>loadCampaign(0))!==original)throw Error('replay isolation')
await p.evaluate(()=>localStorage.setItem('thv.field.1.0','broken'))
await reload()
console.log('recovery',await p.locator('#notice').textContent())
await p.click('#continueGame');await wait(1400)
console.log('backup',await state())
await shot('backup')
await p.keyboard.down('w');await wait(850);await p.keyboard.up('w')
await wait(300)
if((await state())[4]>3.65)throw Error('recovery movement')
if((await state())[0]!=='roof')throw Error('wrong backup')
if(movie){await p.close();await movie.saveAs(dir+'playthrough.webm')}
}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
