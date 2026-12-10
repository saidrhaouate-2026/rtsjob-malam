const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const dir = __dirname;
(async () => {
  // Version A5 de la fiche : même page, réduite (A5 = A4 x 0,7071)
  const src = fs.readFileSync(path.join(dir, 'fiche.html'), 'utf8')
    .replace('@page { size:A4; margin:0; }', '@page { size:A5; margin:0; }')
    .replace('.page { width:210mm; height:297mm;', '.page { zoom:0.70711; width:210mm; height:297mm;');
  fs.writeFileSync(path.join(dir, 'fiche-a5.html'), src);

  const b = await chromium.launch();
  const p = await b.newPage({ deviceScaleFactor: 3 });
  const go = async (f) => {
    await p.goto('file://' + path.join(dir, f));
    await p.evaluate(() => document.fonts.ready);
    await p.waitForTimeout(400);
  };
  await go('fiche-a5.html');
  await p.pdf({ path: path.join(dir, 'Hand-flyers-A5.pdf'), format: 'A5', printBackground: true });

  await go('carte.html');
  await p.pdf({ path: path.join(dir, 'Hand-carte-visite-85x55.pdf'), width: '85mm', height: '55mm', printBackground: true });
  const cards = await p.$$('.card');
  await cards[0].screenshot({ path: path.join(dir, 'carte-recto.png') });
  await cards[1].screenshot({ path: path.join(dir, 'carte-verso.png') });

  // Planche A4 : page 1 = 10 recto, page 2 = 10 verso, traits de coupe
  const img = (f) => fs.readFileSync(path.join(dir, f)).toString('base64');
  const sheet = (data) => '<section class="s">' +
    Array.from({ length: 10 }, () => '<img src="data:image/png;base64,' + data + '">').join('') + '</section>';
  await p.setContent('<style>@page{size:A4;margin:0}*{margin:0;padding:0}' +
    '.s{width:210mm;height:297mm;display:grid;grid-template-columns:85mm 85mm;grid-auto-rows:55mm;' +
    'justify-content:center;align-content:center;page-break-after:always}.s:last-child{page-break-after:auto}' +
    'img{width:85mm;height:55mm;display:block;outline:.1mm dashed #999}</style>' +
    sheet(img('carte-recto.png')) + sheet(img('carte-verso.png')));
  await p.pdf({ path: path.join(dir, 'Hand-cartes-planche-A4.pdf'), format: 'A4', printBackground: true });
  await p.screenshot({ path: path.join(dir, 'planche.png'), fullPage: false });

  // Aperçu A5 page 1
  await go('fiche-a5.html');
  await p.setViewportSize({ width: 560, height: 794 });
  await p.screenshot({ path: path.join(dir, 'a5-apercu.png') });
  await b.close();
})();
