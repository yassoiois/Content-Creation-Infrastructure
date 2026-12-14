# بنية صناعة المحتوى

المستودع ده فيه الأدوات المجانية مفتوحة المصدر اللي محتاجها عشان تعمل محتوى من أول الفكرة لحد الفيديو الجاهز، مقسّمة على 4 مجلدات، ومعاها **قوالب تشغيل جاهزة** تمشي عليها من غير ما تبدأ من الصفر كل مرة.

مكتوب لمبتدئ تمامًا: مفيش افتراض إنك عارف أي أداة قبل كده.

---

## القواعد اللي المستودع مبني عليها

1. **مجاني بس.** كل أداة هنا مفتوحة المصدر (MIT / Apache-2.0 / GPL). مفيش أي أداة مدفوعة ولا اشتراك ولا خدمة بتطلب كارت.
2. **مفيش أسرار.** ممنوع تحط أي مفتاح API أو توكن أو باسورد أو بيانات شخصية في أي ملف جوه المستودع. المستودع خاص، وبرضه بيفضل من غير أسرار.
3. **كل رابط متحقَّق منه.** الأدوات اللي تحت اتفتحت روابطها واتأكدنا إنها موجودة وشغالة ومحدَّثة (تاريخ التحقق: 14 ديسمبر 2026). لو أمر التثبيت اختلف معاك، راجع صفحة الأداة نفسها.

---

## خريطة المجلدات

| المجلد | بيعمل إيه |
|---|---|
| `Scripts/` | توليد الأفكار وكتابة السكريبت |
| `Audio/` | تحويل النص لصوت (TTS) + تفريغ الصوت لنص + تنقية الصوت |
| `Visuals/` | توليد الصور ومعالجتها وإزالة الخلفيات |
| `Video_Automation/` | المونتاج البرمجي والترجمة وإنتاج الفيديو |
| `workflows/` | قوالب تشغيل جاهزة تربط الأدوات ببعضها |

---

## خط الإنتاج: من فكرة لحد فيديو

| # | الخطوة | الملف اللي تمشي عليه |
|---|---|---|
| 1 | فكرة + سكريبت | `workflows/01_idea_to_script.md` |
| 2 | النص يتحول لصوت | `workflows/02_script_to_voice.sh` |
| 3 | صور / مشاهد | `workflows/04_images.md` |
| 4 | تجميع الفيديو | `workflows/05_assemble_video.sh` |
| 5 | تفريغ وكابشن | `workflows/03_transcribe_and_subtitles.sh` |
| 6 | ترجمة / دبلجة | `workflows/06_translate_voiceover.md` |

الترتيب مش إجباري. تقدر تدخل من أي خطوة، وتقدر تعيد خطوة لوحدها من غير ما تعيد اللي قبلها.

---

## الأدوات

### Scripts — أفكار وكتابة

| الأداة | بتعمل إيه | الترخيص | الرابط |
|---|---|---|---|
| Ollama | تشغّل موديل لغوي كبير على جهازك، وتكلمه بأمر واحد. ده اللي بيكتب الأفكار والسكريبت | MIT | https://github.com/ollama/ollama |
| llama.cpp | نفس الفكرة بس بشكل أخف وأسرع على الأجهزة الضعيفة | MIT | https://github.com/ggml-org/llama.cpp |

### Audio — صوت

| الأداة | بتعمل إيه | الترخيص | الرابط |
|---|---|---|---|
| Piper | يحوّل النص لصوت طبيعي وسريع، بيشتغل على جهازك بدون إنترنت | GPL-3.0 | https://github.com/OHF-Voice/piper1-gpl |
| F5-TTS | تحويل نص لصوت بجودة أعلى وتقليد نبرة صوت من مقطع قصير | MIT | https://github.com/SWivid/F5-TTS |
| Kokoro | موديل TTS خفيف وسريع، صوته حلو وواضح | Apache-2.0 | https://github.com/hexgrad/kokoro |
| Whisper | تفريغ الصوت لنص (Speech to Text) | MIT | https://github.com/openai/whisper |
| faster-whisper | نفس Whisper بس أسرع وأخف في التشغيل | MIT | https://github.com/SYSTRAN/faster-whisper |
| whisper.cpp | نسخة Whisper اللي بتشتغل بدون Python، على المعالج | MIT | https://github.com/ggml-org/whisper.cpp |
| Audacity | تنقية الصوت وتقطيعه وتظبيط مستواه | GPL-3.0 | https://github.com/audacity/audacity |

