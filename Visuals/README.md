# Visuals — الصور والمرئيات

المجلد ده لتوليد الصور بالذكاء الاصطناعي، ومعالجة الصور، وإزالة الخلفيات.

## الأدوات

### ComfyUI — توليد صور بسلسلة خطوات
واجهة بتخليك تربط خطوات التوليد ببعضها وتعيد استخدام نفس السلسلة كل مرة.
- الرابط: https://github.com/comfyanonymous/ComfyUI
- الترخيص: GPL-3.0

```bash
git clone https://github.com/comfyanonymous/ComfyUI
cd ComfyUI
pip install -r requirements.txt
python main.py
# افتح http://127.0.0.1:8188
```

### stable-diffusion.cpp — توليد صور بدون بايثون
- الرابط: https://github.com/leejet/stable-diffusion.cpp
- الترخيص: MIT

```bash
git clone https://github.com/leejet/stable-diffusion.cpp
cd stable-diffusion.cpp
cmake -B build && cmake --build build -j
./build/bin/sd -m models/model.safetensors -p "a quiet street at sunrise"
```

### rembg — إزالة الخلفية
- الرابط: https://github.com/danielgatis/rembg
- الترخيص: MIT

```bash
pip install rembg
rembg i input.png output.png
```

### Pillow — تعديل الصور بكود
- الرابط: https://github.com/python-pillow/Pillow
- الترخيص: MIT (MIT-CMU)

```python
from PIL import Image
img = Image.open("input.jpg").resize((1080, 1080))
img.save("output.jpg", quality=90)
```

### ImageMagick — تعديل بالجملة من الترمنال
- الرابط: https://github.com/ImageMagick/ImageMagick
- الترخيص: ImageMagick License (مبني على Apache-2.0)

```bash
magick input.jpg -resize 1080x1080^ -gravity center -extent 1080x1080 output.jpg
```

### GIMP — تعديل بالواجهة
- الرابط: https://github.com/GNOME/gimp
- الترخيص: GPL-3.0+

```bash
sudo apt install gimp
```

## القالب المرتبط
`workflows/04_images.md`
