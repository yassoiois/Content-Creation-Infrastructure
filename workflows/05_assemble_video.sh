#!/usr/bin/env bash
# 05 — تجميع الفيديو: مشاهد + صوت + ترجمة محروقة + تطبيع صوت
#
# الاستخدام:
#   bash workflows/05_assemble_video.sh output/scenes output/voice.wav output/video.mp4 [output/subtitles.ass]
#
# اللي بيعمله:
#   1. بيقص/بيكبّر كل صورة لـ1080×1920 (من غير تشويه)
#   2. بيحط حركة كاميرا لكل مشهد (زووم داخل / زووم بره / بان) — مش صور ثابتة
#   3. بيجمع المشاهد ويحرق الترجمة (لو ممرر ملف .ass)
#   4. بيظبط الصوت (loudnorm لـ-14 LUFS زي ما يوتيوب بيحب + highpass)
#
# متغيرات اختيارية:
#   WIDTH=1080 HEIGHT=1920 FPS=30 CRF=19
#   SCENE_SECONDS=6        مدة كل مشهد لو مفيش ملف توقيت
#   AUDIO_FILTER="..."     لو عايز تغيّر معالجة الصوت
#
# توقيت المشاهد: حط ملف output/scenes/timing.txt فيه مدة كل مشهد في سطر
#   (6.5 / 8 / 5.5 ...) — لازم عدد السطور يساوي عدد الصور.
#
# ملاحظة عن العربي في الترجمة المحروقة:
#   السكربت ده بيحرق ملف .ass زي ما هو. libass بيتعامل مع العربي (تشكيل + bidi)
#   لوحده، فمتحاولش ترتّب الكلمات بصريًا قبل الحرق. لو الترجمة طلعت مقلوبة،
#   السبب الغالب سطرين متراكبين في الـ.ass مش الاتجاه — شوف 03 واتأكد إن التراكب 0.
set -euo pipefail

IMAGES_DIR="${1:-output/scenes}"
AUDIO="${2:-output/voice.wav}"
OUT_FILE="${3:-output/video.mp4}"
SUBS="${4:-}"
WIDTH="${WIDTH:-1080}"; HEIGHT="${HEIGHT:-1920}"; FPS="${FPS:-30}"; CRF="${CRF:-19}"
SCENE_SECONDS="${SCENE_SECONDS:-6}"
AUDIO_FILTER="${AUDIO_FILTER:-highpass=f=70,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000}"

die() { echo "خطأ: $*" >&2; exit 1; }
command -v ffmpeg >/dev/null 2>&1 || die "ffmpeg مش مثبت. لينكس: sudo apt install ffmpeg / ماك: brew install ffmpeg"
[ -f "$AUDIO" ] || die "مش لاقي الصوت: $AUDIO"
[ -n "$SUBS" ] && [ ! -f "$SUBS" ] && die "مش لاقي الترجمة: $SUBS"
mkdir -p "$IMAGES_DIR" "$(dirname "$OUT_FILE")"

python3 - "$IMAGES_DIR" "$AUDIO" "$OUT_FILE" "$SUBS" "$WIDTH" "$HEIGHT" "$FPS" "$CRF" "$SCENE_SECONDS" "$AUDIO_FILTER" <<'PY'
import glob, json, os, shutil, subprocess, sys, tempfile
from PIL import Image

images_dir, audio, out_file, subs, W, H, FPS, CRF, scene_seconds, audio_filter = sys.argv[1:11]
W, H, FPS, CRF = int(W), int(H), int(FPS), int(CRF)
scene_seconds = float(scene_seconds)

def run(cmd):
    p = subprocess.run(cmd, capture_output=True, text=True)
    if p.returncode != 0:
        sys.exit("ffmpeg فشل:\n" + " ".join(cmd) + "\n" + p.stderr[-1500:])

images = []
for ext in ("png", "jpg", "jpeg", "webp"):
    images += glob.glob(os.path.join(images_dir, f"*.{ext}"))
images = sorted(images, key=lambda p: os.path.basename(p).lower())

dur = float(subprocess.run(["ffprobe","-v","error","-show_entries","format=duration",
                            "-of","csv=p=0", audio], capture_output=True, text=True).stdout.strip())

