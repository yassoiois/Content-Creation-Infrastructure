# بنية صناعة المحتوى

المستودع ده فيه الأدوات المجانية مفتوحة المصدر اللي محتاجها عشان تعمل محتوى من أول الفكرة لحد الفيديو الجاهز، مقسّمة على 4 مجلدات، ومعاها **قوالب تشغيل جاهزة** تمشي عليها من غير ما تبدأ من الصفر كل مرة.

مكتوب لمبتدئ تمامًا: مفيش افتراض إنك عارف أي أداة قبل كده.

---

## القواعد اللي المستودع مبني عليها

1. **مجاني بس.** كل أداة هنا مفتوحة المصدر (MIT / Apache-2.0 / GPL). مفيش أي أداة مدفوعة ولا اشتراك ولا خدمة بتطلب كارت.
2. **مفيش أسرار.** ممنوع تحط أي مفتاح API أو توكن أو باسورد أو بيانات شخصية في أي ملف جوه المستودع. المستودع ده عام (Public) حاليًا، فأي حاجة فيه أي حد يقدر يشوفها — عشان كده الأسرار ممنوعة تمامًا.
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
| 3 | تفريغ وكابشن بكلمة ملوّنة | `workflows/03_transcribe_and_subtitles.sh` |
| 4 | صور / مشاهد (حقيقية أو مولّدة) | `workflows/04_images.md` |
| 5 | تجميع الفيديو + حركة كاميرا + حرق الترجمة | `workflows/05_assemble_video.sh` |
| 6 | غلاف 1080×1920 | `workflows/07_cover.sh` |
| 7 | موسيقى ومؤثرات (اختياري) | `workflows/08_music.md` |
| 8 | ترجمة / دبلجة | `workflows/06_translate_voiceover.md` |

الترتيب مش إجباري. تقدر تدخل من أي خطوة، وتقدر تعيد خطوة لوحدها من غير ما تعيد اللي قبلها.

**الخطوات 02 و03 و05 هي الخط الأساسي:** سكريبت → صوت → ترجمة → مشاهد → فيديو كامل بترجمة محروقة.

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

## إزاي تطلع فيديو كامل من الأول

ده المسار اللي بيطلع فيديو شغال، بالأوامر بالظبط:

```bash
# 1) نزّل المستودع وجهّز المكتبات
git clone https://github.com/yassoiois/Content-Creation-Infrastructure.git
cd Content-Creation-Infrastructure
pip install -r workflows/requirements.txt
# FFmpeg + خط عربي (مرة واحدة):
#   لينكس: sudo apt install ffmpeg fonts-noto-core
#   ماك:   brew install ffmpeg   (وفعّل خط عربي زي Noto Sans Arabic)

# 2) اكتب السكريبت
mkdir -p output/scenes
cat > output/script.txt <<'TXT'
تخيل إن الشمس اختفت. دلوقتي.
بعد تمن دقايق وعشرين ثانية، الأرض هتسيب مدارها وتطير في الفضاء.
TXT

# 3) السكريبت → صوت (بينزّل موديل الصوت لوحده أول مرة)
bash workflows/02_script_to_voice.sh output/script.txt output/voice.wav

# 4) الصوت → ترجمة بكلمة ملوّنة (srt + ass)
bash workflows/03_transcribe_and_subtitles.sh output/voice.wav output/subtitles

# 5) حط 3-6 صور في output/scenes
#    (شوف workflows/04_images.md — فيه سكربت بينزّل مشاهد حقيقية من ناسا)

# 6) الصور + الصوت + الترجمة → فيديو
bash workflows/05_assemble_video.sh output/scenes output/voice.wav output/video.mp4 output/subtitles.ass

# 7) الغلاف
bash workflows/07_cover.sh output/scenes/scene_001.jpg output/cover.png "الشمس|اختفت|فجأة؟"
```

**اتجربت فعليًا:** القوالب دي اشتغلت على فيديو 74 ثانية، 1080×1920، 30 فريم/ث، بترجمة عربية محروقة بكلمة ملوّنة (14 ديسمبر 2026).

حاجات لازم تعرفها:

