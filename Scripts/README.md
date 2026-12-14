# Scripts — الأفكار وكتابة السكريبت

المجلد ده للجزء اللي قبل أي تصوير أو صوت: الفكرة، الزاوية، السكريبت، والعنوان.

## الأدوات

### 1) Ollama — موديل لغوي على جهازك
بتنزّل موديل وتكلمه من الترمنال. ده اللي بيكتب الأفكار والسكريبت.
- الرابط: https://github.com/ollama/ollama
- الترخيص: MIT

```bash
# تثبيت (لينكس / ماك)
curl -fsSL https://ollama.com/install.sh | sh

# تنزيل موديل وتشغيله
ollama run llama3.1
```

أمثلة موديلات مجانية: `llama3.1`، `qwen2.5`، `mistral`. جرّب اللي جهازك يشيله.

### 2) llama.cpp — نفس الفكرة بشكل أخف
مفيد لو الجهاز ضعيف أو معندكش كارت شاشة قوي. بيشغّل ملفات `.gguf`.
- الرابط: https://github.com/ggml-org/llama.cpp
- الترخيص: MIT

```bash
git clone https://github.com/ggml-org/llama.cpp
cd llama.cpp
cmake -B build
cmake --build build -j

# بعد ما تنزّل ملف موديل .gguf
./build/bin/llama-cli -m models/model.gguf -p "اكتبلي 5 أفكار فيديو قصيرة عن القهوة"
```

## إزاي تستخدمهم

القوالب الجاهزة في `workflows/01_idea_to_script.md`. المبدأ: prompt واحد واضح أحسن من عشر prompts غامضة.
