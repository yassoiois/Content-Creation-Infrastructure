# 06 — ترجمة ودبلجة

فيه طريقين: ترجمة النص بس (سريع ورخيص)، أو دبلجة كاملة (صوت بلغة تانية).

## الطريق الأول: ترجمة السكريبت + صوت جديد

```bash
pip install argostranslate piper-tts

# 1) ترجمة النص
argos-translate --from-lang ar --to-lang en < output/script.txt > output/script_en.txt

# 2) صوت بالإنجليزي
./workflows/02_script_to_voice.sh output/script_en.txt output/voice_en.wav en_US-lessac-medium
```

ملاحظة: لازم تكون حزمة اللغة نزّلتها الأول. لو الأمر قال مفيش حزمة، نزّلها من:

```python
import argostranslate.package as p
p.update_package_index()
avail = p.get_available_packages()
pkg = next(x for x in avail if x.from_code == "ar" and x.to_code == "en")
p.install_from_path(pkg.download())
```

## الطريق التاني: دبلجة الفيديو كامل (pyVideoTrans)

بياخد الفيديو، يفريغ الصوت، يترجم، يعمل صوت جديد، ويركّب الترجمة.

```bash
git clone https://github.com/jianchang512/pyvideotrans
cd pyvideotrans
pip install -r requirements.txt
python sp.py
```

اختار الفيديو، لغة المصدر، اللغة الهدف، واختار محرك TTS محلي (مجاني) مش خدمة مدفوعة.

## تعديل الترجمة يدويًا

افتح ملف `.srt` في Subtitle Edit (أو أي محرر نصوص)، عدّل، واحفظ. بعدها ادمجه مع الفيديو:

```bash
ffmpeg -y -i output/video.mp4 -vf "subtitles=output/subtitles.srt" -c:a copy output/video_final.mp4
```
