#!/usr/bin/env bash
# 02 — يحوّل ملف نص إلى ملف صوت باستخدام Piper
#
# الاستخدام:
#   ./workflows/02_script_to_voice.sh output/script.txt output/voice.wav [اسم-الصوت]
#
# تجهيز مرة واحدة:
#   pip install piper-tts
#   ملفات الأصوات: https://huggingface.co/rhasspy/piper-voices
set -euo pipefail

SCRIPT_FILE="${1:-output/script.txt}"
OUT_FILE="${2:-output/voice.wav}"
VOICE="${3:-ar_JO-kareem-medium}"

if ! command -v piper >/dev/null 2>&1; then
  echo "piper مش مثبت. شغّل: pip install piper-tts"
  exit 1
fi

if [ ! -f "$SCRIPT_FILE" ]; then
  echo "مش لاقي الملف: $SCRIPT_FILE"
  exit 1
fi

mkdir -p "$(dirname "$OUT_FILE")"

# ملاحظة: لو نسختك من piper رفضت --output_file، جرّب --output-file أو -f
piper --model "$VOICE" --output_file "$OUT_FILE" < "$SCRIPT_FILE"

echo "تم إنشاء الصوت: $OUT_FILE"
