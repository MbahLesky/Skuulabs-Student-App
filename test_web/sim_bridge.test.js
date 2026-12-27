// Checks the bridge between the app and the real pendulum sim, in Chromium:
// the page the app builds (assets/sims/pendulum.html with window.SKUU_PARAMS put in) opens
// without errors, the language reaches the sim, and the app's read-back script (copied from
// lib/screens/bench_screen.dart, so the two can't drift) returns the learner's table and g.
// Run from the app folder:  node test_web/sim_bridge.test.js   (needs Playwright with Chromium)
const fs = require('fs');
const path = require('path');
const assert = require('assert');
const { chromium } = require('playwright');

const APP = path.resolve(__dirname, '..');
const SIM = fs.readFileSync(path.join(APP, 'assets/sims/pendulum.html'), 'utf8');
const DART = fs.readFileSync(path.join(APP, 'lib/screens/bench_screen.dart'), 'utf8');
const READ_JS = DART.match(/const readResultsJs = '''([\s\S]*?)''';/)[1];
const DEG = Math.PI / 180;

// The same as withParams() in bench_screen.dart
function withParams(html, params) {
  const tag = '<script>window.SKUU_PARAMS=' + JSON.stringify(params) + ';</script>';
  const i = html.indexOf('<head>');
  return i < 0 ? tag + html : html.slice(0, i + 6) + tag + html.slice(i + 6);
}

// ---------- Driving the bench by hand (as in the sims repo's own browser test) ----------
async function where(page) {
  return page.evaluate(() => {
    const r = document.getElementById('canvas').getBoundingClientRect();
    const L = window.SKUU_SIM._debug.layout(r.width, r.height);
    const b = window.SKUU_SIM._debug.bob(r.width, r.height);
    return { pivot: { x: L.pivot.x + r.left, y: L.pivot.y + r.top }, pxPerCm: L.pxPerCm,
      bob: { x: b.x + r.left, y: b.y + r.top },
      watch: { x: L.watch.x + r.left + L.watch.w / 2, y: L.watch.y + r.top + L.watch.h * 0.6 } };
  });
}
async function drag(page, a, b) {
  await page.mouse.move(a.x, a.y); await page.mouse.down();
  for (let i = 1; i <= 10; i++) await page.mouse.move(a.x + (b.x - a.x) * i / 10, a.y + (b.y - a.y) * i / 10);
  await page.mouse.up();
}
const st = (page) => page.evaluate(() => window.SKUU_SIM._debug.getState());
async function doLength(page, k, cm) {
  let w = await where(page);
  await drag(page, w.bob, { x: w.bob.x, y: w.pivot.y + cm * w.pxPerCm });
  const l = (await st(page)).length;
  const row = page.locator('table.results tbody tr').nth(k - 1);
  await row.locator('input').nth(0).fill((Math.round(l * 10) / 10).toFixed(1));
  w = await where(page);
  const len = Math.hypot(w.bob.x - w.pivot.x, w.bob.y - w.pivot.y);
  await drag(page, w.bob, { x: w.pivot.x + Math.sin(8 * DEG) * len, y: w.pivot.y + Math.cos(8 * DEG) * len });
  const T = await page.evaluate(() => window.SKUU_SIM._debug.period());
  await page.mouse.click(w.watch.x, w.watch.y);
  await page.evaluate((s) => window.SKUU_SIM._debug.run(s), 20 * T);
  await page.mouse.click(w.watch.x, w.watch.y);
  await row.locator('input').nth(1).fill('20');
}
const cardClick = (page, name) => page.locator('#step').getByRole('button', { name, exact: true }).click();
const readBack = async (page) => JSON.parse(await page.evaluate(READ_JS));

// ---------- Runner ----------
let passed = 0, failed = 0;
async function test(name, viewport, params, fn) {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport });
  const errors = [];
  page.on('pageerror', (e) => errors.push(e.message));
  try {
    await page.setContent(withParams(SIM, params));
    await page.waitForTimeout(150);
    await fn(page);
    assert.deepStrictEqual(errors, [], 'page errors');
    passed++; console.log('ok    ' + name);
  } catch (e) {
    failed++; console.log('FAIL  ' + name + '\n      ' + String(e.message).split('\n').slice(0, 5).join('\n      '));
  }
  await browser.close();
}

(async () => {
  await test('opens on a phone in English, and a fresh bench reads back as an empty table', { width: 390, height: 780 }, { lang: 'en' }, async (page) => {
    assert.ok(await page.getByText('Simple pendulum').first().isVisible());
    assert.deepStrictEqual(await readBack(page), { readings: [], g: null });
  });

  await test('the lab card language reaches the sim: French', { width: 390, height: 780 }, { lang: 'fr' }, async (page) => {
    assert.ok(await page.getByText('Pendule simple').first().isVisible());
  });

  await test('one length done: one reading comes back, no g yet', { width: 1280, height: 800 }, { lang: 'en' }, async (page) => {
    await doLength(page, 1, 30);
    const r = await readBack(page);
    assert.strictEqual(r.readings.length, 1);
    assert.ok(Math.abs(r.readings[0].l - 30) < 1, 'l ' + r.readings[0].l);
    assert.strictEqual(r.readings[0].n, 20);
    assert.ok(r.readings[0].t > 20 && r.readings[0].t < 25, 't for 20 swings ' + r.readings[0].t);
    assert.strictEqual(r.g, null);
  });

  await test('five lengths and a line: g comes back close to 9.8', { width: 1280, height: 800 }, { lang: 'en' }, async (page) => {
    const L = [30, 40, 50, 60, 70];
    for (let i = 0; i < L.length; i++) {
      await doLength(page, i + 1, L[i]);
      if (i < L.length - 1) await cardClick(page, 'Next length');
    }
    await cardClick(page, 'Plot the graph');
    // put the line on the least-squares fit, from the page's own model
    const fit = await page.evaluate(() => { const m = window.SKUU_MODEL; return m.bestFit(m.points(window.SKUU_SIM._debug.getState().rows)); });
    for (const [end, x] of [['a', 10], ['b', 80]]) {
      await page.locator('.group canvas').scrollIntoViewIfNeeded();
      const f = await page.evaluate(() => window.SKUU_SIM._debug.graphFrame());
      const s = await st(page);
      const px = (x, y) => ({ x: f.x + f.left + x / f.xMax * (f.right - f.left), y: f.y + f.bottom - y / f.yMax * (f.bottom - f.top) });
      await drag(page, px(s.line[end].x, s.line[end].y), px(x, fit.c + fit.m * x));
    }
    await cardClick(page, 'Find g from my line');
    const r = await readBack(page);
    assert.strictEqual(r.readings.length, 5);
    assert.ok(Math.abs(r.g - 9.81) < 0.3, 'g ' + r.g);
  });

  console.log(`\n${passed} passed, ${failed} failed`);
  process.exit(failed ? 1 : 0);
})();
