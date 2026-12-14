# 08 — موسيقى ومؤثرات (اختياري)

الصوت لوحده كفاية، بس موسيقى خفيفة تحت الكلام بترفع الإحساس بالفيديو. القاعدة الأساسية: **موسيقى مجانية الترخيص فقط، وكل مقطع متسجل مصدره وترخيصه.**

## من فين تجيب

كل المصادر دي فيها فلتر للترخيص — استخدمه، ومتاخدش ترخيص المقطع من غير ما تفتح صفحته وتتأكد:

| المصدر | الرابط | تدور على إيه |
|---|---|---|
| Free Music Archive | https://freemusicarchive.org | فلتر CC0 / Public Domain |
| Freesound (مؤثرات) | https://freesound.org | فلتر CC0 |
| Openverse | https://openverse.org | فلتر CC0 |
| Wikimedia Commons | https://commons.wikimedia.org | ملفات صوتية Public Domain / CC0 |

- **CC0** = مفيش شروط، مش محتاج كريدت (بس بنسجله برضه).
- **CC BY** = لازم تذكر صاحب العمل — لو مش هتعمل كريدت في الوصف، سيبك منه.
- يوتيوب فيه مكتبة صوت مجانية للاستخدام، بس شروطها مختلفة عن CC0 — اقرا شروط المقطع نفسه.
- ممنوع أي موسيقى من يوتيوب أو من فيديوهات تانية (حقوق مش ملكك).

## قاعدة تسجيل الترخيص

كل مقطع بتستخدمه يتسجل في `output/credits.txt` بالسطور دي بالظبط:

```
المقطع: <اسم المقطع>
المؤلف: <الاسم>
المصدر: <الرابط>
الترخيص: <CC0 / CC BY / Public Domain>
التاريخ: <تاريخ التنزيل>
استُخدم في: <اسم الفيديو>
```

وبعد كده الكريدت بيتحط في وصف الفيديو للمقاطع اللي ترخيصها CC BY. الصور من ناسا/USGS/ESA كمان تتسجل في نفس الملف.

## تركيب الموسيقى تحت الصوت

موسيقى بس بمستوى واطي (الطريقة البسيطة):

```bash
ffmpeg -y -i output/voice.wav -stream_loop -1 -i music.mp3 \
  -filter_complex "[1:a]volume=0.10,afade=t=in:d=2[m];[0:a][m]amix=inputs=2:duration=first:dropout_transition=0[a]" \
  -map "[a]" -c:a aac -b:a 192k output/voice_music.m4a
```

أو مع خفض تلقائي للموسيقى وقت الكلام (ducking):

```bash
ffmpeg -y -i output/voice.wav -stream_loop -1 -i music.mp3 \
  -filter_complex "[1:a]volume=0.35[m];[m][0:a]sidechaincompress=threshold=0.05:ratio=8:attack=5:release=300[duck];[0:a][duck]amix=inputs=2:duration=first[a]" \
  -map "[a]" -c:a aac -b:a 192k output/voice_music.m4a
```

بعد كده مرّر `output/voice_music.m4a` لمكان الصوت في `05_assemble_video.sh`.

نصايح من التجربة:

- خلي الموسيقى أهدى من الصوت بكتير — لو حسيت إنك بتبذل مجهود عشان تسمع الكلام، وطّيها.
- موسيقى فيها إيقاع حاد أو صوت بيب متكرر بتتعب المشاهد بسرعة، خصوصًا في الشورتس.
- اقطع الموسيقى بـfade في آخر ثانيتين قبل ما الفيديو يخلص.
- اتأكد بعد التركيب إن الصوت مش clipping: `ffmpeg -i output/voice_music.m4a -af ebur128 -f null -`
