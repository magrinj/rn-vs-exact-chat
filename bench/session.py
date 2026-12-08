#!/usr/bin/env python3
"""session.py runs/<session> [launches] [scrolls]   Reads what `session.sh film` recorded.

The session is one film (screen.mov), one line per frame (screen.csv) and a log of every action (session.log), all
three on the same clock. This cuts the film from the log.

launches: for every tap on an icon,
  finger      first frame that differs from the still home screen after the press: the icon darkens under the finger
  transition  first frame of iOS's launch transition (the icon has been released; the tap lasts about 0.11 s)
  visible     first frame whose transcript band has 50 % of the detail of the settled screen: messages are on screen,
              possibly still fading in
  complete    first frame with 90 % of it: the screen as it settles
  at_30, at_70, at_95   the same at 30, 70 and 95 %
  Detail = mean |frame - 9x9 box blur| over the transcript band (y 20-80 %), measured against the frame REF seconds
  after the transition starts. Frames come at up to 60/s, so each time is good to about +-17 ms.
scrolls: track.py on the part of the film between the start and the end of each robot stream.

Writes launches.csv and scrolls.csv and one track file per scroll next to the film, and prints what it wrote."""
import bisect, csv, json, os, re, subprocess, sys
import numpy as np
import track

REF, W, H = 0.9, 295, 639
d = sys.argv[1].rstrip("/")
todo = sys.argv[2:] or ["launches", "scrolls"]
mov = f"{d}/screen.mov"
rows = [(float(r["t"]), float(r["green"]), float(r["diff"])) for r in csv.DictReader(open(f"{d}/screen.csv")) if r["diff"]]
clock = [r[0] for r in rows]
zero = clock[0]  # the film's time 0 on the recording's clock
pts = track.times(mov)

# the log: taps and scrolls, each given the app that was really running when it was killed
taps, scrolls = [], []
for line in open(f"{d}/session.log"):
    if m := re.search(r" tap (\w+) round=(\d+) down=(\S+) up=(\S+)", line):
        taps.append({"tapped": m[1], "round": int(m[2]), "down": float(m[3]), "up": float(m[4]), "app": None, "scroll": False})
    elif m := re.search(r"^(\S+) scroll (\w+) round=(\d+) start", line):
        taps[-1]["scroll"] = True
        scrolls.append({"app": m[2], "round": int(m[3]), "from": float(m[1])})
    elif m := re.search(r"^(\S+) scroll \w+ round=\d+ end (.*)", line):
        scrolls[-1].update(to=float(m[1]), robot=m[2].strip())
    elif m := re.search(r" killed (.*)", line):
        taps[-1]["app"] = m[1].strip()
bad = [t for t in taps if t["app"] != t["tapped"]]
for t in bad: print(f"round {t['round']}: tapped {t['tapped']}, was running: {t['app']}  (left out)")
taps = [t for t in taps if t not in bad]

def grey(a, b):
    """the film's frames between a and b (seconds of the film), small and grey, with their times"""
    ts = [t for t in pts if a <= t <= b]
    raw = subprocess.run(["ffmpeg", "-v", "quiet", "-ss", f"{ts[0] - 0.001:.4f}", "-i", mov, "-frames:v", str(len(ts)), "-vf",
                          f"scale={W}:{H}", "-fps_mode", "passthrough", "-f", "rawvideo", "-pix_fmt", "gray", "-"], capture_output=True).stdout
    f = np.frombuffer(raw, np.uint8).reshape(-1, H, W).astype(np.float32)
    assert len(f) == len(ts), (len(f), len(ts))
    # these must be the frames the csv describes: their change from one to the next follows the csv's own figure
    mine = [float(np.abs(f[k] - f[k - 1]).mean()) for k in range(1, len(f))]
    theirs = [rows[bisect.bisect_left(clock, t + zero - 0.002)][2] for t in ts[1:]]
    assert np.std(mine) == 0 or np.corrcoef(mine, theirs)[0, 1] > 0.9, f"film and csv do not line up at {a:.1f} s"
    return ts, f

