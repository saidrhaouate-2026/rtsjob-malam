// Transforme chaque page HTML en image PNG 1080 x 1920.
const { chromium } = require('playwright');
const path = require('path');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  for (const n of process.argv.slice(2)) {
    await p.goto('file://' + path.resolve(__dirname, 'html', n + '.html'));
    await p.evaluate(() => document.fonts.ready);
    await p.waitForTimeout(300);
    await p.screenshot({ path: path.resolve(__dirname, 'frames', n + '.png') });
  }
  await b.close();
})();
