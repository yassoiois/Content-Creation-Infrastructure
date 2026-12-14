#!/usr/bin/env bash
# 05 — يجمّع صور المشاهد + الصوت في فيديو واحد
#
# الاستخدام:
#   ./workflows/05_assemble_video.sh output/scenes output/voice.wav output/video.mp4
#
# تجهيز مرة واحدة:
#   تثبيت ffmpeg (sudo apt install ffmpeg / brew install ffmpeg)
set -euo pipefail

IMAGES_DIR="${1:-output/scenes}"
AUDIO="${2:-output/voice.wav}"
OUT_FILE="${3:-output/video.mp4}"

if [ ! -f "$AUDIO" ]; then echo "مش لاقي الصوت: $AUDIO"; exit 1; fi
if ! ls "$IMAGES_DIR"/*.png >/dev/null 2>&1; then echo "مفيش صور في: $IMAGES_DIR"; exit 1; fi

mkdir -p "$(dirname "$OUT_FILE")"

# مدة الصوت بالثواني
DURATION=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$AUDIO")
COUNT=$(ls "$IMAGES_DIR"/*.png | wc -l | tr -d ' ')
PER=$(python3 -c "print(round(float('$DURATION')/max(1,$COUNT), 3))")

# قائمة concat: كل صورة بمدة متساوية
LIST=$(mktemp)
python3 - "$IMAGES_DIR" "$PER" "$LIST" <<'PY'
import glob, sys
images_dir, per, list_path = sys.argv[1], sys.argv[2], sys.argv[3]
files = sorted(glob.glob(f"{images_dir}/*.png"))
with open(list_path, "w", encoding="utf-8") as f:
    for p in files:
        f.write(f"file '{p}'\nduration {per}\n")
    f.write(f"file '{files[-1]}'\n")   # آخر صورة تتكرر (شرط concat)
PY

ffmpeg -y -f concat -safe 0 -i "$LIST" -i "$AUDIO" \
  -c:v libx264 -pix_fmt yuv420p -r 30 -shortest "$OUT_FILE"

rm -f "$LIST"
echo "تم إنشاء الفيديو: $OUT_FILE"
