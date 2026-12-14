# Audio — الصوت

المجلد ده فيه حاجتين مختلفتين:
- **TTS**: النص يتحول لصوت.
- **STT**: الصوت يتحول لنص (تفريغ / كابشن).

## TTS — تحويل النص لصوت

### Piper
سريع، بيشتغل بدون إنترنت، وفيه أصوات عربية.
- الرابط: https://github.com/OHF-Voice/piper1-gpl
- الترخيص: GPL-3.0
- ملاحظة: المستودع القديم `rhasspy/piper` بقى مؤرشف، والنسخة اللي بتتطور هي اللي فوق.

```bash
pip install piper-tts

# تنزيل صوت (مثال: صوت عربي أردني)
# ملفات الأصوات: https://huggingface.co/rhasspy/piper-voices
echo "أهلاً بيك، ده اختبار للصوت" | piper --model ar_JO-kareem-medium --output_file out.wav
```

### F5-TTS
جودة أعلى، ويقدر يقلد نبرة صوت من مقطع مرجعي قصير.
- الرابط: https://github.com/SWivid/F5-TTS
- الترخيص: MIT

```bash
pip install f5-tts
f5-tts_infer-cli --model F5TTS_v1_Base \
  --ref_audio ref.wav --ref_text "نص المقطع المرجعي" \
  --gen_text "النص اللي عايز تحوله لصوت"
```

### Kokoro
موديل خفيف وسريع، مناسب للمشاهد الكتير.
- الرابط: https://github.com/hexgrad/kokoro
- الترخيص: Apache-2.0

```bash
pip install kokoro soundfile
```

## STT — تفريغ الصوت لنص

### faster-whisper (الأسهل)
- الرابط: https://github.com/SYSTRAN/faster-whisper
- الترخيص: MIT

```bash
pip install faster-whisper
python -c "from faster_whisper import WhisperModel; m=WhisperModel('small'); print([s.text for s in m.transcribe('out.wav')[0]])"
```

### whisper.cpp (بدون بايثون)
- الرابط: https://github.com/ggml-org/whisper.cpp
- الترخيص: MIT

```bash
git clone https://github.com/ggml-org/whisper.cpp
cd whisper.cpp && cmake -B build && cmake --build build -j
# تنزيل موديل
./models/download-ggml-model.sh medium
./build/bin/whisper-cli -m models/ggml-medium.bin -f audio.wav -l ar -osrt
```

### Whisper (الأصلي)
- الرابط: https://github.com/openai/whisper
- الترخيص: MIT

## تنقية الصوت

### Audacity
- الرابط: https://github.com/audacity/audacity
- الترخيص: GPL-3.0

```bash
sudo apt install audacity   # لينكس
brew install --cask audacity # ماك
```

## القوالب المرتبطة
- `workflows/02_script_to_voice.sh` — النص يتحول لصوت
- `workflows/03_transcribe_and_subtitles.sh` — تفريغ وكابشن
