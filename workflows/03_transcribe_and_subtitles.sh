#!/usr/bin/env bash
# 03 — يفريغ الصوت لنص ويكتب ملف ترجمة .srt
#
# الاستخدام:
#   ./workflows/03_transcribe_and_subtitles.sh output/voice.wav output/subtitles.srt
#
# تجهيز مرة واحدة:
#   pip install faster-whisper
set -euo pipefail

AUDIO="${1:-output/voice.wav}"
SRT_OUT="${2:-output/subtitles.srt}"

if [ ! -f "$AUDIO" ]; then
  echo "مش لاقي الصوت: $AUDIO"
  exit 1
fi

mkdir -p "$(dirname "$SRT_OUT")"

python3 - "$AUDIO" "$SRT_OUT" <<'PY'
import sys
from faster_whisper import WhisperModel

audio_path, srt_path = sys.argv[1], sys.argv[2]

# small أسرع، medium أدق. غيّرها حسب جهازك.
model = WhisperModel("small", compute_type="int8")
segments, info = model.transcribe(audio_path, vad_filter=True)

def ts(t: float) -> str:
    h = int(t // 3600)
    m = int((t % 3600) // 60)
    s = int(t % 60)
    ms = int((t - int(t)) * 1000)
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"

with open(srt_path, "w", encoding="utf-8") as f:
    for i, seg in enumerate(segments, 1):
        f.write(f"{i}\n{ts(seg.start)} --> {ts(seg.end)}\n{seg.text.strip()}\n\n")

print("تم إنشاء الترجمة:", srt_path)
PY

# لو عايز تحرق الترجمة على فيديو موجود:
# ffmpeg -y -i output/video.mp4 -vf "subtitles=output/subtitles.srt" -c:a copy output/video_subbed.mp4
