#!/usr/bin/env python3
"""make_video.py runs/<session>   ->   runs/<session>/compare.mp4

A short comparison video (1080x1350): the three iPhone screens side by side, cut from the session's one film.
Which launch and which scroll are shown is not chosen by eye: for each app, the warm launch whose "messages visible"
time is the median of its launches, and the robot scroll whose time to message 1 is the median of its passes
(launches.csv and scrolls.csv, written by session.py). The three screens are lined up on the same event.
  A  launch, real time, from 0.15 s before the frame where the icon darkens under the finger
  B  the same, slowed down 6 times (every captured frame is shown, none is invented)
  C  the robot scroll, real time, from 0.3 s before the list first moves; each screen stops on message 1
Needs ffmpeg with libass, and Pillow."""
import csv, re, statistics as st, subprocess, sys
from PIL import Image, ImageDraw

d = sys.argv[1].rstrip("/")
MOV = f"{d}/screen.mov"
apps = ("rn", "exact", "nitro")
names = {"rn": "React Native", "exact": "Exact", "nitro": "Nitro UI"}

def median_row(rows, key, then=None):
    """the row whose value is the median (the nearest one); among several, the nearest to the median of `then`"""
    m, m2 = st.median(float(r[key]) for r in rows), st.median(float(r[then]) for r in rows) if then else 0
    return min(rows, key=lambda r: (abs(float(r[key]) - m), abs(float(r[then]) - m2) if then else 0))

launches = [r for r in csv.DictReader(open(f"{d}/launches.csv")) if r["round"] != "0"]
scrolls = list(csv.DictReader(open(f"{d}/scrolls.csv")))
L = {k: median_row([r for r in launches if r["app"] == k], "visible", "complete") for k in apps}
S = {k: median_row([r for r in scrolls if r["app"] == k], "seconds_to_message_1") for k in apps}
FINGER = {k: float(L[k]["at"]) for k in apps}                # film time of the frame where the icon darkens
VISIBLE = {k: float(L[k]["visible"]) / 1000 for k in apps}
START = {k: float(re.search(r"start ([\d.]+) s", S[k]["track"])[1]) for k in apps}   # the list first moves
UP = {k: float(S[k]["seconds_to_message_1"]) for k in apps}
n_l, n_s = len(launches) // 3, len(scrolls) // 3
for k in apps:
    print(f"{names[k]}: launch of round {L[k]['round']} at {FINGER[k]:.2f} s (visible {L[k]['visible']} ms), "
          f"scroll of round {S[k]['round']} ({UP[k]} s)")

SLOW, PRE, SPAN, SPRE = 6, 0.15, 0.60, 0.3
A = PRE + SPAN + 0.7
B = SLOW * (PRE + SPAN) + 0.8
C = SPRE + max(UP.values()) + 1.0
END = 2.0
TOTAL = A + B + C + END

