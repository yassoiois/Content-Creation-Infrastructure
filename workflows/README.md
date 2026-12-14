# workflows — قوالب تشغيل جاهزة

كل ملف هنا خطوة جاهزة تشتغل لوحدها. الترتيب اللي تحت هو الترتيب الطبيعي، بس تقدر تدخل من أي خطوة.

| الملف | الخطوة | بيحتاج إيه | بيطلع إيه |
|---|---|---|---|
| `01_idea_to_script.md` | فكرة وسكريبت | Ollama | ملف نص `output/script.txt` |
| `02_script_to_voice.sh` | نص → صوت | Piper | `output/voice.wav` |
| `03_transcribe_and_subtitles.sh` | صوت → كابشن | faster-whisper | `output/subtitles.srt` |
| `04_images.md` | صور المشاهد | ComfyUI / rembg | `output/scenes/*.png` |
| `05_assemble_video.sh` | تجميع الفيديو | FFmpeg | `output/video.mp4` |
| `06_translate_voiceover.md` | ترجمة / دبلجة | Argos Translate / pyVideoTrans | نسخة بلغة تانية |

## طريقة التشغيل

```bash
# مرة واحدة: خلي السكربتات قابلة للتشغيل
chmod +x workflows/*.sh

# وبعدها شغّل الخطوة اللي محتاجها
./workflows/02_script_to_voice.sh output/script.txt output/voice.wav
```

## التنظيم

- كل المخرجات بتتحط في مجلد `output/` وده مستثنى من الـgit، فمش هيتزحم على المستودع.
- الملفات الوسيطة (سكريبت، صوت، كابشن، صور) بنفس الاسم في كل خطوة، عشان كل سكربت يلاقي اللي قبله.
- **ممنوع تحط أي مفتاح أو توكن جوه أي قالب.** لو أداة طلبت مفتاح، حطه في `.env` محلي.
