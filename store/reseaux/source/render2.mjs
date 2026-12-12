import { createRequire } from 'module'; const require=createRequire('/opt/node-tools/');
const { chromium } = require('playwright');
const b=await chromium.launch(); const p=await b.newPage({viewport:{width:1200,height:2000}});
await p.goto('file://'+process.cwd()+'/profils.html'); await p.evaluate(()=>document.fonts.ready); await p.waitForTimeout(400);
const out={h1:'instagram-story-a-la-une-clients.png',h2:'instagram-story-a-la-une-artisans.png',h3:'instagram-story-a-la-une-tuto.png',h4:'instagram-story-a-la-une-contact.png',tk:'tiktok-couverture-video-1080x1920.png'};
for (const [id,f] of Object.entries(out)) await p.locator('#'+id).screenshot({path:'../'+f});
await b.close();