SW, SH, BZ = 305, 662, 10
PW, PH = SW + 2 * BZ, SH + 2 * BZ
X = {"rn": 30, "exact": (1080 - PW) // 2, "nitro": 1080 - 30 - PW}
Y = 320

fr = Image.new("RGBA", (PW, PH), (0, 0, 0, 0))
dr = ImageDraw.Draw(fr)
dr.rounded_rectangle((0, 0, PW - 1, PH - 1), 51, fill=(18, 18, 20, 255), outline=(92, 92, 98, 255), width=2)
dr.rounded_rectangle((BZ, BZ, BZ + SW - 1, BZ + SH - 1), 42, fill=(0, 0, 0, 0))
fr.save(f"{d}/.frame.png")
mask = Image.new("L", (SW, SH), 0)
ImageDraw.Draw(mask).rounded_rectangle((0, 0, SW - 1, SH - 1), 42, fill=255)
mask.save(f"{d}/.mask.png")
bg = Image.new("RGB", (1080, 1350))
for y in range(1350):
    c = int(14 + 14 * y / 1350)
    ImageDraw.Draw(bg).line([(0, y), (1080, y)], fill=(c, c + 2, c + 6))
bg.save(f"{d}/.bg.png")

def ts(t):
    h, r = divmod(t, 3600); mi, s = divmod(r, 60)
    return f"{int(h)}:{int(mi):02d}:{s:05.2f}"

ev = []
def text(t1, t2, x, y, s, size, colour="FFFFFF", bold=0, an=8, style="S"):
    ev.append(f"Dialogue: 0,{ts(t1)},{ts(t2)},{style},,0,0,0,,{{\\an{an}\\pos({x},{y})\\fs{size}\\b{bold}"
              f"\\1c&H{colour[4:6]}{colour[2:4]}{colour[0:2]}&}}{s}")

for t1, t2, s in [(0, A, "Ouverture"), (A, A + B, f"Ouverture · ralenti ×{SLOW}"),
                  (A + B, A + B + C, "Scroll très rapide vers le haut"),
                  (A + B + C, TOTAL, "Jusqu'au message 1 sur 10 000")]:
    text(t1, t2, 540, 90, s, 54, bold=1)
cx = {k: X[k] + PW // 2 for k in apps}
for k in apps:
    text(0, TOTAL, cx[k], Y + PH + 22, names[k], 40, bold=1)

GREY, GREEN = "BFC5CC", "34C759"
fmt_s = lambda v: f"{v:.1f} s".replace(".", ",")
step = 1 / 60
t = 0.0
while t < TOTAL:
    for k in apps:
        if t < A + B:
            r = t - PRE if t < A else -PRE + (t - A) / SLOW   # seconds since the finger touched the icon
            done = r >= VISIBLE[k]
            s = f"Messages visibles · {VISIBLE[k] * 1000:.0f} ms" if done else f"{max(r, 0) * 1000:.0f} ms"
        else:
            r = t - A - B - SPRE                              # seconds since the list first moved
            done = r >= UP[k]
            s = fmt_s(min(max(r, 0), UP[k]))
        text(t, t + step, cx[k], Y + PH + 76, s, 30 if t < A + B else 34, GREEN if done else GREY)
    t += step
for k in apps:
    text(A + B + SPRE + UP[k], TOTAL, cx[k], Y + PH // 2, f"✓ Message 1 · {fmt_s(UP[k])}", 30, "FFFFFF", 1, 5, "Badge")
text(0, A + B, 540, 1262, f"Même iPhone 17 Pro, builds Release. Pour chaque app, son lancement médian sur {n_l}.\\N"
     "Compteur depuis l'appui du doigt sur l'icône.", 24, "8A9099")
text(A + B, TOTAL, 540, 1262, f"Mêmes gestes pour les trois, envoyés par un robot (6 par seconde). Passe médiane sur {n_s}.\\N"
     "Compteur depuis le premier mouvement de la liste.", 24, "8A9099")

with open(f"{d}/.overlay.ass", "w") as f:
    f.write("""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1350

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: S,Helvetica Neue,40,&H00FFFFFF,&H00FFFFFF,&H00000000,&H80000000,0,0,0,0,100,100,0,0,1,0,2,8,0,0,0,1
Style: Badge,Helvetica Neue,30,&H00FFFFFF,&H00FFFFFF,&H10000000,&H10000000,1,0,0,0,100,100,0,0,3,14,0,5,0,0,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
""" + "\n".join(ev) + "\n")

# Three cuts of the film per app. A cut starts at its -ss, so its frames keep their distance to the event.
inputs, chains = [], []
for i, k in enumerate(apps):
    a, b, c = 3 + 3 * i, 4 + 3 * i, 5 + 3 * i
    launch = ["-ss", f"{FINGER[k] - PRE:.4f}", "-t", f"{PRE + SPAN:.4f}", "-i", MOV]
    inputs += launch + launch + ["-ss", f"{START[k] - SPRE:.4f}", "-t", f"{SPRE + UP[k] + 0.8:.4f}", "-i", MOV]
    chains.append(
        f"[{a}:v]fps=60:start_time=0,trim=0:{PRE + SPAN:.3f},tpad=stop_mode=clone:stop_duration=2,trim=0:{A:.3f},setpts=PTS-STARTPTS[{k}a];"
        f"[{b}:v]setpts={SLOW}*PTS,fps=60:start_time=0,trim=0:{SLOW * (PRE + SPAN):.3f},tpad=stop_mode=clone:stop_duration=2,trim=0:{B:.3f},setpts=PTS-STARTPTS[{k}b];"
        f"[{c}:v]fps=60:start_time=0,tpad=stop_mode=clone:stop_duration={C + END:.3f},trim=0:{C + END:.3f},setpts=PTS-STARTPTS[{k}c];"
        f"[{k}a][{k}b][{k}c]concat=n=3:v=1,fps=60,scale={SW}:{SH},format=rgba[{k}s];[{k}s][m{k}]alphamerge[{k}r]")
fc = ";".join(chains + [
    "[1:v]split=3[mrn][mexact][mnitro]", "[2:v]split=3[frn][fexact][fnitro]",
    f"[0:v][rnr]overlay={X['rn'] + BZ}:{Y + BZ}[o1];[o1][exactr]overlay={X['exact'] + BZ}:{Y + BZ}[o2];"
    f"[o2][nitror]overlay={X['nitro'] + BZ}:{Y + BZ}[o3];"
    f"[o3][frn]overlay={X['rn']}:{Y}[o4];[o4][fexact]overlay={X['exact']}:{Y}[o5];[o5][fnitro]overlay={X['nitro']}:{Y}[o6];"
    f"[o6]ass={d}/.overlay.ass,trim=0:{TOTAL:.3f},format=yuv420p[v]"])
cmd = ["ffmpeg", "-v", "error", "-y", "-loop", "1", "-framerate", "60", "-i", f"{d}/.bg.png", "-loop", "1", "-i", f"{d}/.mask.png",
       "-loop", "1", "-i", f"{d}/.frame.png", *inputs, "-filter_complex", fc, "-map", "[v]", "-t", f"{TOTAL:.3f}", "-r", "60",
       "-c:v", "libx264", "-crf", "18", "-preset", "slow", "-movflags", "+faststart", f"{d}/compare.mp4"]
r = subprocess.run(cmd, capture_output=True, text=True)
print(r.stderr[-2000:] or f"ok {d}/compare.mp4, {TOTAL:.1f} s")