if not images:
    print("تنبيه: مفيش صور في " + images_dir + " — هعمل مشاهد بديلة بسيطة عشان خط الإنتاج يخلص.")
    print("        شوف workflows/04_images.md عشان تجيب مشاهد حقيقية أو تولّدها.")
    import random
    random.seed(7)
    tmp = os.path.join(images_dir, "_placeholder")
    os.makedirs(tmp, exist_ok=True)
    for i in range(4):
        im = Image.new("RGB", (W, H), (6, 10, 20))
        px = im.load()
        for _ in range(900):
            x, y = random.randrange(W), random.randrange(H)
            v = random.randrange(120, 255)
            px[x, y] = (v, v, v)
        im.save(os.path.join(tmp, f"scene_{i+1:03d}.png"))
    images = sorted(glob.glob(os.path.join(tmp, "*.png")))

timing_file = os.path.join(images_dir, "timing.txt")
if os.path.exists(timing_file):
    durs = [float(x) for x in open(timing_file).read().split() if x.strip()]
    if len(durs) != len(images):
        sys.exit(f"timing.txt فيه {len(durs)} مدة وعدد الصور {len(images)} — لازم يتساووا.")
    scale = dur / sum(durs)
    durs = [d * scale for d in durs]
else:
    durs = [dur / len(images)] * len(images)

tmpdir = tempfile.mkdtemp(prefix="assemble_")
motions = ["zin", "zout", "panup", "panright"]
clips = []
print(f"بنجهّز {len(images)} مشهد ({dur:.1f} ثانية، {W}x{H}@{FPS})")

for i, (img, d) in enumerate(zip(images, durs)):
    n = max(2, int(round(d * FPS)))
    pre = os.path.join(tmpdir, f"prep_{i:03d}.png")
    im = Image.open(img).convert("RGB")
    tw, th = int(W * 1.5), int(H * 1.5)                 # 1.5x عشان الزووم يبقى ناعم
    s = max(tw / im.width, th / im.height)
    im = im.resize((max(tw, int(im.width * s + 0.5)), max(th, int(im.height * s + 0.5))), Image.LANCZOS)
    left, top = (im.width - tw) // 2, (im.height - th) // 2
    im.crop((left, top, left + tw, top + th)).save(pre)

    m = motions[i % len(motions)]
    cx, cy = "x='iw/2-(iw/zoom/2)'", "y='ih/2-(ih/zoom/2)'"
    if m == "zin":
        vf = f"zoompan=z='1+0.12*on/{n}':{cx}:{cy}:d={n}:s={W}x{H}:fps={FPS}"
    elif m == "zout":
        vf = f"zoompan=z='1.12-0.12*on/{n}':{cx}:{cy}:d={n}:s={W}x{H}:fps={FPS}"
    elif m == "panup":
        vf = f"zoompan=z='1.10':{cx}:y='(ih-ih/zoom)*(1-on/{n})':d={n}:s={W}x{H}:fps={FPS}"
    else:
        vf = f"zoompan=z='1.10':x='(iw-iw/zoom)*(on/{n})':{cy}:d={n}:s={W}x{H}:fps={FPS}"

    clip = os.path.join(tmpdir, f"clip_{i:03d}.mp4")
    run(["ffmpeg","-y","-v","error","-loop","1","-framerate",str(FPS),"-i",pre,"-vf",vf,
         "-frames:v",str(n),"-c:v","libx264","-preset","veryfast","-crf",str(CRF),
         "-pix_fmt","yuv420p","-r",str(FPS),clip])
    clips.append(clip)

lst = os.path.join(tmpdir, "list.txt")
with open(lst, "w") as f:
    for c in clips:
        f.write(f"file '{c}'\n")

cmd = ["ffmpeg","-y","-v","error","-f","concat","-safe","0","-i",lst,"-i",audio]
if subs:
    cmd += ["-vf", f"ass={subs}"]
cmd += ["-af", audio_filter, "-c:v","libx264","-preset","veryfast","-crf",str(CRF),
        "-pix_fmt","yuv420p","-r",str(FPS),"-c:a","aac","-b:a","192k","-shortest",out_file]
run(cmd)

out_dur = subprocess.run(["ffprobe","-v","error","-show_entries","format=duration","-of","csv=p=0",out_file],
                         capture_output=True, text=True).stdout.strip()
print(f"تم: {out_file}  ({float(out_dur):.1f} ثانية، {os.path.getsize(out_file)/1e6:.1f}MB)")
if subs: print(f"   الترجمة محروقة من: {subs}")
shutil.rmtree(tmpdir, ignore_errors=True)
PY
