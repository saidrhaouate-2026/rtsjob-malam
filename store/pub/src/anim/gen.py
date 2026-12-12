# Génère anim.html : animation de la vidéo Hand, pilotée image par image par render(t).
import pathlib
ROOT = pathlib.Path(__file__).resolve().parents[4]
CAP = f"file://{ROOT}/tool/captures/out"
FONT = f"file://{ROOT}/assets/fonts/Cairo.ttf"
LOGO = f"file://{ROOT}/store/icone-play-512.png"
html = r"""<!DOCTYPE html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><style>
@font-face { font-family: Cairo; src: url('FONT'); font-weight: 100 1000; }
*{margin:0;padding:0;box-sizing:border-box}
body{width:1080px;height:1920px;overflow:hidden;font-family:Cairo;background:#2563EB}
.scene{position:absolute;inset:0;overflow:hidden;display:none}
.abs{position:absolute}
.blob{position:absolute;border-radius:50%}
.brand{position:absolute;top:70px;left:0;right:0;display:flex;justify-content:center;align-items:center;gap:20px;direction:ltr}
.brand img{width:96px;height:96px;border-radius:24px}
.brand span{font-size:64px;font-weight:800;color:#17211E}
.title{position:absolute;top:200px;left:0;right:0;display:flex;justify-content:center;gap:26px;font-size:92px;font-weight:800;color:#2563EB}
.title span,.big span{display:inline-block}
.sub{position:absolute;top:340px;left:60px;right:60px;text-align:center;font-size:44px;font-weight:600;color:#3B4643}
.phone{position:absolute;left:220px;top:520px;width:640px;height:1106px;border-radius:70px;background:#0B0F0E;padding:20px;
 box-shadow:0 50px 90px rgba(10,20,40,.28)}
.screen{position:relative;width:600px;height:1066px;border-radius:52px;overflow:hidden}
.raw{position:absolute;left:0;top:0;width:1030px;height:1830px;transform:scale(0.58252);transform-origin:0 0}
.raw>*{position:absolute}
.crop{background-repeat:no-repeat;border-radius:44px}
.ripple{border-radius:50%;background:rgba(37,99,235,.35);border:6px solid rgba(255,255,255,.9)}
.wipe{position:absolute;top:0;bottom:0;width:1300px;left:0;background:#F2A33A;z-index:50;display:none}
</style></head><body>

<!-- SCÈNE 1 -->
<div class="scene" id="s1" style="background:#2563EB">
  <div class="blob" id="s1b1" style="width:520px;height:520px;background:#3B74F0;left:-160px;top:120px"></div>
  <div class="blob" id="s1b2" style="width:380px;height:380px;background:#F2A33A;opacity:.18;right:-120px;bottom:200px"></div>
  <img id="s1logo" class="abs" src="LOGO" style="width:300px;left:390px;top:470px;border-radius:70px">
  <div class="big abs" id="s1t" style="top:860px;left:0;right:0;display:flex;justify-content:center;gap:30px;font-size:120px;font-weight:800;color:#fff">
    <span>عندك</span><span>عطب</span><span>فالدار؟</span></div>
  <div class="abs" id="s1s" style="top:1060px;left:0;right:0;text-align:center;font-size:54px;font-weight:600;color:#DCE6FF">سباك، كهربائي، صباغ… فطنجة</div>
</div>

<!-- SCÈNE 2 : nouvelle demande -->
<div class="scene" id="s2" style="background:#F6F4EF">
  <div class="blob" id="s2b" style="width:700px;height:700px;background:#E3EBFD;left:-250px;top:900px"></div>
  <div class="brand"><img src="LOGO"><span>Hand</span></div>
  <div class="title" id="s2t"><span>١</span><span>·</span><span>اختار</span><span>الحرفة</span></div>
  <div class="sub" id="s2s">وصف المشكل، زيد صورة ولا رسالة صوتية</div>
  <div class="phone" id="s2p"><div class="screen"><div class="raw">
    <img src="CAP/c_new.png" style="left:0;top:0;width:1030px">
    <div id="s2cover" style="top:1270px;height:80px;left:200px;width:740px;background:#fff"></div>
    <div id="s2caret" style="top:1280px;width:5px;height:60px;background:#2563EB"></div>
    <div class="ripple" id="s2r1"></div><div class="ripple" id="s2r2"></div>
  </div></div></div>
</div>

<!-- SCÈNE 3 : offres -->
<div class="scene" id="s3" style="background:#F6F4EF">
  <div class="blob" id="s3b" style="width:700px;height:700px;background:#FDEBD0;right:-260px;top:950px"></div>
  <div class="brand"><img src="LOGO"><span>Hand</span></div>
  <div class="title" id="s3t"><span>٢</span><span>·</span><span>توصّل</span><span>بالعروض</span></div>
  <div class="sub" id="s3s">كل حرفي كيعطيك ثمنو ووقت الوصول</div>
  <div class="phone" id="s3p"><div class="screen"><div class="raw">
    <img src="CAP/c_offers.png" style="left:0;top:0;width:1030px">
    <div style="left:20px;top:440px;width:990px;height:1390px;background:#F6F4EF"></div>
    <div id="s3h" class="crop" style="left:560px;top:450px;width:440px;height:60px;border-radius:0;background-image:url(CAP/c_offers.png);background-position:-560px -450px"></div>
    <div id="s3c1" class="crop" style="left:40px;top:530px;width:950px;height:596px;background-image:url(CAP/c_offers.png);background-position:-40px -530px"></div>
    <div id="s3c2" class="crop" style="left:40px;top:1150px;width:950px;height:466px;background-image:url(CAP/c_offers.png);background-position:-40px -1150px"></div>
    <div id="s3c3" class="crop" style="left:40px;top:1670px;width:950px;height:160px;border-radius:44px 44px 0 0;background-image:url(CAP/c_offers.png);background-position:-40px -1670px"></div>
    <div id="s3ring" style="left:36px;top:526px;width:958px;height:604px;border-radius:48px;border:10px solid #F2A33A"></div>
    <div class="ripple" id="s3r"></div>
  </div></div></div>
  <div id="s3ok" class="abs" style="left:150px;top:820px;width:150px;height:150px;border-radius:50%;background:#F2A33A;color:#fff;font-size:100px;font-weight:800;display:flex;align-items:center;justify-content:center;box-shadow:0 20px 40px rgba(0,0,0,.2)">✓</div>
</div>

<!-- SCÈNE 4 : carte -->
<div class="scene" id="s4" style="background:#F6F4EF">
  <div class="blob" id="s4b" style="width:700px;height:700px;background:#E3EBFD;left:-260px;top:1000px"></div>
  <div class="brand"><img src="LOGO"><span>Hand</span></div>
  <div class="title" id="s4t"><span>٣</span><span>·</span><span>اختار</span><span>الأنسب</span></div>
  <div class="sub" id="s4s">شوف الحرفيين القريبين منك على الخريطة</div>
  <div class="phone" id="s4p"><div class="screen"><div class="raw">
    <img src="CAP/c_map.png" style="left:0;top:0;width:1030px">
    <div style="left:0;top:140px;width:1030px;height:800px;background:#E5E8EF"></div>
    <div id="s4pulse" style="width:100px;height:100px;border-radius:50%;background:rgba(37,99,235,.25)"></div>
    <div style="left:499px;top:524px;width:32px;height:32px;border-radius:50%;background:#2563EB;border:7px solid #fff;box-shadow:0 2px 8px rgba(0,0,0,.3)"></div>
    PINS
    <div style="left:0;top:1160px;width:1030px;height:670px;background:#F6F4EF"></div>
    <div id="s4l1" class="crop" style="left:40px;top:1170px;width:950px;height:216px;background-image:url(CAP/c_map.png);background-position:-40px -1170px"></div>
    <div id="s4l2" class="crop" style="left:40px;top:1415px;width:950px;height:216px;background-image:url(CAP/c_map.png);background-position:-40px -1415px"></div>
    <div id="s4l3" class="crop" style="left:40px;top:1660px;width:950px;height:170px;border-radius:44px 44px 0 0;background-image:url(CAP/c_map.png);background-position:-40px -1660px"></div>
    <div class="ripple" id="s4r"></div>
  </div></div></div>
</div>

<!-- SCÈNE 5 : fin -->
<div class="scene" id="s5" style="background:#2563EB">
  <div class="blob" id="s5b1" style="width:600px;height:600px;background:#3B74F0;right:-200px;top:100px"></div>
  <div class="blob" id="s5b2" style="width:420px;height:420px;background:#F2A33A;opacity:.18;left:-140px;bottom:180px"></div>
  <img id="s5logo" class="abs" src="LOGO" style="width:320px;left:380px;top:380px;border-radius:76px">
  <div class="big abs" id="s5h" style="top:760px;left:0;right:0;display:flex;justify-content:center;direction:ltr;font-size:190px;font-weight:800;color:#fff">
    <span>H</span><span>a</span><span>n</span><span>d</span></div>
  <div class="abs" id="s5t" style="top:1010px;left:0;right:0;text-align:center;font-size:84px;font-weight:800;color:#fff">حرفي قريب منك</div>
  <div class="abs" id="s5c" style="top:1200px;left:300px;width:480px;height:140px;border-radius:70px;background:#F2A33A;color:#121A18;font-size:58px;font-weight:800;display:flex;align-items:center;justify-content:center">حمّل التطبيق</div>
</div>

<div class="wipe" id="wipe"></div>

<script>
const C=(x)=>Math.max(0,Math.min(1,x));
const P=(t,a,b)=>C((t-a)/(b-a));
const out3=(x)=>1-Math.pow(1-x,3);
const back=(x)=>{const c1=1.7,c3=c1+1;return x<=0?0:1+c3*Math.pow(x-1,3)+c1*Math.pow(x-1,2)};
const $=(id)=>document.getElementById(id);
function pop(el,p,from=0.3){el.style.opacity=C(p*3);el.style.transform=`scale(${from+(1-from)*back(p)})`}
function rise(el,p,dy=60){const e=out3(p);el.style.opacity=e;el.style.transform=`translateY(${(1-e)*dy}px)`}
function words(id,t0,step){[...$(id).children].forEach((s,i)=>{const p=P(window.T,t0+i*step,t0+i*step+0.45);s.style.opacity=C(p*2.5);s.style.transform=`translateY(${(1-back(p))*70}px) scale(${0.6+0.4*back(p)})`})}
function ripple(id,cx,cy,t0){const el=$(id),p=P(window.T,t0,t0+0.55);const r=30+130*out3(p);
 el.style.display=(p>0&&p<1)?'block':'none';el.style.left=(cx-r)+'px';el.style.top=(cy-r)+'px';el.style.width=el.style.height=2*r+'px';el.style.opacity=1-p}
function phoneIn(id,t0,t1,s0,s1){const p=out3(P(window.T,t0,t0+0.7));const z=1+0.04*P(window.T,t0,t1);
 $(id).style.transform=`translateY(${(1-p)*700}px) scale(${z})`;$(id).style.opacity=C(p*2)}
function drift(id,t,ax,ay,sp){$(id).style.transform=`translate(${Math.sin(t*sp)*ax}px,${Math.cos(t*sp*0.8)*ay}px)`}
const B=[0,2.5,6,9.5,13,99];
function render(t){window.T=t;
 const k=B.findIndex((b,i)=>t>=b&&t<B[i+1]);
 for(let i=1;i<=5;i++)$('s'+i).style.display=(i===k+1)?'block':'none';
 // volet orange aux transitions
 const w=$('wipe');w.style.display='none';
 for(const T of [2.5,6,9.5,13]){ if(t>T-0.32&&t<T+0.32){const q=(t-(T-0.32))/0.64;w.style.display='block';
   const x= q<0.5 ? 1080*(1-out3(q*2)) - 110 : -1300*out3((q-0.5)*2) - 110; w.style.transform=`translateX(${x}px) skewX(-8deg)`}}
 // 1
 drift('s1b1',t,40,30,1.3);drift('s1b2',t,30,40,1.1);
 const lp=P(t,0.05,0.65);$('s1logo').style.opacity=C(lp*3);$('s1logo').style.transform=`translateY(${(1-back(lp))*-260}px) rotate(${(1-out3(lp))*-12}deg)`;
 words('s1t',0.55,0.22);rise($('s1s'),P(t,1.35,1.9));
 // 2
 drift('s2b',t,50,30,0.9);words('s2t',2.6,0.12);rise($('s2s'),P(t,2.95,3.4));phoneIn('s2p',2.75,6);
 {const p=P(t,3.85,5.0);$('s2cover').style.width=(740*(1-p))+'px';const c=$('s2caret');c.style.left=(200+740*(1-p)-8)+'px';c.style.opacity=(t>3.7&&t<5.4&&(Math.floor(t*4)%2===0||p<1))?1:0}
 ripple('s2r1',861,340,3.45);ripple('s2r2',758,1635,5.15);
 // 3
 drift('s3b',t,50,30,0.9);words('s3t',6.1,0.12);rise($('s3s'),P(t,6.45,6.9));phoneIn('s3p',6.2,9.5);
 rise($('s3h'),P(t,6.7,7.1),30);
 [['s3c1',6.95],['s3c2',7.35],['s3c3',7.7]].forEach(([id,a])=>{const p=P(t,a,a+0.55);const el=$(id);el.style.opacity=C(p*2.5);el.style.transform=`translateX(${(1-back(p))*-420}px) scale(${0.9+0.1*out3(p)})`});
 ripple('s3r',290,1020,8.25);
 {const p=P(t,8.4,8.75);$('s3ring').style.opacity=p;pop($('s3ok'),P(t,8.55,9.05),0.2)}
 // 4
 drift('s4b',t,50,30,0.9);words('s4t',9.6,0.12);rise($('s4s'),P(t,9.95,10.4));phoneIn('s4p',9.7,13);
 {const q=((t-9.9)%1.2+1.2)%1.2/1.2;const r=40+160*q;const el=$('s4pulse');el.style.left=(515-r)+'px';el.style.top=(540-r)+'px';el.style.width=el.style.height=2*r+'px';el.style.opacity=t>9.9?(1-q):0}
 [['pin1',10.25],['pin2',10.45],['pin3',10.65],['pin4',10.85],['pin5',11.0]].forEach(([id,a])=>{const p=P(t,a,a+0.45);const el=$(id);el.style.opacity=C(p*3);el.style.transform=`translateY(${(1-back(p))*-260}px)`});
 [['s4l1',10.6],['s4l2',10.8],['s4l3',11.0]].forEach(([id,a])=>rise($(id),P(t,a,a+0.5),220));
 ripple('s4r',176,1277,11.9);
 // 5
 drift('s5b1',t,40,40,1.2);drift('s5b2',t,30,40,1.0);
 {const p=P(t,13.1,13.7);$('s5logo').style.opacity=C(p*3);$('s5logo').style.transform=`scale(${0.2+0.8*back(p)}) rotate(${(1-out3(p))*20}deg)`}
 [...$('s5h').children].forEach((s,i)=>{const p=P(t,13.55+i*0.09,13.95+i*0.09);s.style.opacity=C(p*2.5);s.style.transform=`translateY(${(1-back(p))*120}px)`});
 rise($('s5t'),P(t,14.05,14.5));
 {const p=P(t,14.4,14.9);const pulse=t>15?1+0.05*Math.sin((t-15)*7):1;$('s5c').style.opacity=C(p*2);$('s5c').style.transform=`scale(${(0.5+0.5*back(p))*pulse})`}
}
render(0);
</script></body></html>"""
pin = '<svg id="{id}" style="position:absolute;left:{x}px;top:{y}px" width="70" height="92" viewBox="0 0 24 32"><path d="M12 0C5.4 0 0 5.4 0 12c0 9 12 20 12 20s12-11 12-20C24 5.4 18.6 0 12 0z" fill="#2563EB"/><circle cx="12" cy="12" r="4.5" fill="#fff"/></svg>'
pins = [(484, 470), (381, 568), (638, 608), (300, 330), (760, 380)]
PINS = ''.join(pin.format(id=f'pin{i+1}', x=x - 35, y=y - 50) for i, (x, y) in enumerate(pins))
html = html.replace('FONT', FONT).replace('LOGO', LOGO).replace('CAP', CAP).replace('PINS', PINS)
(pathlib.Path(__file__).parent / 'anim.html').write_text(html, encoding='utf-8')
print('ok')
