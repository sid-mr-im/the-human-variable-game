// Reproduce a damaged primary with the second route's real penultimate journal.
const { chromium, firefox } = require('playwright-core')
const fs = require('node:fs')
const events = 'keys test phone nia depart family witness enter overhear leave window inspect_tag ask_leon secure receipt fallback forward inez open_booth listen send carbon privacy quiet appeal booking strike offer deal bookings trace ruth celia record'.split(' ')
const ff = process.argv.includes('--firefox')
const dir = process.env.REVIEW_DIR || 'builds/camera/'
fs.mkdirSync(dir, {recursive:true})
;(async () => {
 const browser = await (ff ? firefox : chromium).launch(ff ? {} : {channel:'chrome'})
 try {
  const p = await browser.newPage()
  await p.addInitScript(events => {
   localStorage.setItem('thv.field.1.0','broken')
   localStorage.setItem('thv.field.1.1',JSON.stringify({format:'field-1',events}))
   localStorage.setItem('thv.motion','true')
   let state
   Object.defineProperty(window,'fieldQA',{
    get(){return state},
    set(s){
     if(!window.firstRoof && s[0]==='roof' && !s[2])window.firstRoof=s
     state=s
    }
   })
  },events)
  await p.goto((process.env.BELL_URL || 'http://127.0.0.1:8072/')+'?qa')
  await p.waitForSelector('#continueGame',{timeout:180000})
  await p.click('#continueGame')
  await p.waitForFunction(()=>window.firstRoof)
  const first=await p.evaluate(()=>window.firstRoof)
  console.log('first roof frame',first)
  if(first[6]!==events.length || first[8]!=='Nia' || !first[12] || first[13]<2)throw Error('recovery framing')
  await p.screenshot({path:dir+(ff?'ff':'chrome')+'-first.png'})
  await p.keyboard.down('w')
  await p.waitForFunction(()=>fieldQA[4]<3.3)
  await p.keyboard.up('w')
  console.log('movement restored')
 } finally { await browser.close() }
})().catch(e=>{ console.error(e); process.exitCode=1 })
