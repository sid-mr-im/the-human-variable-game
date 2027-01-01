const {chromium}=require('playwright-core')
;(async()=>{
 const b=await chromium.launch({channel:'chrome',headless:true})
 try{
  const p=await b.newPage()
  await p.addInitScript(()=>{
   const orig=HTMLCanvasElement.prototype.getContext
   HTMLCanvasElement.prototype.getContext=function(id,...args){
    return id==='webgl2'?null:orig.call(this,id,...args)
   }
  })
  await p.goto('http://127.0.0.1:8072/')
  await p.waitForSelector('#retry',{timeout:10000})
  if(!(await p.locator('#notice').textContent()).includes('WebGL 2'))throw Error('missing reason')
  await p.screenshot({path:'builds/unsupported.png'})
  await Promise.all([p.waitForNavigation(),p.click('#retry')])
  await p.waitForSelector('#retry',{timeout:10000})
  console.log('WebGL2 withheld, diagnostic and retry pass')
 }finally{await b.close()}
})().catch(e=>{console.error(e.message);process.exitCode=1})
