#!/usr/bin/env bash
# 03 — صوت → تفريغ بكلمات + SRT + ASS (كلمة ملوّنة) جاهز للحرق
#
# الاستخدام:
#   bash workflows/03_transcribe_and_subtitles.sh output/voice.wav output/subtitles
#
# بيطلع 3 ملفات:
#   output/subtitles.srt         ترجمة عادية (لأي برنامج مونتاج)
#   output/subtitles.ass         ترجمة بكلمة ملوّنة (الكلمة اللي بتتقال أزرق والباقي أبيض)
#   output/subtitles.words.json  توقيت كل كلمة
#
# متغيرات اختيارية:
#   WHISPER_MODEL=small   (tiny/base/small/medium — أكبر = أدق وأبطأ)
#   WHISPER_LANG=ar
#   ASS_FONT="Noto Sans Arabic"   ASS_SIZE=158   ASS_MARGIN_V=430   MAX_WORDS=3
#
# تجهيز مرة واحدة:
#   python3 -m pip install faster-whisper
#   sudo apt install fonts-noto-core        # خط عربي للترجمة المحروقة
#
# ملاحظات مهمة عن العربي (اقراها قبل ما تلمس الترتيب):
#   - التوقيت بيطلع من تفريغ Whisper على الصوت نفسه (word_timestamps=True)، مش تقديري.
#   - لو التفريغ غلط في كلمة، صحّحها في ملف .srt — التوقيت بيفضل زي ما هو.
#   - **متسبقش النص بـfribidi ولا arabic_reshaper.** libass بيطبّق خوارزمية bidi
#     جوّاه (عبر fribidi/harfbuzz) على السطر كله. لو رتّبت الكلمات بصريًا بنفسك،
#     libass هيعكسها تاني وهتطلع مقلوبة. اكتب النص بترتيبه المنطقي عادي.
#   - اللي بيكسر الترتيب فعلاً هو **تراكب الأسطر**: لو سطرين اتفعّلوا في نفس اللحظة
#     بيتطبعوا فوق بعض وبيتقروا كجملة ملهاش معنى. السكربت ده بيضمن صفر تراكب
#     (نهاية كل سطر = بداية اللي بعده بالظبط).
#   - اتأكد إن FFmpeg مبني بـharfbuzz + fribidi:  ffmpeg -filters | grep -w ass
#     ولو الخط مش موجود، العربي هيطلع مربعات — نزّل fonts-noto-core.
set -euo pipefail

AUDIO="${1:-output/voice.wav}"
PREFIX="${2:-output/subtitles}"
WHISPER_MODEL="${WHISPER_MODEL:-small}"
WHISPER_LANG="${WHISPER_LANG:-ar}"
ASS_FONT="${ASS_FONT:-Noto Sans Arabic}"
ASS_SIZE="${ASS_SIZE:-158}"
ASS_MARGIN_V="${ASS_MARGIN_V:-430}"
ASS_MARGIN_R="${ASS_MARGIN_R:-100}"   # هامش يمين — الترجمة محاذية لليمين مش في النص
MAX_WORDS="${MAX_WORDS:-3}"

[ -f "$AUDIO" ] || { echo "مش لاقي الصوت: $AUDIO" >&2; exit 1; }
mkdir -p "$(dirname "$PREFIX")"

if command -v fc-list >/dev/null 2>&1; then
  # set +o pipefail مؤقتًا: grep -q بيقفل الأنبوب فبيخلي fc-list يخرج بخطأ وهمي
  set +o pipefail
  fc-list 2>/dev/null | grep -qi "noto sans arabic" || \
    echo "تنبيه: خط Noto Sans Arabic مش مثبت — الترجمة المحروقة هتطلع مربعات. ثبّته: sudo apt install fonts-noto-core" >&2
  set -o pipefail
fi

python3 - "$AUDIO" "$PREFIX" "$WHISPER_MODEL" "$WHISPER_LANG" "$ASS_FONT" "$ASS_SIZE" "$ASS_MARGIN_V" "$ASS_MARGIN_R" "$MAX_WORDS" <<'PY'
import json, re, sys
from faster_whisper import WhisperModel

