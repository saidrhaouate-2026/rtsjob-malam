# Génère les pages HTML des publicités (1080 x 1920) à partir des vraies captures.
import sys, pathlib
ROOT = pathlib.Path(__file__).resolve().parents[3]
CAP = ROOT / 'tool/captures/out'
FONT = ROOT / 'assets/fonts/Cairo.ttf'
LOGO = ROOT / 'store/icone-play-512.png'
BLUE, ORANGE, DARK, CREAM = '#2563EB', '#F2A33A', '#121A18', '#F6F4EF'

CSS = f"""
@font-face {{ font-family: Cairo; src: url('file://{FONT}'); font-weight: 100 1000; }}
* {{ margin:0; padding:0; box-sizing:border-box; }}
body {{ width:1080px; height:1920px; overflow:hidden; font-family:Cairo; direction:rtl; }}
.page {{ width:1080px; height:1920px; position:relative; overflow:hidden; display:flex; flex-direction:column; align-items:center; }}
.brand {{ display:flex; align-items:center; gap:22px; margin-top:70px; direction:ltr; }}
.brand img {{ width:110px; height:110px; border-radius:28px; background:#fff; padding:8px; }}
.brand span {{ font-size:72px; font-weight:800; letter-spacing:1px; }}
h1 {{ font-size:84px; line-height:1.25; font-weight:800; text-align:center; margin:40px 70px 0; }}
.sub {{ font-size:44px; font-weight:500; text-align:center; margin:18px 80px 0; opacity:.9; }}
.phone {{ position:absolute; left:50%; transform:translateX(-50%); width:700px; height:1244px; border-radius:72px;
  background:#0B0F0E; padding:22px; box-shadow:0 40px 80px rgba(0,0,0,.35); }}
.phone img {{ width:100%; height:100%; object-fit:cover; object-position:top; border-radius:52px; display:block; }}
.cta {{ position:absolute; bottom:80px; left:50%; transform:translateX(-50%); white-space:nowrap;
  font-size:50px; font-weight:800; padding:26px 70px; border-radius:999px; }}
.steps {{ position:absolute; right:60px; display:flex; flex-direction:column; gap:22px; }}
.step {{ display:flex; align-items:center; gap:20px; font-size:40px; font-weight:700; }}
.step b {{ width:64px; height:64px; border-radius:50%; display:flex; align-items:center; justify-content:center; font-size:38px; flex:none; }}
"""

def brand(color):
    return f'<div class="brand"><img src="file://{LOGO}"><span style="color:{color}">Hand</span></div>'

def phone(cap, top, w=700):
    h = int(w * 1830 / 1030) + 44
    return f'<div class="phone" style="top:{top}px;width:{w}px;height:{h}px"><img src="file://{CAP / cap}"></div>'

def page(body, bg, color):
    return f'<!DOCTYPE html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><style>{CSS}</style></head><body><div class="page" style="background:{bg};color:{color}">{body}</div></body></html>'

pages = {}
# --- Story clients ---
pages['story-clients'] = page(
    brand('#fff') +
    '<h1 style="font-size:76px">حرفي قريب منك فطنجة<br>بالثمن الذي تختاره</h1>'
    '<div class="sub">انشر طلبك · توصّل بالعروض · اختار الأنسب</div>' +
    phone('c_offers.png', 600, 620) +
    f'<div class="cta" style="background:{ORANGE};color:{DARK}">حمّل تطبيق Hand</div>',
    BLUE, '#fff')
# --- Story artisans ---
pages['story-artisans'] = page(
    brand('#fff') +
    f'<h1 style="color:{ORANGE}">نتا حرفي فطنجة؟<br>خدم كثر مع Hand</h1>'
    '<div class="sub" style="color:#fff">طلبات قريبة منك · اقترح ثمنك ووقت الوصول</div>' +
    phone('a_requests.png', 560, 640) +
    f'<div class="cta" style="background:{ORANGE};color:{DARK}">سجّل كحرفي فـ Hand</div>',
    DARK, '#fff')

# --- Images de la vidéo (une par étape) ---
def vframe(title, sub, cap, bg, color, accent):
    return page(brand(color) + f'<h1 style="color:{accent}">{title}</h1><div class="sub">{sub}</div>' + phone(cap, 600, 640), bg, color)

pages['v1'] = page(
    f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:40px">'
    f'<img src="file://{LOGO}" style="width:300px;border-radius:70px">'
    '<h1 style="font-size:110px;margin:0">عندك عطب فالدار؟</h1>'
    '<div class="sub" style="font-size:52px">سباك، كهربائي، صباغ… فطنجة</div></div>', BLUE, '#fff')
pages['v2'] = vframe('١ · اختار الحرفة', 'وصف المشكل، زيد صورة ولا رسالة صوتية', 'c_new.png', CREAM, '#17211E', BLUE)
pages['v3'] = vframe('٢ · توصّل بالعروض', 'كل حرفي كيعطيك ثمنو ووقت الوصول', 'c_offers.png', CREAM, '#17211E', BLUE)
pages['v4'] = vframe('٣ · اختار الأنسب', 'شوف الحرفيين القريبين منك على الخريطة', 'c_map.png', CREAM, '#17211E', BLUE)
pages['v5'] = page(
    f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:36px">'
    f'<img src="file://{LOGO}" style="width:320px;border-radius:76px">'
    '<div style="font-size:150px;font-weight:800;direction:ltr">Hand</div>'
    '<h1 style="margin:0;font-size:78px">حرفي قريب منك</h1>'
    f'<div class="cta" style="position:static;transform:none;background:{ORANGE};color:{DARK};margin-top:30px">حمّل التطبيق</div></div>',
    BLUE, '#fff')

out = pathlib.Path(__file__).parent / 'html'
out.mkdir(exist_ok=True)
for k, v in pages.items():
    (out / f'{k}.html').write_text(v, encoding='utf-8')
print(' '.join(pages))
