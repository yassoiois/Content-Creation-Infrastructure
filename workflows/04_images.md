# 04 — صور المشاهد

الهدف: صور للمشاهد اللي في جدول السكريبت، بمقاس الفيديو النهائي.

## تجهيز

```bash
git clone https://github.com/comfyanonymous/ComfyUI
cd ComfyUI && pip install -r requirements.txt && python main.py
# افتح http://127.0.0.1:8188
```

## الخطوات

1. من جدول المشاهد في `output/script.txt`، خد وصف كل مشهد.
2. في ComfyUI اعمل prompt لكل مشهد، واضبط المقاس:
   - فيديو عمودي (ريلز/شورتس): `1080x1920`
   - فيديو أفقي (يوتيوب): `1920x1080`
3. احفظ الصور في `output/scenes/` بأسماء مرقّمة: `scene_001.png`, `scene_002.png`, ...
4. لو محتاج تشيل خلفية منتج أو شخص:

```bash
pip install rembg
rembg i output/scenes/scene_001.png output/scenes/scene_001_nobg.png
```

5. لو محتاج توحّد المقاس أو تقص:

```bash
# عمودي
magick output/scenes/scene_001.png -resize 1080x1920^ -gravity center -extent 1080x1920 output/scenes/scene_001.png
```

## بديل بدون كارت شاشة

```bash
git clone https://github.com/leejet/stable-diffusion.cpp
cd stable-diffusion.cpp && cmake -B build && cmake --build build -j
./build/bin/sd -m models/model.safetensors -p "وصف المشهد" -o output/scenes/scene_001.png
```

## بعد كده

`./workflows/05_assemble_video.sh output/scenes output/voice.wav output/video.mp4`
