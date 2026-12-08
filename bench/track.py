#!/usr/bin/env python3
"""track.py <recording.mov> [--step N]   ->   <recording>.track.csv and a summary line

Follows a scroll recording frame by frame: which messages each frame shows, when message 1 is reached, and whether
the list ever jumps over messages between two frames. Works on any of the three apps: a frame is identified by the
texts it shows AND their clock times, matched against data/messages.json (texts alone repeat too often).

Needs ffmpeg and ./ocr (swiftc -O ocr.swift -o ocr). --step N reads one frame in N (default 1, every frame)."""
import json, re, sys, os, subprocess, statistics as st, tempfile, glob

HERE = os.path.dirname(os.path.abspath(__file__))
MSGS = json.load(open(os.path.join(HERE, "..", "data", "messages.json")))
TIME = re.compile(r"\b([0-2]\d:[0-5]\d)\b")
DAY = re.compile(r"^(lun|mar|mer|jeu|ven|sam|dim)\. \d{1,2} \S+( \d{4})?$")

def norm(s):
    s = s.replace("’", "'").replace("…", "...")
    s = "".join(c for c in s if ord(c) < 0x2000 or c in "œŒ€")  # drops emoji, which text recognition rarely reads
    return re.sub(r"\s+", " ", s).strip()

CLOCK = {m["id"]: m["timestamp"][11:16] for m in MSGS}
TEXTS = {}
for m in MSGS:
    if m.get("text"):
        TEXTS.setdefault(norm(m["text"].replace("\n", " ")), []).append(m["id"])
TEXTS = list(TEXTS.items())
_cache = {}
def ids_showing(line):
    if line not in _cache:
        _cache[line] = [i for t, ids in TEXTS if line in t for i in ids]
    return _cache[line]

def identify(lines):
    """(messages matched, lowest id, highest id, middle id) of the densest run of matched messages, or None"""
    lines = [norm(x) for x in lines]
    clock = {c for s in lines for c in TIME.findall(s)}
    cand = []
    for s in lines:
        s = TIME.sub("", s).strip(" /|·")
        if len(s) < 8 or DAY.match(s): continue
        cand += [(i, s) for i in ids_showing(s) if not clock or CLOCK[i] in clock]
    if not cand: return None
    best = max({i for i, _ in cand}, key=lambda a: len({s for i, s in cand if abs(i - a) <= 15}))
    run = [(i, s) for i, s in cand if abs(i - best) <= 15]
    if len({s for _, s in run}) < 2: return None
    ids = sorted({i for i, _ in run})
    return len({s for _, s in run}), ids[0], ids[-1], int(st.median(ids))

def times(mov):
    """the time of every frame of the film, in display order"""
    return sorted(float(x) for x in subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries",
                  "packet=pts_time", "-of", "csv=p=0", mov], capture_output=True, text=True).stdout.replace(",", "").split())

def read(mov, step, span=None):
    """[(time, [recognized lines])] for one frame in `step`, text area only; span = (from, to) keeps that part of the film"""
    ts, seek = times(mov), []
    if span:
        ts = [t for t in ts if span[0] <= t <= span[1]]
        seek = ["-ss", f"{ts[0] - 0.001:.4f}"]  # ffmpeg then starts on the first frame at or after that time
    ts = ts[::step]
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(["ffmpeg", "-v", "error", *seek, "-i", mov, "-vf", f"select='not(mod(n,{step}))',crop=iw:ih*0.78:0:ih*0.12",
                        "-fps_mode", "passthrough", "-frames:v", str(len(ts)), "-q:v", "3", "-start_number", "0", f"{d}/%06d.jpg"], check=True)
        files = sorted(glob.glob(f"{d}/*.jpg"))
        out = subprocess.run(f"printf '%s\\n' {d}/*.jpg | xargs -P 8 -n 20 {HERE}/ocr", shell=True, capture_output=True, text=True).stdout
    assert len(files) == len(ts), (len(files), len(ts))
    seen = {}
    for l in out.splitlines():
        o = json.loads(l)
        seen[int(os.path.basename(o["f"])[:-4])] = [x[0] for x in o["l"]]
    return [(ts[k], seen.get(k, [])) for k in range(len(files))]

