# 04 — مشاهد الفيديو

الهدف: صور للمشاهد بمقاس الفيديو النهائي (1080×1920 للشورتس/الريلز، 1920×1080 لليوتيوب الطويل).

في طريقتين، والترتيب مهم:

1. **مشاهد حقيقية من مصادر رسمية** (ناسا / ESA / USGS) — دي الافتراضي للفيديوهات العلمية والفضاء.
2. **توليد صور** (ComfyUI / stable-diffusion.cpp) — لما المشهد مش موجود في الواقع أصلًا.

---

## 1) مشاهد حقيقية من مصادر رسمية (الطريقة الأساسية)

### الحقوق قبل أي حاجة

- **ناسا**: أغلب الصور والفيديوهات ملك عام (Public Domain) — تنفع تجاريًا من غير إذن، ومش مطلوب كريدت رسمي، بس **بنكتب المصدر دايمًا** (اسم الصورة + ناسا) عشان الشفافية ومصداقية القناة.
- **ESA**: الترخيص بيختلف من صورة لصورة (كثير منها CC BY-SA 3.0 IGO) — **لازم تفتح صفحة الصورة وتقرا الترخيص**، ولو CC BY لازم كريدت في الوصف.
- **USGS / NOAA**: غالبًا Public Domain — نفس القاعدة: افتح الصفحة واتأكد.
- ممنوع صور من جوجل أو من فيديوهات تانية أو صور فيها لوجو جهة تانية.

### تنزيل مشاهد من NASA Images API

API مجاني ومش محتاج مفتاح. ده سكربت صغير بيدور على كلمة ويحمّل أكبر نسخة من كل نتيجة:

```bash
mkdir -p output/scenes
python3 - "sun solar flare" 6 <<'PY'
import json, sys, urllib.parse, urllib.request
query, n = sys.argv[1], int(sys.argv[2])
url = ("https://images-api.nasa.gov/search?media_type=image&page_size=%d&q=%s"
       % (n, urllib.parse.quote(query)))
items = json.load(urllib.request.urlopen(url, timeout=30))["collection"]["items"][:n]
for i, it in enumerate(items, 1):
    md = it["data"][0]
    assets = json.load(urllib.request.urlopen(
        "https://images-api.nasa.gov/asset/" + md["nasa_id"], timeout=30))["collection"]["items"]
    href = next((a["href"] for a in assets if a["href"].lower().endswith("~orig.jpg")),
                assets[0]["href"])
    out = f"output/scenes/scene_{i:03d}.jpg"
    urllib.request.urlretrieve(href, out)
    print(f"{out}  ←  {md['nasa_id']}  |  {md.get('title','')[:60]}")
PY
```

وبعدين سجّل المصدر في `output/credits.txt` (شوف `08_music.md` لقاعدة التسجيل):

```
الصورة: <nasa_id> — <العنوان>
المصدر: https://images.nasa.gov/details/<nasa_id>
الحقوق: NASA (Public Domain)
```

### اختيار المشهد

- افتح الصور واتفرج عليها قبل ما تستخدمها. اتأكد إن مفيهاش **كتابة أو ليبلز أو أرقام جوّاها** (صور ناسا العلمية كتير بيكون فيها طبعًا).
- لو فيه طابع وقت في الركن، اقصه: `magick in.jpg -gravity south -chop 0x40 out.jpg`.
- غيّر المشهد كل 5–8 ثواني، ومتكررش نفس الصورة مرتين ورا بعض.
- المقاس مش مهم هنا — `05_assemble_video.sh` بيقص ويكبّر لأي مقاس لوحده.

---

## 2) توليد صور (لما المشهد مش موجود في الواقع)

### ComfyUI

```bash
git clone https://github.com/comfyanonymous/ComfyUI
cd ComfyUI && pip install -r requirements.txt && python main.py
# افتح http://127.0.0.1:8188
```

1. من جدول المشاهد في السكربت، خد وصف كل مشهد.
2. اعمل prompt لكل مشهد واضبط المقاس: 1080×1920 للشورتس، 1920×1080 لليوتيوب.
3. احفظ الصور في `output/scenes/` بأسماء مرقّمة: `scene_001.png`, `scene_002.png`, …

### بديل من غير كارت شاشة قوي

```bash
git clone https://github.com/leejet/stable-diffusion.cpp
cd stable-diffusion.cpp && cmake -B build && cmake --build build -j
./build/bin/sd -m models/model.safetensors -p "وصف المشهد" -o ../output/scenes/scene_001.png
```

### إزالة خلفية

```bash
pip install rembg
rembg i output/scenes/scene_001.png output/scenes/scene_001_nobg.png
```

---

## 3) توقيت المشاهد (اختياري بس مفيد)

لو عايز كل مشهد يبدأ بالظبط مع الجملة اللي بيشرحها، حط ملف `output/scenes/timing.txt` فيه مدة كل مشهد بالثواني، سطر لكل مشهد:

```
5.5
8
6.5
7
```

عدد السطور لازم يساوي عدد الصور، والمجموع بيتظبط تلقائيًا على طول الصوت.

## بعد كده

```bash
bash workflows/05_assemble_video.sh output/scenes output/voice.wav output/video.mp4 output/subtitles.ass
bash workflows/07_cover.sh output/scenes/scene_001.jpg output/cover.png "العنوان|بيتقسّم|بـ|"
```
