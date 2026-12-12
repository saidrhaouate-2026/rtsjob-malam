// Captures de contrôle à quelques instants (ou toutes les images avec --all).
const { chromium } = require('playwright'); const path = require('path'); const fs = require('fs');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1080, height: 1920 } });
  await p.goto('file://' + path.resolve(__dirname, 'anim.html'));
  await p.evaluate(() => document.fonts.ready); await p.waitForTimeout(500);
  const all = process.argv[2] === '--all';
  const dir = path.resolve(__dirname, all ? 'frames' : 'check'); fs.mkdirSync(dir, { recursive: true });
  const times = all ? Array.from({ length: Math.round(16.5 * 30) }, (_, i) => i / 30) : process.argv.slice(2).map(Number);
  for (let i = 0; i < times.length; i++) {
    await p.evaluate(t => render(t), times[i]);
    await p.screenshot({ path: path.join(dir, all ? `f${String(i).padStart(4, '0')}.jpg` : `t${times[i]}.jpg`), type: 'jpeg', quality: 92 });
  }
  await b.close();
})();