def follow(frames):
    """rows (t, n, lo, hi, mid) for identified frames, and the summary"""
    rows = [(t, *r) for t, lines in frames if (r := identify(lines))]
    order = {t: k for k, (t, _) in enumerate(frames)}  # place of each frame in the recording
    readable = {r[0] for r in rows}
    # A misread lands far away for a few frames (the same still picture is misread the same way each time) and the
    # list is back where it was right after. A real jump stays where it landed. Drop the misreads.
    k = 1
    while k < len(rows) - 1:
        for run in range(1, 9):
            if k + run >= len(rows): break
            before, after = rows[k - 1][4], rows[k + run][4]
            # scrolling up only goes towards older messages: a frame that is not between its two neighbours is a misread
            island = all(not (after - 150 <= rows[j][4] <= before + 150) for j in range(k, k + run))
            if island and -20 <= before - after < 400:
                del rows[k:k + run]; k -= 1; break
        k += 1
    if len(rows) < 3: return rows, "no messages identified"
    # the recording may open on whatever the app showed before the test relaunched it: the scroll starts after the
    # last frame that still shows the newest messages
    newest = max(r[4] for r in rows)
    k0 = max(k for k, r in enumerate(rows) if r[4] >= newest - 5)
    rows = rows[k0:]
    start = next((t for t, n, lo, hi, mid in rows if mid < newest - 5), None)
    top = next((t for t, n, lo, hi, mid in rows if lo <= 1), None)
    oldest = min(r[2] for r in rows)
    if top is not None: rows = [r for r in rows if r[0] <= top]
    # in a row: no unreadable frame was captured between the two
    in_a_row = lambda a, b: all(frames[k][0] in readable for k in range(order[a[0]] + 1, order[b[0]]))
    steps = [(b[0], a[4] - b[4], in_a_row(a, b)) for a, b in zip(rows, rows[1:])]
    # Two different things can hide messages:
    # - a jump: two frames in a row, both readable, far apart in the conversation (the list was moved, not scrolled);
    # - unreadable frames: the list is blank or half drawn while the scroll goes on.
    jumps = []
    for k, (t, d, consecutive) in enumerate(steps):
        if consecutive and d > 150:
            near = [abs(x[1]) for x in steps[max(0, k - 3):k] + steps[k + 1:k + 4] if x[2]] or [0]
            if d > 4 * max(st.median(near), 1): jumps.append((round(t, 3), d))
    s = f"start {start:.2f} s, " if start is not None else "list never moved, "
    s += f"message 1 at {top:.2f} s ({top - start:.1f} s after the start)" if top is not None and start is not None else f"message 1 not reached, oldest message shown: {oldest}"
    if start is not None:
        end = top if top is not None else rows[-1][0]
        shot = [t for t, _ in frames if start <= t <= end]
        seen = [r for r in rows if start <= r[0] <= end]
        s += f"; frames with readable messages during the scroll: {len(seen)} of {len(shot)} ({100 * len(seen) // max(len(shot), 1)}%)"
        # how much of the conversation went by between two readable frames that have unreadable frames between them
        hidden = sum(d for _, d, consecutive in steps if not consecutive) / max(sum(d for _, d, _ in steps), 1)
        s += f"; conversation gone by between them: {100 * hidden:.0f}%"
        # Stops: the list hardly advances for a while although the gestures go on (under 150 messages per second
        # for 0.4 s or more). The first second, where the list picks up speed, is left out.
        r, i, stops = [x for x in rows if x[0] >= start + 1], 0, []
        while i < len(r) - 1:
            j, last = i + 1, None
            while j < len(r) and r[i][4] - r[j][4] < 150 * (r[j][0] - r[i][0]):
                if r[j][0] - r[i][0] >= 0.4: last = j
                j += 1
            if last: stops.append(r[last][0] - r[i][0]); i = last
            else: i += 1
        s += f"; stops: {len(stops)} for {sum(stops):.1f} s"
    s += f"; jumps: {jumps or 'none'}"
    return rows, s

if __name__ == "__main__":
    mov = sys.argv[1]
    step = int(sys.argv[sys.argv.index("--step") + 1]) if "--step" in sys.argv else 1
    cache = os.path.splitext(mov)[0] + f".frames{step}.json"
    if os.path.exists(cache) and os.path.getmtime(cache) >= os.path.getmtime(mov):
        frames = json.load(open(cache))
    else:
        frames = read(mov, step)
        json.dump(frames, open(cache, "w"))
    rows, summary = follow(frames)
    with open(os.path.splitext(mov)[0] + ".track.csv", "w") as w:
        w.write("t,lines,id_min,id_max,id_mid\n")
        for r in rows: w.write(",".join(str(x) for x in r) + "\n")
    print(f"{os.path.basename(mov)}: {len(rows)} frames identified; {summary}")
