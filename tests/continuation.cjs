const {chromium, firefox} = require('playwright-core')
const fs = require('fs')
const assert = require('node:assert/strict')
const gecko = process.argv.includes('--firefox')
const profile = fs.mkdtempSync(require('node:path').join(require('node:os').tmpdir(), 'thv-campaign-'))
const folder = gecko ? 'builds/browser/firefox/' : 'builds/browser/'
const url = (process.env.THV_URL || 'http://127.0.0.1:8072/') + 'index.html?qa'
const key = 'thv.director.campaign0'
let context, page, errors = 0

async function launch() {
  context = await (gecko ? firefox : chromium).launchPersistentContext(profile, {
    headless: false, viewport: {width: 1280, height: 720},
    ...(gecko ? {} : {channel: 'chrome'})
  })
  page = context.pages()[0]
  page.on('pageerror', error => { errors++; console.error(error.message) })
  page.on('console', msg => {
    if (msg.type() === 'error') { errors++; console.error(msg.text()) }
  })
  page.on('response', r => { if (r.status() >= 400) errors++ })
  await load()
  await page.bringToFront()
  console.log("Ready", await page.textContent("#notice"))
}

async function load() {
  await page.goto(url)
  await page.waitForSelector('#start:visible', {timeout: 90000})
}

async function shot(name) {
  await page.waitForTimeout(300)
  await page.screenshot({path: folder + name + '.png'})
}

async function click(id) {
  await page.waitForFunction(id => window.thv?.buttons[id], id)
  const [x, y] = await page.evaluate(id => thv.buttons[id], id)
  await page.mouse.move(x * 1280,y * 720)
  await page.waitForTimeout(120)
  await page.mouse.click(x * 1280, y * 720)
  await page.waitForTimeout(450)
  console.log(id,await page.evaluate(()=>[thv.mode,thv.stage,thv.captured,window.terraceActive]))
}

async function walk(station) {
  await page.waitForFunction(() => window.thv?.mode === 1)
  await page.bringToFront()
  await page.waitForTimeout(450)
  for (let retry=0; retry<3 && !await page.evaluate(()=>thv.captured); retry++) {
    await page.mouse.move(640,360)
    await page.mouse.click(640,360)
    await page.waitForTimeout(350)
  }
  console.log("capture",await page.evaluate(()=>[thv.captured, window.inRelay, window.terraceActive, !!document.pointerLockElement]))
  await page.waitForFunction(() => thv.captured, null, {timeout:5000})
  await page.keyboard.down('w')
  await page.waitForTimeout(350)
  if(!await page.evaluate(()=>thv.w)){
    await page.keyboard.up('w')
    await page.bringToFront()
    await page.keyboard.down('w')
  }
  await page.waitForFunction(station => station ? thv.station === station : thv.near, station)
  await page.keyboard.up('w')
  await page.keyboard.press('e')
  await page.waitForFunction(() => thv.mode === 2)
  await page.waitForTimeout(550)
}

async function run() {
  await launch()
  await page.click('#start')
  await page.waitForFunction(() => window.thv?.elapsed > 1)
  await page.waitForFunction(() => thv.speaker === 'Parent' && thv.speech > 0.1)
  console.log('PASS opening dialogue')
  await page.waitForTimeout(500)
  await shot('comic')
  await page.keyboard.press('Space')
  await walk('')
  await click('cut_mara')
  await click('later_receipt')
  await click('commit')
  await page.waitForFunction(() => thv.travel)
  await shot('departure')
  const saved = await page.evaluate(key => localStorage.getItem(key), key)
  assert.ok(saved)
  await context.close()
  await launch()
  assert.equal(await page.evaluate(key => localStorage.getItem(key), key),saved)
  await shot('continue-menu')
  await page.click('#continueGame')
  await page.waitForFunction(() => window.thv?.mode === 1 && thv.stage === 1)
  await shot('continued-mara')
  await walk('decision')
  await click('file')
  await click('commit')
  await page.waitForFunction(() => thv.stage === 2)
  await load()
  await page.click('#continueGame')
  await page.waitForFunction(() => window.thv?.buttons.later_case)
  await page.waitForTimeout(800)
  assert.equal(await page.evaluate(()=>!!document.pointerLockElement),false)
  await shot('continued-revision')
  await click('later_case')
  await shot('revised-case')
  await click('commit')
  await page.waitForFunction(() => thv.stage === 3)
  await page.waitForFunction(() => thv.speaker === 'Nia' && thv.speech > 0.1)
  console.log('PASS Nia speech transport')
  await page.waitForFunction(() => thv.elapsed > 4.4)
  await shot('nia-portrait')
  await page.waitForFunction(() => thv.mode === 1)
  console.log('PASS browser restart, interrupted cut, refresh, revised delivery')
  await page.evaluate(key => localStorage.setItem(key,'broken'),key)
  await load()
  assert.match(await page.textContent('#notice'), /Recovered/)
  await page.click('#continueGame')
  await page.waitForFunction(() => window.thv?.buttons.later_case)
  console.log('PASS corrupt primary recovery')
  await page.addInitScript(() => {
    Storage.prototype.getItem = Storage.prototype.setItem = () => { throw new Error('disabled') }
  })
  await load()
  assert.match(await page.textContent('#notice'), /unavailable/)
  await page.click('#start')
  await page.waitForFunction(() => window.thv?.elapsed > 1)
  await page.keyboard.press('Space')
  await page.waitForFunction(() => thv.mode === 1)
  await shot('no-storage')
  console.log('PASS unavailable storage')
  assert.equal(errors,0)
}

if (require.main === module) {
  run().catch(async error => { console.error(error); process.exitCode = 1; if(page)console.log(await page.evaluate(()=>window.thv)) })
    .finally(() => context?.close())
}
