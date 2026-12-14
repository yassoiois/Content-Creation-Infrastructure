# 01 — من فكرة لسكريبت

بيستخدم Ollama (موديل لغوي على جهازك). النتيجة: ملف `output/script.txt` جاهز لخطوة الصوت.

## تجهيز

```bash
mkdir -p output
ollama run llama3.1        # أول مرة بتنزّل الموديل، بعدها بيفتح على طول
```

## الخطوة 1: أفكار

حط الـprompt في ملف وشغّله:

```bash
cat > output/prompt_ideas.txt <<'PROMPT'
انت كاتب محتوى قصير. اقترح 10 أفكار فيديو قصيرة (أقل من 60 ثانية) عن [الموضوع].
لكل فكرة: عنوان جذاب، وأول جملة بتتقال في أول 3 ثواني، وسبب إن الفكرة هتوقف حد.
اكتب بالعربي البسيط. مفيش حشو.
PROMPT

ollama run llama3.1 < output/prompt_ideas.txt
```

اختار فكرة واحدة. الباقي سيبه.

## الخطوة 2: زاوية الفكرة

```bash
cat > output/prompt_angle.txt <<'PROMPT'
الفكرة: [الفكرة اللي اخترتها]
اكتبلي:
1. الجمهور المستهدف في سطر.
2. الوعد اللي الفيديو بيديه في سطر.
3. الزاوية اللي تخلي الفيديو مختلف عن أي فيديو تاني في نفس الموضوع.
PROMPT

ollama run llama3.1 < output/prompt_angle.txt
```

## الخطوة 3: السكريبت الكامل

```bash
cat > output/prompt_script.txt <<'PROMPT'
اكتب سكريبت فيديو قصير عن: [الفكرة]
القواعد:
- عربي بسيط جدًا، جمل قصيرة.
- أول 3 ثواني: خطاف قوي.
- بعد كده: 3 نقاط، كل نقطة في 2-3 جمل.
- آخر سطر: دعوة واضحة (متابعة / تعليق / مشاركة).
- الطول: 120 إلى 160 كلمة.
- بعد السكريبت: جدول فيه عمودين (رقم المشهد | وصف الصورة اللي تتحط).
PROMPT

ollama run llama3.1 < output/prompt_script.txt > output/script_draft.txt
```

## الخطوة 4: تنضيف السكريبت

```bash
cat > output/prompt_clean.txt <<'PROMPT'
ده سكريبت. شيل أي جملة زيادة أو تكرار، وخلي كل جملة سهلة تتقال بالصوت.
رجع السكريبت النهائي بس، بدون شرح ولا مقدمات.

السكريبت:
[الصق السكريبت هنا]
PROMPT

ollama run llama3.1 < output/prompt_clean.txt > output/script.txt
```

## الخطوة 5 (اختياري): العنوان والوصف

```bash
cat > output/prompt_meta.txt <<'PROMPT'
من السكريبت ده، اكتب:
- 5 عناوين قصيرة (أقل من 60 حرف).
- وصف في 3 سطور.
- 8 هاشتاجات مناسبة.
PROMPT

ollama run llama3.1 < output/prompt_meta.txt > output/metadata.txt
```

## بعد كده

`./workflows/02_script_to_voice.sh output/script.txt output/voice.wav`
