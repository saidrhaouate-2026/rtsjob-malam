# Vidéo Hand, style « Canva » (bleu marine / doré / blanc, gros mots animés, outils illustrés)
# avec les VRAIES captures de l'application dans le téléphone. Génère anim.html, piloté par render(t).
import pathlib
ROOT = pathlib.Path(__file__).resolve().parents[4]
CAP = f"file://{ROOT}/tool/captures/out"
FONT = f"file://{ROOT}/assets/fonts/Cairo.ttf"
LOGO = f"file://{ROOT}/store/icone-play-512.png"
NAVY, GOLD, BLUE = '#0F1B2D', '#E9B44C', '#2563EB'

# Icônes (tracés Material Icons, licence Apache 2.0), dessinées avec un dégradé et une ombre.
PATHS = {
 'wrench': "M22.7 19l-9.1-9.1c.9-2.3.4-5-1.5-6.9-2-2-5-2.4-7.4-1.3L9 6 6 9 1.6 4.7C.4 7.1.9 10.1 2.9 12.1c1.9 1.9 4.6 2.4 6.9 1.5l9.1 9.1c.4.4 1 .4 1.4 0l2.3-2.3c.5-.4.5-1.1.1-1.4z",
 'drop': "M12 2c-5.33 4.55-8 8.48-8 11.8 0 4.98 3.8 8.2 8 8.2s8-3.22 8-8.2c0-3.32-2.67-7.25-8-11.8z",
 'brush': "M18 4V3c0-.55-.45-1-1-1H5c-.55 0-1 .45-1 1v4c0 .55.45 1 1 1h12c.55 0 1-.45 1-1V6h1v4H9v11c0 .55.45 1 1 1h2c.55 0 1-.45 1-1v-9h8V4h-3z",
 'bulb': "M9 21c0 .55.45 1 1 1h4c.55 0 1-.45 1-1v-1H9v1zm3-19C8.14 2 5 5.14 5 9c0 2.38 1.19 4.47 3 5.74V17c0 .55.45 1 1 1h6c.55 0 1-.45 1-1v-2.26c1.81-1.27 3-3.36 3-5.74 0-3.86-3.14-7-7-7z",
 'pin': "M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z",
 'bolt': "M7 2v11h3v9l7-12h-4l4-8z",
}
GRAD = {'navy': ('#3A5378', '#0F1B2D'), 'gold': ('#FFD889', '#C98F22'), 'blue': ('#7FB2FF', '#1D5FD6'), 'white': ('#FFFFFF', '#D7DEE8')}
def icon(id, kind, col, size, x, y, rot=0):
    a, b = GRAD[col]
    return (f'<svg id="{id}" class="ico" style="left:{x}px;top:{y}px;width:{size}px;height:{size}px" data-rot="{rot}" viewBox="0 0 24 24">'
            f'<defs><linearGradient id="g{id}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient></defs>'
            f'<path d="{PATHS[kind]}" fill="url(#g{id})"/></svg>')

def phone(id, cap, inner='', w=600):
    return (f'<div class="phone" id="{id}"><div class="screen"><div class="raw">'
            f'<img src="{CAP}/{cap}" style="left:0;top:0;width:1030px">{inner}</div></div><div class="notch"></div></div>')

def crop(id, cap, x, y, w, h, extra=''):
    return f'<div id="{id}" class="crop" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background-image:url({CAP}/{cap});background-position:-{x}px -{y}px;{extra}"></div>'

def words(id, lines, style):
    # chaque ligne est un bloc ; chaque mot un <span> animé
    out = f'<div id="{id}" class="words" style="{style}">'
    for ln in lines:
        out += '<div class="ln">' + ''.join(f'<span>{w}</span>' if not w.endswith('؟') else f'<span>{w[:-1]}<b class="q">؟</b></span>' for w in ln.split()) + '</div>'
    return out + '</div>'

speed = ''.join(f'<div class="spd" style="transform:rotate({a}deg)"><i></i></div>' for a in range(0, 360, 30))