def detail(f):
    band = f[int(H * 0.2):int(H * 0.8)]
    k = 9
    c = np.cumsum(np.cumsum(np.pad(band, ((k // 2 + 1, k // 2), (k // 2 + 1, k // 2)), mode="edge"), 0), 1)
    blur = (c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k]) / (k * k)
    return float(np.abs(band - blur).mean())

def launch(t):
    """times of one launch, in ms after the frame where the icon darkens"""
    i = bisect.bisect_left(clock, t["down"])
    finger = next((k for k in range(i, i + 40) if rows[k][2] >= 0.5), None)
    if finger is None: return None
    # the transition: the whole screen starts to change (the icon's own darkening and release change it by about 1)
    trans = next((k for k in range(finger + 1, finger + 60) if rows[k][2] >= 2), None)
    if trans is None: return None
    t0 = rows[trans][0] - zero
    ts, f = grey(t0 - 0.06, t0 + REF + 0.05)
    e = [detail(x) for x in f]
    ref = e[-1]
    after = [k for k, x in enumerate(ts) if x > t0 + 0.001]
    # the home screen has detail of its own: start looking once the transition has blurred it away
    k0 = next((k for k in after if e[k] < 0.25 * ref), None)
    note = ""
    if k0 is None:  # never a frame without detail: the messages are in the transition from its first frames
        k0, note = after[0], "no frame without detail"
    iv = next((k for k in range(k0, len(e)) if e[k] >= 0.5 * ref), None)
    ic = next((k for k in range(k0, len(e)) if e[k] >= 0.9 * ref), None)
    f0 = rows[finger][0] - zero
    ms = lambda x: None if x is None else round((x - f0) * 1000)
    return {"app": t["app"], "round": t["round"], "kind": "first since reboot" if t["round"] == 0 else "warm",
            "at": round(f0, 3), "press_to_finger": round((rows[finger][0] - t["down"]) * 1000),
            "transition": ms(t0), "visible": ms(ts[iv]) if iv is not None else None, "complete": ms(ts[ic]) if ic is not None else None,
            # the same reading at other shares of the settled detail, to show how much the answer depends on the line drawn
            **{f"at_{round(100 * x)}": ms(next((ts[k] for k in range(k0, len(e)) if e[k] >= x * ref), None)) for x in (0.3, 0.7, 0.95)},
            "settled_detail": round(ref, 1), "lowest_detail": round(min(e[k] for k in after) / ref, 2),
            # time without any frame just before the one that shows the messages: they may have come that much earlier
            "gap_before_visible": round((ts[iv] - ts[iv - 1]) * 1000) if iv else None, "note": note}

def table(name, items):
    with open(f"{d}/{name}.csv", "w") as w:
        out = csv.DictWriter(w, list(items[0])); out.writeheader(); out.writerows(items)
    for r in items: print("  " + "  ".join(f"{k}={v}" for k, v in r.items() if v != ""))

if "launches" in todo:
    res = [r for t in taps if (r := launch(t))]
    print(f"{len(res)} launches of {len(taps)} taps")
    table("launches", res)

if "scrolls" in todo:
    res = []
    for s in scrolls:
        name = f"{d}/scroll-{s['app']}-{s['round']}"
        if os.path.exists(name + ".frames.json"):
            frames = json.load(open(name + ".frames.json"))
        else:
            grey(s["from"] - zero - 0.5, s["from"] - zero + 1.5)  # checks that this part of the film lines up with the csv
            frames = track.read(mov, 1, (s["from"] - zero - 1.5, s["to"] - zero + 2.5))
            json.dump(frames, open(name + ".frames.json", "w"))
        found, summary = track.follow(frames)
        with open(name + ".track.csv", "w") as w:
            w.write("t,lines,id_min,id_max,id_mid\n")
            for r in found: w.write(",".join(str(x) for x in r) + "\n")
        get = lambda pattern: (m := re.search(pattern, summary)) and m[1]
        res.append({"app": s["app"], "round": s["round"], "seconds_to_message_1": get(r"\(([\d.]+) s after the start\)"),
                    "readable_frames": get(r"scroll: (\d+) of"), "frames": get(r"of (\d+) \("),
                    "gone_by_between_readable_%": get(r"between them: (\d+)%"), "stops": get(r"stops: (\d+) for"),
                    "seconds_stopped": get(r"stops: \d+ for ([\d.]+) s"), "jumps": get(r"jumps: (.*)$"),
                    "robot": s["robot"], "track": summary})
        print(f"  {s['app']} round {s['round']}: {summary}", flush=True)
    table("scrolls", res)
