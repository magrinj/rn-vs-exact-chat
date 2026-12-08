#!/usr/bin/env python3
"""summary.py runs/<session>   The session as Markdown tables, from the files the session wrote: metric.log and
idle.log (session.sh rest), launches.csv and scrolls.csv (session.py). First the medians, then every run."""
import csv, io, os, re, statistics as st, sys

d = sys.argv[1].rstrip("/")
APPS = {"rn": "React Native", "exact": "Exact", "nitro": "Nitro UI"}
med = lambda v: f"{st.median(v):.0f}" if v else "—"
rng = lambda v: f"{min(v):.0f}–{max(v):.0f}" if v else "—"
def rows(name):
    p = f"{d}/{name}.csv"
    return list(csv.DictReader(open(p))) if os.path.exists(p) else []
def text(name):
    p = f"{d}/{name}"
    return open(p).read() if os.path.exists(p) else ""

detail, out = io.StringIO(), sys.stdout
sys.stdout = detail   # every run is written first, the medians are printed above it

# Apple's launch metric: "== launch metric rn round 1" then the line xcodebuild prints with the ten values, in seconds
series, app = {}, None
for line in text("metric.log").splitlines():
    if m := re.match(r"== launch metric (\w+) round (\d)", line): app = m[1]
    elif (m := re.search(r"values: \[([^\]]+)\]", line)) and app:
        series.setdefault(app, []).append([round(float(x) * 1000) for x in m[1].split(",")])
if series:
    print("## Warm launch, first frame (`XCTApplicationLaunchMetric`, ms)\n\n| App | Series 1 | Series 2 | Median | Range |\n|---|---|---|---|---|")
    for a, name in APPS.items():
        s = series.get(a, [])
        v = [x for one in s for x in one]
        print(f"| {name} | {' | '.join(str(one) for one in s)} | {med(v)} | {rng(v)} |")

L = rows("launches")
if L:
    num = lambda r, k: int(r[k]) if r[k] else None
    print("\n## Launch from a tap on the icon (one film, ms after the frame where the icon darkens under the finger)\n")
    print("| App | Launch | Transition starts | Messages visible | Screen complete |\n|---|---|---|---|---|")
    for a, name in APPS.items():
        for r in L:
            if r["app"] == a and r["round"] == "0":
                print(f"| {name} | first since the reboot | {r['transition']} | {r['visible']} | {r['complete']} |")
    for a, name in APPS.items():
        w = [r for r in L if r["app"] == a and r["round"] != "0"]
        for k in ("transition", "visible", "complete"):
            v = [num(r, k) for r in w if r[k]]
            label = {"transition": "transition starts", "visible": "messages visible", "complete": "screen complete"}[k]
            print(f"| {name} | warm, {label} | {v} | median {med(v)} | {rng(v)} |")
    print("\nSame launches, counted from the first frame of the transition (the time zero of the 4 December session):\n")
    print("| App | Measure | Median | Range |\n|---|---|---|---|")
    for a, name in APPS.items():
        w = [r for r in L if r["app"] == a and r["round"] != "0"]
        for k, label in (("visible", "messages visible"), ("complete", "screen complete")):
            v = [num(r, k) - num(r, "transition") for r in w if r[k]]
            print(f"| {name} | {label} | {med(v)} | {rng(v)} |")
    gaps = [num(r, "gap_before_visible") for r in L if r["gap_before_visible"]]
    print(f"\nLongest time without a frame just before the one that shows the messages: {max(gaps)} ms.")

idle = re.findall(r"idle-(\w+)-(\d)\.trace .*?: CPU ([\d.]+) % .*?memory (\d+) MB @10s, (\d+) MB @35s, (\d+) MB", text("idle.log"))
if idle:
    print("\n## At rest, 65 s at the newest message, one incoming message per second (Instruments, Activity Monitor)\n")
    print("| App | CPU (%), one value per run | Memory at 10 s (MB) | Memory at 35 s | Memory at the end |\n|---|---|---|---|---|")
    for a, name in APPS.items():
        v = [x for x in idle if x[0] == a]
        print(f"| {name} | {[float(x[2]) for x in v]} | {[int(x[3]) for x in v]} | {[int(x[4]) for x in v]} | {[int(x[5]) for x in v]} |")

