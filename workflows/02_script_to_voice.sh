#!/usr/bin/env bash
# 02 — نص → صوت (Piper)
#
# الاستخدام:
#   bash workflows/02_script_to_voice.sh output/script.txt output/voice.wav [اسم-الصوت]
#
# متغيرات اختيارية:
#   PIPER_MODEL_DIR    مكان موديلات الأصوات (افتراضي: models)
#   LENGTH_SCALE       سرعة الكلام: 1.0 طبيعي، أقل = أسرع (افتراضي: 0.92)
#   SENTENCE_SILENCE   سكوت بين الجمل بالثواني (افتراضي: 0.10)
#
# تجهيز مرة واحدة:
#   python3 -m pip install piper-tts
#   (الموديل بينزل لوحده أول مرة — مش محتاج تعمل حاجة)
#
# ليه Piper للعربي؟
#   - Piper: فيه أصوات عربية جاهزة (ar_JO-kareem-low / -medium، ar_JO-clartts-medium)
#     وبيشتغل على المعالج بسرعة ومن غير إنترنت بعد التنزيل. ده الافتراضي هنا.
#   - Kokoro: صوته حلو وخفيف بس لغاته (إنجليزي، إسباني، فرنسي، هندي، إيطالي،
#     ياباني، برتغالي، صيني) مفيهاش عربي — مش مناسب للمحتوى العربي.
#   - F5-TTS: جودة أعلى وتقليد نبرة صوت من مقطع مرجعي، بس محتاج ماشين أقوى
#     (GPU أو رام كتير) وتجهيز مقطع مرجعي — مش عملي على جهاز ضعيف.
set -euo pipefail

SCRIPT_FILE="${1:-output/script.txt}"
OUT_FILE="${2:-output/voice.wav}"
VOICE="${3:-ar_JO-kareem-medium}"
MODEL_DIR="${PIPER_MODEL_DIR:-models}"
LENGTH_SCALE="${LENGTH_SCALE:-0.92}"
SENTENCE_SILENCE="${SENTENCE_SILENCE:-0.10}"

die() { echo "خطأ: $*" >&2; exit 1; }

command -v piper >/dev/null 2>&1 || die "piper مش مثبت. شغّل: python3 -m pip install piper-tts"
[ -f "$SCRIPT_FILE" ] || die "مش لاقي الملف: $SCRIPT_FILE"
mkdir -p "$(dirname "$OUT_FILE")" "$MODEL_DIR"

# الموديل لازم يكون مسار ملف .onnx — مش اسم الصوت
MODEL="$MODEL_DIR/$VOICE.onnx"
if [ ! -f "$MODEL" ]; then
  echo "بننزّل موديل الصوت $VOICE لأول مرة..."
  python3 -m piper.download_voices "$VOICE" --download-dir "$MODEL_DIR" \
    || die "تنزيل الموديل فشل. نزّله يدويًا من https://huggingface.co/rhasspy/piper-voices"
  [ -f "$MODEL" ] || MODEL="$(find "$MODEL_DIR" -name "$VOICE.onnx" | head -1)"
fi
[ -f "$MODEL" ] || die "مش لاقي الموديل: $MODEL"

echo "بنولّد الصوت: $VOICE (length_scale=$LENGTH_SCALE)"
piper --model "$MODEL" --output_file "$OUT_FILE" \
      --length-scale "$LENGTH_SCALE" --sentence-silence "$SENTENCE_SILENCE" \
      < "$SCRIPT_FILE"

DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT_FILE" 2>/dev/null || echo "0")
# عدد الكلمات بيتحسب ببايثون — wc -w بيغلط مع العربي في بعض الأنظمة
python3 - "$OUT_FILE" "$DUR" "$SCRIPT_FILE" <<'PY'
import sys
out, d, script = sys.argv[1], float(sys.argv[2] or 0), sys.argv[3]
words = len(open(script, encoding="utf-8").read().split())
print(f"تم: {out}  ({d:.1f} ثانية، {words} كلمة)")
if d > 0:
    print(f"السرعة: {words/d*60:.0f} كلمة/دقيقة — قالب القناة حوالي 124، والمقبول 100-140.")
PY
