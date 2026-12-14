# Video_Automation — المونتاج والترجمة وإنتاج الفيديو

المجلد ده اللي بيحوّل الصور والصوت والسكريبت لفيديو جاهز.

## الأدوات

### FFmpeg — الأساس
بيقصر، يدمج، يحرق الكابشن، يغيّر الصيغة، يظبط الصوت.
- الرابط: https://github.com/FFmpeg/FFmpeg
- الترخيص: LGPL-2.1+ (بعض الأجزاء GPL)

```bash
sudo apt install ffmpeg      # لينكس
brew install ffmpeg          # ماك

# صور + صوت = فيديو
ffmpeg -framerate 1 -i scene_%03d.png -i voice.wav -c:v libx264 -pix_fmt yuv420p -shortest out.mp4
```

### MoviePy — مونتاج بكود بايثون
- الرابط: https://github.com/Zulko/moviepy
- الترخيص: MIT

```python
from moviepy import ImageClip, AudioFileClip

audio = AudioFileClip("voice.wav")
clip = ImageClip("scene_001.png").with_duration(audio.duration).with_audio(audio)
clip.write_videofile("out.mp4", fps=30)
```

### MoneyPrinterTurbo — خط إنتاج كامل
فكرة → سكريبت → صوت → فيديو بواجهة ويب.
- الرابط: https://github.com/harry0703/MoneyPrinterTurbo
- الترخيص: MIT
- تنبيه: لو استخدمت خيارات بتطلب مفتاح خدمة خارجية، حط المفتاح في ملف `.env` محلي (موجود في `.gitignore`) ومتحطهوش في المستودع.

### Subtitle Edit — تعديل الترجمة
- الرابط: https://github.com/SubtitleEdit/subtitleedit
- الترخيص: MIT
- نزّل النسخة من صفحة Releases حسب نظامك.

### pyVideoTrans — ترجمة ودبلجة الفيديو
- الرابط: https://github.com/jianchang512/pyvideotrans
- الترخيص: GPL-3.0

```bash
git clone https://github.com/jianchang512/pyvideotrans
cd pyvideotrans
pip install -r requirements.txt
python sp.py
```

### Argos Translate — ترجمة نصوص بدون إنترنت
- الرابط: https://github.com/argosopentech/argos-translate
- الترخيص: MIT

```bash
pip install argostranslate
argos-translate --from-lang en --to-lang ar "hello world"
```

## القوالب المرتبطة
- `workflows/05_assemble_video.sh`
- `workflows/06_translate_voiceover.md`
