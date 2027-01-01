const {chromium,firefox}=require('playwright-core'), fs=require('fs')
;(async()=>{
const ff=process.argv.includes('--firefox'), name=ff?'ff':'chrome'
const b=await (ff?firefox.launch({headless:false}):chromium.launch({channel:'chrome',headless:false}))
try{
const p=await b.newPage({viewport:{width:1360,height:768}})
const wait=n=>p.waitForTimeout(n)
p.on('pageerror',e=>console.log('ERROR',e.message))
p.on('console',m=>{if(m.type()==='error'||/error|fail/i.test(m.text()))console.log(m.text().slice(0,180))})
p.on('response',r=>{if(r.status()>=400)console.log(r.status(),r.url())})
const shot=async n=>p.screenshot({path:'builds/'+name+n+'.png'})
await p.addInitScript(()=>{
window.deltas=[]
let prev=0
function tick(t){if(prev)window.deltas.push(t-prev);prev=t;requestAnimationFrame(tick)}
requestAnimationFrame(tick)
})
let start=Date.now()
await p.goto('http://127.0.0.1:8072/?qa')
await p.waitForSelector('#start',{timeout:100000})
console.log('cold',Date.now()-start,await p.evaluate(()=>performance.getEntriesByType('resource').reduce((a,b)=>a+b.transferSize,0)))
await shot('menu')
await p.click('#start')
await wait(1300)
await shot('start')
start=Date.now()
const plan=ff?'trim pad desk shift summon private records time source seal ring share trace quiet admit break hide names union voice veto stay':'joke photo desk index summon public records notice law appeal board keep ask hold cert obey own trial editor order joint warn'
for(let i=0;i<90;i++){
 let state=await p.evaluate(()=>window.bellQA)
 if(!state)throw Error('no qa')
 let [scene,ids,actor,step]=state
 if(!i||ids.length>1||['credits','end'].includes(scene))console.log(scene,step)
 if(['walk','mara','press','test','switch','last','end'].includes(scene))await shot(scene)
 if(scene==='end')break
 let pick=ids.findIndex(x=>plan.split(' ').includes(x))
 if(pick<0)pick=0
 await p.keyboard.press('Digit'+(pick+1))
 await p.waitForFunction(k=>window.bellQA[3]>k,step,{timeout:4500})
 await wait(480)
}
console.log('run',Date.now()-start,await p.evaluate(()=>{let a=deltas.sort((x,y)=>x-y);return [a[a.length>>1],a[Math.floor(a.length*.95)],theme.currentTime,theme.paused,window.bellQA]}))
start=Date.now()
await p.reload()
await p.waitForSelector('#continueGame',{timeout:60000})
console.log('warm',Date.now()-start)
await p.click('#continueGame')
await wait(900)
console.log('restored',await p.evaluate(()=>window.bellQA))
}finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