S = rows("scrolls")
if S:
    print("\n## Robot scroll to message 1 (one film; round 0 is the launch that follows the reboot)\n")
    print("| App | Round | Seconds to message 1 | Frames with readable messages | Conversation gone by between readable frames | Jumps |\n|---|---|---|---|---|---|")
    for a, name in APPS.items():
        for r in S:
            if r["app"] != a: continue
            share = f"{100 * int(r['readable_frames']) // int(r['frames'])}%" if r["frames"] else "—"
            jumps = ", ".join(f"{int(n):,} messages at {float(t):.1f} s of the film" for t, n in re.findall(r"\(([\d.]+), (\d+)\)", r["jumps"])) or "none"
            print(f"| {name} | {r['round']} | {r['seconds_to_message_1'] or 'not reached'} | {r['readable_frames']} of {r['frames']} ({share}) | {r['gone_by_between_readable_%']}% | {jumps} |")

sys.stdout = out
cell = lambda v, unit, digits=0: "—" if not v else (f"{st.median(v):.{digits}f} {unit}" + (f" ({min(v):.{digits}f}–{max(v):.{digits}f})" if len(v) > 1 and min(v) != max(v) else "")).replace(" %", "%")
count = lambda per_app: "—" if not any(per_app) else str(per_app[0]) if len(set(per_app)) == 1 else ", ".join(map(str, per_app))
def row(label, values, unit, digits=0):
    """values: one list of numbers per app"""
    print(f"| {label} | {' | '.join(cell(v, unit, digits) for v in values)} | {count([len(v) for v in values])} |")
print("## Medians (lowest and highest run in brackets)\n\n| Measure | React Native | Exact | Nitro UI | Runs per app |\n|---|---|---|---|---|")
row("Warm launch, first frame", [[x for one in series.get(a, []) for x in one] for a in APPS], "ms")
warm = lambda a, k: [int(r[k]) for r in L if r["app"] == a and r["round"] != "0" and r[k]]
first = lambda a, k: [int(r[k]) for r in L if r["app"] == a and r["round"] == "0" and r[k]]
row("Launch from a tap on the icon, messages visible", [warm(a, "visible") for a in APPS], "ms")
row("Launch from a tap on the icon, screen complete", [warm(a, "complete") for a in APPS], "ms")
row("First launch after the reboot, messages visible", [first(a, "visible") for a in APPS], "ms")
row("First launch after the reboot, screen complete", [first(a, "complete") for a in APPS], "ms")
row("CPU at rest", [[float(x[2]) for x in idle if x[0] == a] for a in APPS], "%", 1)
row("Memory at rest, at the end of the run", [[int(x[5]) for x in idle if x[0] == a] for a in APPS], "MB")
sc = lambda a, k: [float(r[k]) for r in S if r["app"] == a and r[k]]
row("Robot scroll, time to message 1", [sc(a, "seconds_to_message_1") for a in APPS], "s", 1)
row("Robot scroll, frames with readable messages", [[100 * int(r["readable_frames"]) // int(r["frames"]) for r in S if r["app"] == a] for a in APPS], "%")
row("Robot scroll, conversation gone by between readable frames", [sc(a, "gone_by_between_readable_%") for a in APPS], "%")
passes = [[r for r in S if r["app"] == a] for a in APPS]
jumps = " | ".join(f"{sum(r['jumps'] != 'none' for r in one)} of {len(one)}" if one else "—" for one in passes)
print(f"| Robot scroll, passes with a jump | {jumps} | {count([len(one) for one in passes])} |")
print()
print(detail.getvalue(), end="")
