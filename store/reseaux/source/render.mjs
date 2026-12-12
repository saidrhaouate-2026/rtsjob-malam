import { createRequire } from 'module'; const require=createRequire('/opt/node-tools/');
const { chromium } = require('playwright');
const b=await chromium.launch(); const p=await b.newPage({viewport:{width:1800,height:1500}});
await p.goto('file://'+process.cwd()+'/kit.html'); await p.evaluate(()=>document.fonts.ready); await p.waitForTimeout(500);
const out={cover:'couverture-facebook-1640x624.png',p1:'post-1-clients.png',p2:'post-2-artisans.png',p3:'post-3-comment-ca-marche.png'};
for (const [id,f] of Object.entries(out)) await p.locator('#'+id).screenshot({path:'../'+f});
await b.close();