html = f"""<!DOCTYPE html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><style>
@font-face {{ font-family: Cairo; src: url('{FONT}'); font-weight: 100 1000; }}
*{{margin:0;padding:0;box-sizing:border-box}}
body{{width:1080px;height:1920px;overflow:hidden;font-family:Cairo;background:{NAVY}}}
.scene{{position:absolute;inset:0;overflow:hidden;display:none}}
.abs{{position:absolute}}
.ico{{position:absolute;overflow:visible;filter:drop-shadow(0 18px 18px rgba(0,0,0,.28))}}
.words{{position:absolute;left:0;right:0;text-align:center;font-weight:800;line-height:1.15}}
.words .ln{{display:flex;justify-content:center;gap:.28em}}
.words span{{display:inline-block}}
.q{{color:#E9B44C;display:inline-block}}
.disc{{position:absolute;border-radius:50%}}
.phone{{position:absolute;width:640px;height:1106px;border-radius:78px;background:{NAVY};padding:20px;
  box-shadow:0 50px 90px rgba(10,20,40,.35), inset 0 0 0 3px #2B3B55}}
.notch{{position:absolute;top:34px;left:270px;width:100px;height:14px;border-radius:7px;background:#000;opacity:.0}}
.screen{{position:relative;width:600px;height:1066px;border-radius:58px;overflow:hidden;background:#F6F4EF}}
.raw{{position:absolute;left:0;top:0;width:1030px;height:1830px;transform:scale(0.58252);transform-origin:0 0}}
.raw>*{{position:absolute}}
.crop{{background-repeat:no-repeat;border-radius:44px}}
.ripple{{border-radius:50%;background:rgba(233,180,76,.45);border:7px solid #fff}}
.spd{{position:absolute;left:50%;top:50%;width:0;height:0}}
.spd i{{position:absolute;left:470px;top:-3px;width:120px;height:6px;border-radius:3px;background:{NAVY};opacity:.5}}
</style></head><body>

<!-- 1 : accroche -->
<div class="scene" id="s1" style="background:{NAVY}">
  {words('s1w', ['عطل', 'في البيت؟'], 'top:600px;font-size:210px;color:#fff')}
  {icon('s1i1','wrench','gold',150,110,260,-20)}{icon('s1i2','drop','blue',120,820,300,10)}{icon('s1i3','bolt','gold',130,830,1450,15)}
</div>

<!-- 2 : publier -->
<div class="scene" id="s2" style="background:{GOLD}">
  {words('s2w', ['انشر طلبك', 'واقترح سعرك'], f'top:110px;font-size:118px;color:{NAVY}')}
  <div class="disc" id="s2d" style="width:900px;height:900px;left:90px;top:760px;background:#F4CD7A"></div>
  {phone('s2p','c_new.png', '<div id="s2cover" style="top:1270px;height:80px;left:200px;width:740px;background:#fff"></div><div id="s2caret" style="top:1280px;width:5px;height:60px;background:#2563EB"></div><div class="ripple" id="s2r1"></div><div class="ripple" id="s2r2"></div>')}
  {icon('s2i1','wrench','navy',230,40,620,-25)}{icon('s2i2','drop','blue',170,850,640,8)}{icon('s2i3','brush','white',200,830,1500,12)}
</div>

<!-- 3 : offres -->
<div class="scene" id="s3" style="background:#FFFFFF">
  {words('s3w', ['اختر عرض', 'الحرفي الأنسب'], f'top:110px;font-size:118px;color:{NAVY}')}
  <div class="disc" id="s3d" style="width:940px;height:940px;left:70px;top:740px;background:{GOLD}"></div>
  <div id="s3spd" class="abs" style="left:540px;top:1200px">{speed}</div>
  {phone('s3p','c_offers.png',
    '<div style="left:20px;top:440px;width:990px;height:1390px;background:#F6F4EF"></div>'
    + crop('s3h','c_offers.png',560,450,440,60,'border-radius:0')
    + crop('s3c1','c_offers.png',40,530,950,596)
    + crop('s3c2','c_offers.png',40,1150,950,466)
    + crop('s3c3','c_offers.png',40,1670,950,160,'border-radius:44px 44px 0 0')
    + f'<div id="s3ring" style="left:34px;top:524px;width:962px;height:608px;border-radius:48px;border:12px solid {GOLD}"></div><div class="ripple" id="s3r"></div>')}
  <div id="s3ok" class="abs" style="left:110px;top:900px;width:170px;height:170px;border-radius:50%;background:{NAVY};color:{GOLD};font-size:110px;font-weight:800;display:flex;align-items:center;justify-content:center;box-shadow:0 20px 40px rgba(0,0,0,.25)">✓</div>
</div>

<!-- 4 : carte -->
<div class="scene" id="s4" style="background:#F3F5F9">
  {words('s4w', ['حرفيين قراب', 'منك فطنجة'], f'top:110px;font-size:118px;color:{NAVY}')}
  <div class="disc" id="s4d" style="width:940px;height:940px;left:70px;top:740px;background:{NAVY}"></div>
  {phone('s4p','c_map.png',
    '<div style="left:0;top:140px;width:1030px;height:800px;background:#E5E8EF"></div>'
    '<div id="s4pulse" style="border-radius:50%;background:rgba(37,99,235,.25)"></div>'
    '<div style="left:499px;top:524px;width:32px;height:32px;border-radius:50%;background:#2563EB;border:7px solid #fff"></div>'
    'PINS'
    '<div style="left:0;top:1160px;width:1030px;height:670px;background:#F6F4EF"></div>'
    + crop('s4l1','c_map.png',40,1170,950,216) + crop('s4l2','c_map.png',40,1415,950,216)
    + crop('s4l3','c_map.png',40,1660,950,170,'border-radius:44px 44px 0 0') + '<div class="ripple" id="s4r"></div>')}
  {icon('s4i1','pin','gold',190,40,1350,-10)}{icon('s4i2','pin','gold',150,880,700,12)}
</div>

<!-- 5 : fin -->
<div class="scene" id="s5" style="background:{NAVY}">
  <div id="s5card" class="abs" style="left:90px;top:300px;width:900px;height:760px;border-radius:60px;background:#17325A"></div>
  <img id="s5logo" class="abs" src="{LOGO}" style="width:190px;left:445px;top:350px;border-radius:46px">
  <div id="s5h" class="abs" style="top:520px;left:0;right:0;display:flex;justify-content:center;direction:ltr;font-size:220px;font-weight:800;color:#fff;line-height:1.1">
    <span style="display:inline-block">H</span><span style="display:inline-block">a</span><span style="display:inline-block">n</span><span style="display:inline-block">d</span></div>
  <div id="s5t" class="abs" style="top:790px;left:0;right:0;text-align:center;font-size:92px;font-weight:800;color:#fff">حرفي قريب منك</div>
  <div id="s5u" class="abs" style="top:925px;left:290px;width:500px;height:12px;border-radius:6px;background:{GOLD};transform-origin:right"></div>
  <div id="s5p" style="position:absolute;left:0;top:0">{phone('s5ph','c_offers.png')}</div>
  <div id="s5c" class="abs" style="top:1700px;left:310px;width:460px;height:130px;border-radius:65px;background:{GOLD};color:{NAVY};font-size:56px;font-weight:800;display:flex;align-items:center;justify-content:center">حمّل التطبيق</div>
  {icon('s5i1','wrench','gold',200,40,120,-30)}{icon('s5i2','bulb','gold',190,860,110,15)}
  {icon('s5i3','wrench','gold',200,30,1420,20)}{icon('s5i4','pin','gold',200,850,1400,-8)}
</div>

<script>
const C=x=>Math.max(0,Math.min(1,x)), P=(t,a,b)=>C((t-a)/(b-a));
const out3=x=>1-Math.pow(1-x,3), inout=x=>x<.5?4*x*x*x:1-Math.pow(-2*x+2,3)/2;
const back=x=>{{const c1=1.9,c3=c1+1;return x<=0?0:1+c3*Math.pow(x-1,3)+c1*Math.pow(x-1,2)}};
const $=id=>document.getElementById(id);
let T=0;
function wordsIn(id,t0,step,dy=120){{let i=0;for(const s of $(id).querySelectorAll('span')){{const p=P(T,t0+i*step,t0+i*step+.42);
  s.style.opacity=C(p*3);s.style.transform=`translateY(${{(1-back(p))*dy}}px) scale(${{.5+.5*back(p)}})`;i++}}}}
function iconIn(id,t0,from='down'){{const el=$(id),p=P(T,t0,t0+.55),r=+el.dataset.rot||0;
  const bob=Math.sin((T-t0)*2.4+r)*10*C((T-t0-.5)*2);const d=from==='down'?300:-300;
  el.style.opacity=C(p*3);el.style.transform=`translateY(${{(1-back(p))*d+bob}}px) rotate(${{r+(1-out3(p))*40}}deg) scale(${{.4+.6*back(p)}})`}}
function phoneAt(id,x,y,s,t0,dur=.7){{const p=out3(P(T,t0,t0+dur));$(id).style.left=x+'px';$(id).style.top=y+'px';
  $(id).style.transform=`translateY(${{(1-p)*900}}px) scale(${{s*(0.9+0.1*p)}}) rotate(${{(1-p)*-6}}deg)`;$(id).style.transformOrigin='50% 0'}}
function discIn(id,t0){{const p=P(T,t0,t0+.6);$(id).style.transform=`scale(${{back(p)}})`}}
function ripple(id,cx,cy,t0){{const el=$(id),p=P(T,t0,t0+.55),r=30+130*out3(p);el.style.display=(p>0&&p<1)?'block':'none';
  el.style.left=(cx-r)+'px';el.style.top=(cy-r)+'px';el.style.width=el.style.height=2*r+'px';el.style.opacity=1-p}}
function rise(el,p,dy=80){{const e=out3(p);el.style.opacity=e;el.style.transform=`translateY(${{(1-e)*dy}}px)`}}
// transitions : la scène suivante s'ouvre en cercle depuis un point
const TR=[[2.5,'s1','s2',90,960],[6,'s2','s3',540,1300],[9.5,'s3','s4',540,1300],[13,'s4','s5',540,960]];
const SC={{s1:[0,2.5],s2:[2.5,6],s3:[6,9.5],s4:[9.5,13],s5:[13,99]}};
function render(t){{T=t;
 for(const k in SC){{const [a,b]=SC[k];const el=$(k);el.style.display=(t>=a-.35&&t<b)?'block':'none';el.style.clipPath='none';el.style.zIndex=1}}
 for(const [b,from,to,cx,cy] of TR){{if(t>=b-.35&&t<b+.15){{const p=inout(P(t,b-.35,b+.15));$(to).style.zIndex=5;
   $(to).style.clipPath=`circle(${{p*2300}}px at ${{cx}}px ${{cy}}px)`;$(from).style.display='block'}}else if(t>=b-.35&&t>=b+.15){{}}}}
 // 1
 wordsIn('s1w',.15,.22,160);
 {{const p=P(t,.8,1.25);const q=document.querySelector('#s1w .q');q.style.opacity=C(p*3);
   q.style.transform=`translateY(${{(1-back(p))*-200}}px) rotate(${{Math.sin(t*5)*10*C((t-1.2)*2)}}deg)`}}
 iconIn('s1i1',.5,'up');iconIn('s1i2',.7,'up');iconIn('s1i3',.9);
 // 2
 wordsIn('s2w',2.4,.12);discIn('s2d',2.55);phoneAt('s2p',220,620,.98,2.7);
 iconIn('s2i1',3.1);iconIn('s2i2',3.25);iconIn('s2i3',3.4);
 {{const p=P(t,3.8,5.0);$('s2cover').style.width=(740*(1-p))+'px';const c=$('s2caret');c.style.left=(200+740*(1-p)-8)+'px';c.style.opacity=(t>3.6&&t<5.4&&(Math.floor(t*4)%2===0||p<1))?1:0}}
 ripple('s2r1',861,340,3.45);ripple('s2r2',758,1635,5.2);
 // 3
 wordsIn('s3w',5.9,.12);discIn('s3d',6.05);phoneAt('s3p',220,620,.98,6.15);
 {{const p=P(t,6.3,6.9);$('s3spd').style.opacity=p<1&&p>0?1-p:0;$('s3spd').style.transform=`scale(${{.9+.3*p}})`}}
 rise($('s3h'),P(t,6.7,7.1),30);
 [['s3c1',6.9],['s3c2',7.3],['s3c3',7.65]].forEach(([id,a])=>{{const p=P(t,a,a+.55),el=$(id);el.style.opacity=C(p*2.5);el.style.transform=`translateX(${{(1-back(p))*-420}}px)`}});
 ripple('s3r',290,1020,8.2);$('s3ring').style.opacity=P(t,8.35,8.7);
 {{const p=P(t,8.5,9.0);$('s3ok').style.opacity=C(p*3);$('s3ok').style.transform=`scale(${{.2+.8*back(p)}}) rotate(${{(1-out3(p))*-90}}deg)`}}
 // 4
 wordsIn('s4w',9.4,.12);discIn('s4d',9.55);phoneAt('s4p',220,620,.98,9.65);iconIn('s4i1',10.3);iconIn('s4i2',10.45,'up');
 {{const q=((t-9.9)%1.2+1.2)%1.2/1.2,r=40+160*q,el=$('s4pulse');el.style.left=(515-r)+'px';el.style.top=(540-r)+'px';el.style.width=el.style.height=2*r+'px';el.style.opacity=t>9.9?1-q:0}}
 ['pin1','pin2','pin3','pin4','pin5'].forEach((id,i)=>{{const p=P(t,10.2+i*.18,10.65+i*.18),el=$(id);el.style.opacity=C(p*3);el.style.transform=`translateY(${{(1-back(p))*-260}}px)`}});
 [['s4l1',10.6],['s4l2',10.8],['s4l3',11.0]].forEach(([id,a])=>rise($(id),P(t,a,a+.5),220));
 ripple('s4r',176,1277,11.9);
 // 5
 {{const p=P(t,12.95,13.5);$('s5card').style.transform=`scale(${{.6+.4*back(p)}})`;$('s5card').style.opacity=C(p*3)}}
 {{const p=P(t,13.15,13.6);$('s5logo').style.opacity=C(p*3);$('s5logo').style.transform=`scale(${{.2+.8*back(p)}})`}}
 [...$('s5h').children].forEach((s,i)=>{{const p=P(t,13.35+i*.08,13.75+i*.08);s.style.opacity=C(p*2.5);s.style.transform=`translateY(${{(1-back(p))*140}}px)`}});
 rise($('s5t'),P(t,13.8,14.2));$('s5u').style.transform=`scaleX(${{out3(P(t,14.1,14.5))}})`;
 {{const p=out3(P(t,13.4,14.1));$('s5p').style.transform=`translate(${{0}}px,${{(1-p)*700}}px)`;}}
 $('s5ph').style.left='380px';$('s5ph').style.top='1100px';$('s5ph').style.transformOrigin='0 0';$('s5ph').style.transform='scale(.5)';
 {{const p=P(t,14.4,14.85),pulse=t>15?1+.05*Math.sin((t-15)*7):1;$('s5c').style.opacity=C(p*2);$('s5c').style.transform=`scale(${{(.5+.5*back(p))*pulse}})`}}
 iconIn('s5i1',13.6,'up');iconIn('s5i2',13.75,'up');iconIn('s5i3',13.9);iconIn('s5i4',14.05);
}}
render(0);
</script></body></html>"""
pin = '<svg id="{id}" style="position:absolute;left:{x}px;top:{y}px" width="70" height="92" viewBox="0 0 24 32"><path d="M12 0C5.4 0 0 5.4 0 12c0 9 12 20 12 20s12-11 12-20C24 5.4 18.6 0 12 0z" fill="#E9B44C"/><circle cx="12" cy="12" r="4.5" fill="#0F1B2D"/></svg>'
pins = [(484, 470), (381, 568), (638, 608), (300, 330), (760, 380)]
html = html.replace('PINS', ''.join(pin.format(id=f'pin{i+1}', x=x - 35, y=y - 50) for i, (x, y) in enumerate(pins)))
(pathlib.Path(__file__).parent / 'anim.html').write_text(html, encoding='utf-8')
print('ok')
