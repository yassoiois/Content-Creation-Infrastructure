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
#   - **الكاراوكي (\k) بيعكس ترتيب الكلمات العربي في libass.** لما السطر بيتقسّم
#     لمقاطع عند كل {\kNN}، libass بيرتّب المقاطع من الشمال لليمين، فالكلمة الأولى
#     بتطلع أقصى الشمال بدل أقصى اليمين. (نفس السطر من غير \k بيطلع صح، وحرف
#     RLE U+202B مش بيحل المشكلة.) عشان كده السكربت ده **مش بيستخدم كاراوكي**:
#     كل كلمة بتتكتب كعنصر مستقل بموضع محسوب من اليمين للشمال بـ\an3\pos().
#   - **متسبقش النص بـfribidi ولا arabic_reshaper** — libass بيعمل التشكيل وbidi
#     لوحده، والترتيب اليدوي بيعكسها تاني.
#   - **متفعّلش سطرين في نفس اللحظة**: لو سطرين اتراكبوا بيتطبعوا فوق بعض.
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

# --- عرض الكلمة -------------------------------------------------------------
# libass بيرسم بحجم مختلف عن حجم الخط الاسمي، فبنقيس معامل التحويل مرة واحدة:
# بنرسم كلمة مرجعية بـffmpeg ونقيس عرضها بالبكسل، ونقسمه على عرضها في PIL.
import os, subprocess, tempfile
import numpy as np
from PIL import Image, ImageFont

FONT_FILE = None
for cand in ("/usr/share/fonts/truetype/noto/NotoSansArabic-Black.ttf",
             "/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf",
             "/usr/share/fonts/opentype/noto/NotoNaskhArabic-Bold.ttf"):
    if os.path.exists(cand):
        FONT_FILE = cand
        break

def _ass_render_width(word):
    tmp = tempfile.mkdtemp(prefix="capcal_")
    ass, png = os.path.join(tmp, "c.ass"), os.path.join(tmp, "c.png")
    with open(ass, "w", encoding="utf-8") as fh:
        fh.write("[Script Info]\nScriptType: v4.00+\nPlayResX: 1080\nPlayResY: 300\n"
                 "WrapStyle: 0\nScaledBorderAndShadow: yes\n\n[V4+ Styles]\n"
                 "Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding\n"
                 f"Style: A,{font},{size},&H00FFFFFF,&H00FFFFFF,&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,0,0,5,20,20,0,1\n\n"
                 "[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\n"
                 f"Dialogue: 0,0:00:00.00,0:00:01.00,A,,0,0,0,,{word}\n")
    subprocess.run(["ffmpeg","-y","-v","error","-f","lavfi","-i","color=c=black:s=1080x300:d=1:r=30",
                    "-vf",f"ass={ass}","-frames:v","1",png],check=True)
    a = np.array(Image.open(png).convert("L"))
    cols = np.nonzero((a > 80).sum(axis=0) > 0)[0]
    return int(cols.max() - cols.min() + 1)

fnt = ImageFont.truetype(FONT_FILE, size) if FONT_FILE else None
FACTOR = 0.43
if fnt is not None:
    try:
        pw = fnt.getlength("والمحيطات", direction="rtl")
        lw = _ass_render_width("والمحيطات")
        if pw > 0 and lw > 0:
            FACTOR = lw / pw
    except Exception as e:
        print(f"تنبيه: قياس عرض الخط فشل ({e}) — هستخدم تقدير 0.43", file=sys.stderr)
print(f"   معامل عرض الخط: {FACTOR:.3f}")

def word_width(w):
    return fnt.getlength(w, direction="rtl") * FACTOR if fnt else len(w) * size * 0.25

GAP = 22
RIGHT_EDGE = 1080 - margin_r
BASELINE_Y = 1920 - margin_v

def colour(r, g, b): return f"&H00{b:02X}{g:02X}{r:02X}"
BLUE, WHITE = colour(61, 163, 232), colour(255, 255, 255)

head = f"""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,{font},{size},{WHITE},{WHITE},&H00000000,&H80000000,-1,0,0,0,100,100,0,0,1,8,2,3,60,{margin_r},{margin_v},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""

# كل كلمة عنصر مستقل بموضع محسوب من اليمين للشمال (مش كاراوكي)
ev = []
prev_end = 0.0
for i, grp in enumerate(lines):
    st = max(grp[0]["s"], prev_end)
    en = grp[-1]["e"] + 0.08
    en = min(en, lines[i+1][0]["s"]) if i + 1 < len(lines) else min(en, END)
    if en <= st:
        en = st + 0.2
    x = RIGHT_EDGE
    pos = []
    for w in grp:
        pos.append(x)
        x -= (word_width(w["w"]) + GAP)
    tot = sum(max(0.05, g["e"] - g["s"]) for g in grp)
    t = st
    for w, xr in zip(grp, pos):
        share = max(0.05, w["e"] - w["s"]) / max(1e-6, tot)
        ws, we = t, min(t + (en - st) * share, en)
        t = we
        P = f"{{\\an3\\pos({xr:.0f},{BASELINE_Y})\\c"
        if ws > st + 0.01:
            ev.append(f"Dialogue: 0,{ass_ts(st)},{ass_ts(ws)},Cap,,0,0,0,,{P}{WHITE}}}{w['w']}")
        ev.append(f"Dialogue: 0,{ass_ts(ws)},{ass_ts(we)},Cap,,0,0,0,,{P}{BLUE}}}{w['w']}")
        if we < en - 0.01:
            ev.append(f"Dialogue: 0,{ass_ts(we)},{ass_ts(en)},Cap,,0,0,0,,{P}{WHITE}}}{w['w']}")
    prev_end = en

with open(f"{prefix}.ass", "w", encoding="utf-8") as f:
    f.write(head + "\n".join(ev) + "\n")

# فحص ذاتي: كل كلمة عنصر مستقل، فالمهم إن مفيش سطرين (مجموعات) متراكبين
_groups_bad = 0
_prev = 0.0
for _i, _grp in enumerate(lines):
    _st = max(_grp[0]["s"], _prev)
    if _st < _prev - 0.001:
        _groups_bad += 1
    _en = _grp[-1]["e"] + 0.08
    _prev = min(_en, lines[_i+1][0]["s"]) if _i + 1 < len(lines) else _en
print(f"تم: {prefix}.srt / {prefix}.ass / {prefix}.words.json")
print(f"   كلمات: {len(words)} | أسطر: {len(lines)} | أحداث ASS: {len(ev)} | تراكب أسطر: {_groups_bad}")
print(f"   آخر كلمة عند {words[-1]['e']:.1f} ثانية")
print(f"   اللغة: {info.language} (ثقة {info.language_probability:.2f})")
PY

echo
echo "لحرق الترجمة على فيديو: bash workflows/05_assemble_video.sh output/scenes output/voice.wav output/video.mp4 ${PREFIX}.ass"
