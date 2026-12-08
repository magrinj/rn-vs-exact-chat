#!/usr/bin/env python3
"""clips.py runs/<session>   ->   runs/<session>/jumps.mp4, launch.mp4 and scroll.mp4

Short clips cut from the session's film, to show what the tables say. Nothing is picked by eye:
  jumps.mp4   every jump the tracker found (scrolls.csv): the second before and the second after it at real speed,
              then the 0.35 s around it 8 times slower
  launch.mp4  the three apps side by side, each on the warm launch whose "messages visible" time is the median of
              its launches, lined up on the frame where the icon darkens, 8 times slower
  scroll.mp4  the three apps side by side, each on the robot pass whose time to message 1 is the median of its
              passes, lined up on the first movement of the list: two seconds at real speed, then 4 times slower.
              The two seconds are those where React Native's share of readable frames is closest to that of its
              whole pass.
Every captured frame is shown, none is invented. Needs ffmpeg."""
import csv, json, re, statistics as st, subprocess, sys

d = sys.argv[1].rstrip("/")
MOV = f"{d}/screen.mov"
apps = ("rn", "exact", "nitro")
names = {"rn": "React Native", "exact": "Exact", "nitro": "Nitro UI"}
FONT = "fontfile=/System/Library/Fonts/Helvetica.ttc:fontcolor=white"
scrolls = list(csv.DictReader(open(f"{d}/scrolls.csv")))
launches = [r for r in csv.DictReader(open(f"{d}/launches.csv")) if r["round"] != "0"]

def median_row(rows, key, then=None):
    """the row whose value is the median (the nearest one); among several, the nearest to the median of `then`"""
    m, m2 = st.median(float(r[key]) for r in rows), st.median(float(r[then]) for r in rows) if then else 0
    return min(rows, key=lambda r: (abs(float(r[key]) - m), abs(float(r[then]) - m2) if then else 0))

def caption(name, text):
    with open(f"{d}/.{name}.txt", "w") as f: f.write(text)
    return f"{d}/.{name}.txt"

def encode(inputs, graph, out):
    subprocess.run(["ffmpeg", "-v", "error", "-y", *inputs, "-filter_complex", graph, "-map", "[v]", "-r", "60",
                    "-c:v", "libx264", "-crf", "27", "-movflags", "+faststart", f"{d}/{out}"], check=True)
    print(f"ok {d}/{out}")

def cut(n, a, b, speed):
    """input number n: the film from a to b, played `speed` times slower"""
    return (["-ss", f"{a:.4f}", "-t", f"{b - a:.4f}", "-i", MOV],
            f"[{n}:v]setpts={speed}*PTS,fps=60:start_time=0,trim=0:{speed * (b - a):.3f},setpts=PTS-STARTPTS")

def jumps():
    inputs, chains, n = [], [], 0
    for r in scrolls:
        for t, size in re.findall(r"\(([\d.]+), (\d+)\)", r["jumps"]):
            t = float(t)  # time of the frame the list landed on, in seconds of the film
            for a, b, speed, pace in ((t - 1, t + 1, 1, "real speed"), (t - 0.15, t + 0.2, 8, "8 times slower")):
                text = caption(f"jump{n}", f"{names[r['app']]}, round {r['round']}: {int(size):,} messages between two frames\n{pace}")
                i, c = cut(n, a, b, speed)
                inputs += i
                chains.append(f"{c},scale=540:-2,pad=iw:ih+84:0:84:black,drawtext=textfile={text}:{FONT}:fontsize=19:x=16:y=16:line_spacing=8[v{n}]")
                n += 1
    if n: encode(inputs, ";".join(chains) + ";" + "".join(f"[v{k}]" for k in range(n)) + f"concat=n={n}:v=1,format=yuv420p[v]", "jumps.mp4")

def side_by_side(parts, out):
    """parts: [(caption, {app: (from, to)}, speed)], the three apps next to each other, one part after the other"""
    inputs, chains, n = [], [], 0
    for p, (text, spans, speed) in enumerate(parts):
        for k in apps:
            i, c = cut(n, *spans[k], speed)
            inputs += i
            chains.append(f"{c},scale=360:-2,pad=iw:ih+44:0:44:black,drawtext=text='{names[k]}':{FONT}:fontsize=22:x=(w-text_w)/2:y=12[c{n}]")
            n += 1
        chains.append(f"[c{n - 3}][c{n - 2}][c{n - 1}]hstack=3,pad=iw:ih+72:0:72:black,"
                      f"drawtext=textfile={caption(out + str(p), text)}:{FONT}:fontsize=20:x=16:y=14:line_spacing=8[p{p}]")
    encode(inputs, ";".join(chains) + ";" + "".join(f"[p{p}]" for p in range(len(parts))) + f"concat=n={len(parts)}:v=1,format=yuv420p[v]", out + ".mp4")

def launch():
    at = {k: float(median_row([r for r in launches if r["app"] == k], "visible", "complete")["at"]) for k in apps}
    side_by_side([(f"Launch from a tap on the icon, 8 times slower. Each app's median launch of {len(launches) // 3},\n"
                   "lined up on the frame where the icon darkens under the finger.", {k: (at[k] - 0.05, at[k] + 0.55) for k in apps}, 8)], "launch")

def scroll():
    med = {k: median_row([r for r in scrolls if r["app"] == k], "seconds_to_message_1") for k in apps}
    start = {k: float(re.search(r"start ([\d.]+) s", med[k]["track"])[1]) for k in apps}
    # the two seconds where React Native's share of readable frames is closest to that of its whole pass
    name = f"{d}/scroll-rn-{med['rn']['round']}"
    shot = [t for t, _ in json.load(open(name + ".frames.json"))]
    seen = {round(float(r["t"]), 3) for r in csv.DictReader(open(name + ".track.csv"))}
    whole = int(med["rn"]["readable_frames"]) / int(med["rn"]["frames"])
    def share(w):
        f = [t for t in shot if start["rn"] + w <= t < start["rn"] + w + 2]
        return sum(round(t, 3) in seen for t in f) / len(f)
    w = min(range(0, int(min(float(med[k]["seconds_to_message_1"]) for k in apps)) - 1, 2), key=lambda w: abs(share(w) - whole))
    print(f"scroll: seconds {w} to {w + 2}, where React Native has readable messages on {100 * share(w):.0f}% of its frames ({100 * whole:.0f}% over the pass)")
    spans = {k: (start[k] + w, start[k] + w + 2) for k in apps}
    what = f"Robot scroll, each app's median pass of {len(scrolls) // 3}, {w} to {w + 2} s after the list first moves"
    side_by_side([(what + "\nreal speed", spans, 1), (what + "\n4 times slower", spans, 4)], "scroll")

jumps(); launch(); scroll()