### Visuals — صور ومرئيات

| الأداة | بتعمل إيه | الترخيص | الرابط |
|---|---|---|---|
| ComfyUI | توليد صور بالذكاء الاصطناعي على جهازك، بسلسلة خطوات جاهزة | GPL-3.0 | https://github.com/comfyanonymous/ComfyUI |
| stable-diffusion.cpp | توليد صور بدون Python وبموارد أقل | MIT | https://github.com/leejet/stable-diffusion.cpp |
| rembg | إزالة خلفية الصورة بأمر واحد | MIT | https://github.com/danielgatis/rembg |
| Pillow | تعديل الصور برمجيًا (قص، حجم، كتابة نص) | MIT (MIT-CMU) | https://github.com/python-pillow/Pillow |
| ImageMagick | تحويل وضغط وتعديل الصور بالجملة | ImageMagick License (مبني على Apache-2.0) | https://github.com/ImageMagick/ImageMagick |
| GIMP | تعديل صور كامل بالواجهة، بديل فوتوشوب | GPL-3.0+ | https://github.com/GNOME/gimp |

### Video_Automation — مونتاج وترجمة وإنتاج

| الأداة | بتعمل إيه | الترخيص | الرابط |
|---|---|---|---|
| FFmpeg | العمود الفقري: يقص، يدمج، يحرق الكابشن، يغيّر الصيغة | LGPL-2.1+ | https://github.com/FFmpeg/FFmpeg |
| MoviePy | مونتاج برمجي ببايثون (لصق مشاهد، صوت، نص) | MIT | https://github.com/Zulko/moviepy |
| MoneyPrinterTurbo | خط إنتاج كامل: فكرة → سكريبت → صوت → فيديو | MIT | https://github.com/harry0703/MoneyPrinterTurbo |
| Subtitle Edit | تعديل وترجمة ملفات الترجمة بدقة | MIT | https://github.com/SubtitleEdit/subtitleedit |
| pyVideoTrans | ترجمة ودبلجة الفيديو لصوت ولغة تانية | GPL-3.0 | https://github.com/jianchang512/pyvideotrans |
| Argos Translate | ترجمة نصوص محليًا بدون إنترنت | MIT | https://github.com/argosopentech/argos-translate |

---

## التجهيز الأولي (مرة واحدة)

محتاج 3 حاجات بس:

```bash
# 1) Python 3.10 أو أحدث
python3 --version

# 2) FFmpeg
# على لينكس:
sudo apt install ffmpeg
# على ماك:
brew install ffmpeg

# 3) Git
git --version
```

وبعدها مكتبات بايثون اللي القوالب بتستخدمها:

```bash
pip install -r workflows/requirements.txt
```

---

## إزاي تبدأ في 5 دقايق

```bash
# 1) نزّل المستودع
git clone https://github.com/<اسم-حسابك>/Content-Creation-Infrastructure.git
cd Content-Creation-Infrastructure

# 2) جهّز مكتبات بايثون
pip install -r workflows/requirements.txt

# 3) ابدأ من الفكرة
# افتح workflows/01_idea_to_script.md وامشي على الخطوات
```

---

## ملاحظات مهمة

- **الأدوات بتتحدث باستمرار.** لو أمر ما اشتغلش، افتح رابط الأداة واقرا آخر تعليمات تثبيت عندهم.
- **احترم تراخيص الأدوات.** كل ترخيص مكتوب في الجدول. GPL معناها لو عدّلت في كود الأداة نفسها ووزّعتها، لازم تشارك التعديل.
- **الجودة بتيجي من التكرار.** أول فيديو مش هيبقى أحسن حاجة، عادي. القوالب موجودة عشان التعديل يبقى سهل، مش عشان أول محاولة تطلع كاملة.
