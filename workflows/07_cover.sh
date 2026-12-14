#!/usr/bin/env bash
# 07 — غلاف / ثمبنيل 1080×1920 من أقوى مشهد
#
# الاستخدام:
#   bash workflows/07_cover.sh output/scenes/scene_003.png output/cover.png "الشمس|اختفت|فجأة؟" ["٨ دقايق و٢٠ ثانية"]
#
#   الوسيط التالت: العنوان. اقسمه بـ| لسطور. آخر سطر بيتكتب باللون الأزرق تلقائيًا.
#   الوسيط الرابع (اختياري): شريط صغير تحت بمعلومة أو رقم.
#
# متغيرات اختيارية:
#   KICKER="ماذا لو"    الكلمة الصغيرة فوق (سيبه فاضي "" لو مش عايزها)
#   FONT_PATH=...       مسار خط عربي (افتراضي: أول خط Noto Sans Arabic يلاقيه)
#
# ملاحظات:
#   - محتاج Pillow مبني بـlibraqm عشان العربي يتشكّل صح:
#     python3 -c "from PIL import features; print(features.check('raqm'))"  → لازم True
#   - الغلاف بيعمل قص/زووم على الصورة نفسها، فاختار مشهد واضح ومفيهوش كلام.
set -euo pipefail

IMG="${1:-output/scenes/scene_001.png}"
OUT="${2:-output/cover.png}"
TITLE="${3:-العنوان|هنا}"
BAND="${4:-}"
KICKER="${KICKER:-ماذا لو}"
WIDTH="${WIDTH:-1080}"; HEIGHT="${HEIGHT:-1920}"

[ -f "$IMG" ] || { echo "مش لاقي الصورة: $IMG" >&2; exit 1; }
mkdir -p "$(dirname "$OUT")"

python3 - "$IMG" "$OUT" "$TITLE" "$BAND" "$KICKER" "$WIDTH" "$HEIGHT" "${FONT_PATH:-}" <<'PY'
import os, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont, features

img, out, title, band, kicker, W, H, font_path = sys.argv[1:9]
W, H = int(W), int(H)

if not features.check("raqm"):
    print("تنبيه: Pillow من غير libraqm — العربي ممكن يطلع مقلوب أو غير متصل. "
          "ثبّت libraqm أو استخدم ffmpeg drawtext بدلًا منه.", file=sys.stderr)

cands = [font_path] if font_path else []
cands += [
    "/usr/share/fonts/truetype/noto/NotoSansArabic-Black.ttf",
    "/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf",
    "/usr/share/fonts/opentype/noto/NotoNaskhArabic-Bold.ttf",
    "/Library/Fonts/NotoSansArabic-Bold.ttf",
    "/System/Library/Fonts/Supplemental/GeezaPro.ttc",
]
font_file = next((c for c in cands if c and os.path.exists(c)), None)
if not font_file:
    sys.exit("مش لاقي خط عربي. نزّل Noto Sans Arabic (sudo apt install fonts-noto-core) أو مرّر FONT_PATH=...")

def f(size): return ImageFont.truetype(font_file, size)

# خلفية: قص يغطي الإطار بالكامل + تعتيم متدرج
src = Image.open(img).convert("RGB")
s = max(W / src.width, H / src.height) * 1.06
src = src.resize((int(src.width * s), int(src.height * s)), Image.LANCZOS)
x, y = (src.width - W) // 2, int((src.height - H) * 0.42)
bg = src.crop((x, y, x + W, y + H)).filter(ImageFilter.GaussianBlur(0.4))

grad = Image.new("L", (1, H))
for yy in range(H):
    t = yy / H
    v = int(200 * max(0, 1 - abs(t - 0.5) * 1.4))
    v += int(150 * max(0, (t - 0.62) / 0.38) ** 1.4)
    grad.putpixel((0, yy), min(255, 90 + v))
bg = Image.composite(bg, Image.new("RGB", (W, H), (0, 0, 0)),
                     grad.resize((W, H)).point(lambda v: 255 - int(v * 0.45)))

d = ImageDraw.Draw(bg, "RGBA")
BLUE = (61, 163, 232, 255)

def centered(y, text, font, fill, stroke=9):
    bb = d.textbbox((0, 0), text, font=font, stroke_width=stroke)
    tw = bb[2] - bb[0]
    d.text(((W - tw) / 2 - bb[0], y - bb[1]), text, font=font, fill=fill,
           stroke_width=stroke, stroke_fill=(0, 0, 0, 230))
    return bb[3] - bb[1]

if kicker:
    kf = f(58)
    bb = d.textbbox((0, 0), kicker, font=kf)
    kw, kh = bb[2] - bb[0], bb[3] - bb[1]
    d.rounded_rectangle([(W - kw) / 2 - 30, 150, (W + kw) / 2 + 30, 150 + kh + 60],
                        radius=44, fill=(0, 0, 0, 150))
    d.text(((W - kw) / 2 - bb[0], 180 - bb[1]), kicker, font=kf, fill=BLUE)

lines = [t.strip() for t in title.split("|") if t.strip()]
if not lines: sys.exit("العنوان فاضي.")
big = f(150 if len(lines) > 2 else 168)
y = 330
for i, line in enumerate(lines):
    last = (i == len(lines) - 1)
    h = centered(y, line, big, BLUE if last else (255, 255, 255, 255))
    y += int(h * 1.18) + 60

if band:
    bf = f(74)
    bb = d.textbbox((0, 0), band, font=bf)
    tw, th = bb[2] - bb[0], bb[3] - bb[1]
    by = H - 400
    d.rounded_rectangle([(W - tw) / 2 - 55, by - 32, (W + tw) / 2 + 55, by + th + 32],
                        radius=28, fill=(0, 0, 0, 170))
    d.text(((W - tw) / 2 - bb[0], by - bb[1]), band, font=bf, fill=(255, 255, 255, 255))

bg.save(out)
print(f"تم الغلاف: {out}  ({W}x{H})")
PY