- السكريبت العربي بيتحسب بالكلمات: 100-140 كلمة/دقيقة هو المدى المريح (قالب القناة ~124).
- الترجمة بتطلع من تفريغ Whisper على الصوت نفسه، فلو كلمة اتفرّغت غلط صحّحها في `.srt` — التوقيت مش هيتأثر.
- لو مفيش صور في `output/scenes`، الخطوة 05 هتعمل مشاهد بديلة بسيطة عشان متقفش، وهتقولك تنبيه.

---

## تحذير: العربي في الترجمة (bidi/RTL)

دي أكتر حاجة بتتلخبط في فيديوهات العربي. اتأكد من الأربع نقط دي بالترتيب:

0. **الكاراوكي (`\k`) في ASS بيعكس ترتيب الكلمات العربي.** لما السطر بيتقسّم لمقاطع عند كل `{\kNN}`، libass بيرتّب المقاطع من الشمال لليمين، فالكلمة الأولى بتطلع أقصى الشمال بدل أقصى اليمين — كل كلمة مشكّلة صح بس ترتيبها مقلوب. نفس السطر من غير `\k` بيطلع صح، وحرف RLE (`U+202B`) مش بيحل المشكلة. الحل: **متبنيش السطر بكلمة واحدة وكاراوكي**، بل حط كل كلمة كعنصر مستقل بموضع محسوب من اليمين للشمال (`\an3\pos(x,y)`) ولَوّنها لما تتقال — ده اللي `03_transcribe_and_subtitles.sh` بيعمله دلوقتي.

1. **متسبقش النص بترتيب يدوي.** libass بيطبّق خوارزمية bidi (عبر fribidi/harfbuzz) على السطر كله لوحده. لو استخدمت `fribidi` أو `arabic_reshaper` قبل ما تكتب الـ.ass، libass هيعكسها تاني والنتيجة تطلع مقلوبة. اكتب الكلمات بترتيبها المنطقي (أول كلمة أولًا) وسيب libass يرتّب.
2. **التراكب هو العدو الحقيقي.** لو سطرين ترجمة اتفعّلوا في نفس اللحظة، بيتطبعوا فوق بعض وبيتقروا كجملة ملهاش معنى (مثال: «حصلت» من سطر و«تاني» من سطر تاني تطلع «حاجة تاني. حصلت»). `03_transcribe_and_subtitles.sh` بيضمن صفر تراكب وبيطبع لك عدد التراكبات — لازم يبقى 0.
3. **اتأكد من الخط والمكتبات.** من غير `fonts-noto-core` العربي بيطلع مربعات، ومن غير FFmpeg مبني بـharfbuzz + fribidi الترتيب ممكن يبوظ. الفحص: `ffmpeg -filters | grep -w ass` و`fc-list | grep -i "noto sans arabic"`.

وقبل ما تبعت أي فيديو، **اقرا 4 كادرات على الأقل بنفسك**: خد صورة من الفيديو عند 4 لحظات مختلفة، اقرا السطر من اليمين لليسار، وقارنه بالسكريبت. لو أول كلمة في السكريبت مش على أقصى اليمين، فيه حاجة غلط.

---

## ملاحظات مهمة

- **الأدوات بتتحدث باستمرار.** لو أمر ما اشتغلش، افتح رابط الأداة واقرا آخر تعليمات تثبيت عندهم.
- **احترم تراخيص الأدوات.** كل ترخيص مكتوب في الجدول. GPL معناها لو عدّلت في كود الأداة نفسها ووزّعتها، لازم تشارك التعديل.
- **الجودة بتيجي من التكرار.** أول فيديو مش هيبقى أحسن حاجة، عادي. القوالب موجودة عشان التعديل يبقى سهل، مش عشان أول محاولة تطلع كاملة.

## فهرس وقوالب إضافية

- TOOLS.md + tools.json — فهرس الأدوات بتراخيصها، وعلامة ✅ للأدوات الجاهزة فعلًا على الجهاز.
- Scripts/script-template.md — قالب سكريبت شورت.
- Audio/tts-workflow.md — قالب التعليق الصوتي.
- Visuals/image-prompt-template.md — قالب برومبت الصور.
- Video_Automation/short-workflow-template.md — قالب إنتاج شورت بمواصفات الاستوديو.
