// Direct production URL, no game probes. Sample browser animation callbacks separately.
const { chromium } = require('playwright-core')
const fs = require('fs')
;(async () => {
  const browser = await chromium.launch({channel:'chrome', headless:false})
  try {
    const page = await browser.newPage({viewport:{width:1920,height:1080}})
    const errors = []
    if(process.argv.includes('--deny-storage')){
      await page.addInitScript(()=>Object.defineProperty(window,'caches',{
        get(){throw new DOMException('Storage denied','SecurityError')}
      }))
    }
    page.on('pageerror', error => errors.push(error.message))
    page.on('requestfailed', request => errors.push(request.url()))
    page.on('console', msg => { if (msg.type()==='error') errors.push(msg.text()) })
    const url = process.env.THV_URL || 'http://127.0.0.1:8070/'
    const start = Date.now()
    await page.goto(url)
    await page.waitForSelector('#start:visible', {timeout:65000})
    const cold = Date.now()-start
    await page.click('#start')
    await page.waitForTimeout(900)
    await page.keyboard.press('Space')
    await page.waitForFunction(()=>!!document.pointerLockElement)
    await page.waitForTimeout(1200)
    await page.evaluate(()=>{
      let last
      window.samples=[]
      function tick(t){
        if(last) samples.push(t-last)
        last=t
        requestAnimationFrame(tick)
      }
      requestAnimationFrame(tick)
    })
    for(let i=0;i<4;i++){
      const key=i%2?'s':'w'
      await page.keyboard.down(key)
      await page.waitForTimeout(800)
      await page.keyboard.down('Shift')
      await page.waitForTimeout(360)
      await page.keyboard.up('Shift')
      await page.keyboard.up(key)
      await page.waitForTimeout(530)
    }
    const result = await page.evaluate(()=>{
      const a=samples.sort((x,y)=>x-y)
      return {canvas:[canvas.width,canvas.height],locked:!!document.pointerLockElement,
        n:a.length, fps:1000*a.length/a.reduce((s,t)=>s+t,0),
        milliseconds:[.5,.95,.99].map(q=>a[Math.floor(a.length*q)])}
    })
    const folder = 'builds/browser/'
    fs.mkdirSync(folder,{recursive:true})
    await page.screenshot({path:folder+'direct.png'})
    const cdp=await page.context().newCDPSession(page)
    const memory=await cdp.send('Runtime.getHeapUsage')
    const report={cold,result,memory,errors}
    console.log(report)
    fs.writeFileSync(folder+'direct.json',JSON.stringify(report,null,2))
    if(errors.length || !result.locked || result.n===0) throw Error('Direct play failed')
  } finally {
    await browser.close()
  }
})().catch(error=>{console.error(error);process.exitCode=1})