audio, prefix, model_size, lang, font, size, margin_v, margin_r, max_words = sys.argv[1:10]
size, margin_v, margin_r, max_words = int(size), int(margin_v), int(margin_r), int(max_words)

def ts(t):
    h=int(t//3600); m=int((t%3600)//60); s=int(t%60); ms=int(round((t-int(t))*1000))
    if ms == 1000: s, ms = s+1, 0
    return f"{h:02d}:{m:02d}:{s:02d},{ms:03d}"

def ass_ts(t):
    h=int(t//3600); m=int((t%3600)//60); s=t%60
    return f"{h}:{m:02d}:{s:05.2f}"

model = WhisperModel(model_size, device="cpu", compute_type="int8")
segments, info = model.transcribe(audio, language=lang, word_timestamps=True,
                                  vad_filter=True, beam_size=2)

words, segs = [], []
for seg in segments:
    segs.append(seg)
    for w in (seg.words or []):
        t = w.word.strip()
        if t:
            words.append({"w": t, "s": round(w.start, 3), "e": round(w.end, 3)})

if not words:
    sys.exit("الملف الصوتي فاضي أو Whisper مطلعش كلام.")

with open(f"{prefix}.words.json", "w", encoding="utf-8") as f:
    json.dump(words, f, ensure_ascii=False, indent=0)

with open(f"{prefix}.srt", "w", encoding="utf-8") as f:
    for i, s in enumerate(segs, 1):
        f.write(f"{i}\n{ts(s.start)} --> {ts(s.end)}\n{s.text.strip()}\n\n")

# تجميع الكلمات في سطور (بحد أقصى max_words، وقطع عند علامة ترقيم)
lines, cur = [], []
for w in words:
    cur.append(w)
    punct = bool(re.search(r'[.،:؟!]$', w["w"]))
    if len(cur) >= max_words or (punct and len(cur) >= 2):
        lines.append(cur); cur = []
if cur: lines.append(cur)

END = words[-1]["e"] + 0.4
def colour(r, g, b): return f"&H00{b:02X}{g:02X}{r:02X}"
head = f"""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,{font},{size},{colour(61,163,232)},{colour(255,255,255)},&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,8,2,3,60,{margin_r},{margin_v},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
ev = []
prev_end = 0.0
for i, grp in enumerate(lines):
    # سطر واحد بس على الشاشة في أي لحظة: البداية = نهاية السطر اللي قبله
    st = max(grp[0]["s"], prev_end)
    en = grp[-1]["e"] + 0.08
    en = min(en, lines[i+1][0]["s"]) if i + 1 < len(lines) else min(en, END)
    if en <= st:
        en = st + 0.2
    dur = en - st
    tot = sum(max(1, len(w["w"])) for w in grp)
    parts = [f"{{\\k{max(6, int(round(dur*max(1,len(w['w']))/tot*100)))}}}{w['w']}" for w in grp]
    ev.append(f"Dialogue: 0,{ass_ts(st)},{ass_ts(en)},Cap,,0,0,0,,{' '.join(parts)}")
    prev_end = en

with open(f"{prefix}.ass", "w", encoding="utf-8") as f:
    f.write(head + "\n".join(ev) + "\n")

# فحص ذاتي: مفيش سطرين شغالين في نفس الوقت
def _sec(t):
    h, m, x = t.split(":"); return int(h)*3600 + int(m)*60 + float(x)
_prev, _bad = 0.0, 0
for _line in ev:
    _p = _line.split(",")
    if _sec(_p[1]) < _prev - 0.001: _bad += 1
    _prev = _sec(_p[2])
print(f"تم: {prefix}.srt / {prefix}.ass / {prefix}.words.json")
print(f"   تراكب الأسطر: {_bad} (لازم يكون 0)")
print(f"   {len(words)} كلمة، {len(lines)} سطر ترجمة، آخر كلمة عند {words[-1]['e']:.1f} ثانية")
print(f"   اللغة: {info.language} (ثقة {info.language_probability:.2f})")
PY

echo
echo "لحرق الترجمة على فيديو: bash workflows/05_assemble_video.sh output/scenes output/voice.wav output/video.mp4 ${PREFIX}.ass"
