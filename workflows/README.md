# workflows — قوالب تشغيل جاهزة

كل ملف هنا خطوة جاهزة تشتغل لوحدها. الترتيب اللي تحت هو الترتيب الطبيعي، بس تقدر تدخل من أي خطوة.

| الملف | الخطوة | بيحتاج إيه | بيطلع إيه |
|---|---|---|---|
| `01_idea_to_script.md` | فكرة وسكريبت | Ollama | ملف نص `output/script.txt` |
| `02_script_to_voice.sh` | نص → صوت | Piper | `output/voice.wav` |
| `03_transcribe_and_subtitles.sh` | صوت → كابشن | faster-whisper | `output/subtitles.srt` + `.ass` + `.words.json` |
| `04_images.md` | صور المشاهد | NASA Images API / ComfyUI / rembg | `output/scenes/*.jpg` |
| `05_assemble_video.sh` | تجميع الفيديو | FFmpeg + Pillow | `output/video.mp4` |
| `06_translate_voiceover.md` | ترجمة / دبلجة | Argos Translate / pyVideoTrans | نسخة بلغة تانية |
| `07_cover.sh` | غلاف / ثمبنيل 1080×1920 | Pillow (libraqm) | `output/cover.png` |
| `08_music.md` | موسيقى ومؤثرات + تسجيل الترخيص | FFmpeg + مصادر CC0 | `output/voice_music.m4a` + `output/credits.txt` |

## طريقة التشغيل

```bash
# مرة واحدة: خلي السكربتات قابلة للتشغيل
chmod +x workflows/*.sh

# وبعدها شغّل الخطوة اللي محتاجها
bash workflows/02_script_to_voice.sh output/script.txt output/voice.wav
bash workflows/03_transcribe_and_subtitles.sh output/voice.wav output/subtitles
bash workflows/05_assemble_video.sh output/scenes output/voice.wav output/video.mp4 output/subtitles.ass
bash workflows/07_cover.sh output/scenes/scene_001.jpg output/cover.png "العنوان|هنا"
```

المسار الكامل من الصفر (بأوامر جاهزة) في الـREADME الرئيسي، قسم «إزاي تطلع فيديو كامل من الأول».

## التنظيم

- كل المخرجات بتتحط في مجلد `output/` وده مستثنى من الـgit، فمش هيتزحم على المستودع.
- الملفات الوسيطة (سكريبت، صوت، كابشن، صور) بنفس الاسم في كل خطوة، عشان كل سكربت يلاقي اللي قبله.
- **ممنوع تحط أي مفتاح أو توكن جوه أي قالب.** لو أداة طلبت مفتاح، حطه في `.env` محلي.
