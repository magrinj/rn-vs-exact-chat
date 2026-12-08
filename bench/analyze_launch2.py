#!/usr/bin/env python3
"""Launch timings by content, from a screenrec .mov + .csv pair (testLaunchForVideo).

t0 = first frame that leaves the still home screen (iOS starts the launch transition).
Content = edge energy of the transcript band (y 20-80 %): mean |frame - 9x9 box blur|. Text and bubble edges
have it; the blurred home screen, a blank launch screen and a header-only frame have almost none. It does not
care where the edges are, so it counts messages shown while iOS still zooms and fades the window in.
Relative to the settled frame (t0 + REF s, before the first live message arrives):
  visible   first frame >= 50 %: messages on screen (possibly still fading in)
  complete  first frame >= 90 %: the screen as it settles
Frames come at up to 60/s from the capture, so each time is good to about +-17 ms.
Usage: analyze_launch2.py runs/name   (reads runs/name.csv and runs/name.mov)
"""
import bisect, csv, statistics, subprocess, sys
import numpy as np

REF, W, H = 0.9, 295, 639
base = sys.argv[1]
rows = [(float(r["t"]), float(r["green"]), float(r["diff"])) for r in csv.DictReader(open(base + ".csv"))]
start = rows[0][0]

def launches():
    out, i = [], 0
    while i < len(rows):
        j = i
        while j < len(rows) and rows[j][2] < 2 and rows[j][1] < 0.003:
            j += 1
        if j >= len(rows):
            break
        # the app's green bubbles follow within 2 s: a launch of the app, not the test runner leaving the screen
        if j > i and rows[j - 1][0] - rows[i][0] >= 1.5 and any(r[1] >= 0.05 for r in rows[j:j + 240] if r[0] - rows[j][0] < 2):
            out.append(rows[j][0] - start)
            while j < len(rows) and rows[j][0] - start < out[-1] + 3:
                j += 1
        i = j + 1
    return out

# Every frame of the film with its own time. The recorder writes a csv line for each captured frame, but the film
# misses the few frames its encoder was not ready for, so frames and lines are paired by time, never by position.
pts = sorted(float(x) for x in subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "packet=pts_time",
                                               "-of", "csv=p=0", base + ".mov"], capture_output=True, text=True).stdout.split())
csv_t = [r[0] - start for r in rows]

def frames(a, b):
    """film frames number a to b, in display order"""
    raw = subprocess.run(["ffmpeg", "-v", "quiet", "-i", base + ".mov", "-vf", f"select='between(n\\,{a}\\,{b})',scale={W}:{H}",
                          "-vsync", "passthrough", "-f", "rawvideo", "-pix_fmt", "gray", "-"], capture_output=True).stdout
    return np.frombuffer(raw, np.uint8).reshape(-1, H, W).astype(np.float32)

def green_at(t):
    k = bisect.bisect_left(csv_t, t)
    return min((rows[j] for j in (k - 1, k) if 0 <= j < len(rows)), key=lambda r: abs(r[0] - start - t))[1]

def highpass(f):
    band = f[int(H * 0.2):int(H * 0.8)]
    k = 9
    c = np.cumsum(np.cumsum(np.pad(band, ((k // 2 + 1, k // 2), (k // 2 + 1, k // 2)), mode="edge"), 0), 1)
    blur = (c[k:, k:] - c[:-k, k:] - c[k:, :-k] + c[:-k, :-k]) / (k * k)
    return (band - blur).ravel()

res, at, early, blind = [], [], [], []
for t0 in launches():
    idx = [k for k, t in enumerate(pts) if t0 - 0.06 <= t <= t0 + REF + 0.05]
    seq = frames(idx[0], idx[-1])
    assert len(seq) == len(idx), (len(seq), len(idx))
    times = [pts[k] for k in idx]
    n = len(seq)
    e = [float(np.abs(highpass(f)).mean()) for f in seq]
    ref = e[-1]
    # skip the home screen's own edges before the transition blurs it
    k0 = next((i for i, (t, x) in enumerate(zip(times, e)) if t > t0 and x < 0.25 * ref), None)
    if k0 is None:  # never a frame without content: the app's messages are in the transition from its first frames
        k0 = next((i for i, t in enumerate(times) if t > t0 and green_at(t) >= 0.05), None)
        if k0 is None: continue
        early.append(len(res) + 1)
    iv = next((i for i in range(k0, n) if e[i] >= 0.5 * ref), None)
    ic = next((i for i in range(k0, n) if e[i] >= 0.9 * ref), None)
    res.append((round((times[iv] - t0) * 1000) if iv is not None else None, round((times[ic] - t0) * 1000) if ic is not None else None))
    # time without any captured frame just before the frame that shows the messages: the messages may have come that much earlier
    blind.append(round((times[iv] - times[iv - 1]) * 1000) if iv else None)
    at.append(round(t0, 1))

print(f"{base}: {len(res)} launches, at {at} s of the recording")
if early: print(f"  launches {early}: no frame without messages after the transition starts")
print(f"  no frame captured for (ms) before the frame where the messages are visible: {blind}")
for k, name in ((0, "visible"), (1, "complete")):
    v = [r[k] for r in res]
    ok = [x for x in v if x is not None]
    print(f"  {name:8s} ms: {v}" + (f"  median {statistics.median(ok):.0f}, sd {statistics.pstdev(ok):.0f}" if ok else ""))
