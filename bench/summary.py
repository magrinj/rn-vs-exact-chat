#!/usr/bin/env python3
"""summary.py <folder>   The session as Markdown tables, from the files the session wrote: the output of the launch
metric and of the rest runs (metric.log and idle.log, or their published copies metric-log.txt and idle-log.txt),
launches.csv and scrolls.csv (session.py). First the medians, then every run."""
import csv, io, os, re, statistics as st, sys

d = sys.argv[1].rstrip("/")
APPS = {"rn": "React Native", "exact": "Exact", "nitro": "Nitro UI"}
MESSAGES = 10000
med = lambda v: f"{st.median(v):.0f}" if v else "—"
rng = lambda v: f"{min(v):.0f}–{max(v):.0f}" if v else "—"
def rows(name):
    p = f"{d}/{name}.csv"
    return list(csv.DictReader(open(p))) if os.path.exists(p) else []
def text(name):
    for p in (f"{d}/{name}.log", f"{d}/{name}-log.txt"):
        if os.path.exists(p): return open(p).read()
    return ""

detail, out = io.StringIO(), sys.stdout
sys.stdout = detail   # every run is written first, the medians are printed above it

# Apple's launch metric: "== launch metric rn round 1" then the line xcodebuild prints with the ten values, in seconds
series, app = {}, None
for line in text("metric").splitlines():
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
warm = lambda a, k: [int(r[k]) for r in L if r["app"] == a and r["round"] != "0" and r[k]]
first = lambda a, k: [int(r[k]) for r in L if r["app"] == a and r["round"] == "0" and r[k]]
if L:
    print("\n## Launch from a tap on the icon (one film, ms after the frame where the icon darkens under the finger)\n")
    print("\"50 %\" and \"90 %\" are the first frames whose transcript has that share of the detail of the settled screen.\n")
    print("| App | Launch | Transition starts | 50 % of the settled detail | 90 % |\n|---|---|---|---|---|")
    for a, name in APPS.items():
        for r in L:
            if r["app"] == a and r["round"] == "0":
                print(f"| {name} | first since the reboot | {r['transition']} | {r['visible']} | {r['complete']} |")
    for a, name in APPS.items():
        for k, label in (("transition", "transition starts"), ("visible", "50 %"), ("complete", "90 %")):
            v = warm(a, k)
            print(f"| {name} | warm, {label} | {v} | median {med(v)} | {rng(v)} |")
    if "at_30" in L[0]:
        print("\nMedian of the warm launches for other shares of the settled detail. React Native's messages appear in one step;\n"
              "Exact's and Nitro UI's are in the window from the start and follow the fade of iOS's opening animation,\n"
              "so their times are those of that animation, and the order of the apps depends on the share asked for:\n")
        print("| Share of the settled detail | React Native | Exact | Nitro UI |\n|---|---|---|---|")
        for k, label in (("at_30", "30 %"), ("visible", "50 %"), ("at_70", "70 %"), ("complete", "90 %"), ("at_95", "95 %")):
            print(f"| {label} | {' | '.join(med(warm(a, k)) + ' ms' for a in APPS)} |")
        print("\nDetail of the settled screen (mean difference between the picture and its blur, on a 0 to 255 scale): "
              + ", ".join(f"{name} {st.median(float(r['settled_detail']) for r in L if r['app'] == a):.1f}" for a, name in APPS.items())
              + ". During the transition the detail falls to "
              + f"{min(float(r['lowest_detail']) for r in L):.2f} to {max(float(r['lowest_detail']) for r in L):.2f} of it; the reading starts once it is under 0.25.")
    gaps = [int(r["gap_before_visible"]) for r in L if r["gap_before_visible"]]
    print(f"\nLongest time without a frame just before the 50 % frame: {max(gaps)} ms.")

idle = re.findall(r"idle-(\w+)-(\d)\.trace .*?: CPU ([\d.]+) % .*?memory (\d+) MB @10s, (\d+) MB @35s, (\d+) MB", text("idle"))
if idle:
    print("\n## At rest, 65 s at the newest message, one incoming message per second (Instruments, Activity Monitor)\n")
    print("| App | CPU (% of one core), one value per run | Memory at 10 s (MB) | Memory at 35 s | Memory at the end |\n|---|---|---|---|---|")
    for a, name in APPS.items():
        v = [x for x in idle if x[0] == a]
        print(f"| {name} | {[float(x[2]) for x in v]} | {[int(x[3]) for x in v]} | {[int(x[4]) for x in v]} | {[int(x[5]) for x in v]} |")

S = rows("scrolls")
readable = lambda r: round(100 * int(r["readable_frames"]) / int(r["frames"]))
if S:
    print("\n## Robot scroll to message 1 (one film; round 0 is the launch that follows the reboot)\n")
    print("| App | Round | Seconds to message 1 | Stops | Frames with readable messages | Conversation gone by between readable frames | Jumps |\n|---|---|---|---|---|---|---|")
    for a, name in APPS.items():
        for r in S:
            if r["app"] != a: continue
            jumps = ", ".join(f"{int(n):,} messages ({round(100 * int(n) / MESSAGES)}% of the conversation) at {float(t):.1f} s of the film"
                              for t, n in re.findall(r"\(([\d.]+), (\d+)\)", r["jumps"])) or "none"
            stops = f"{r['stops']}, {r['seconds_stopped']} s in all" if r.get("stops") not in (None, "", "0") else "none"
            print(f"| {name} | {r['round']} | {r['seconds_to_message_1'] or 'not reached'} | {stops} | {r['readable_frames']} of {r['frames']} ({readable(r)}%) | {r['gone_by_between_readable_%']}% | {jumps} |")

sys.stdout = out
cell = lambda v, unit, digits=0: "—" if not v else (f"{st.median(v):.{digits}f} {unit}".strip() + (f" ({min(v):.{digits}f}–{max(v):.{digits}f})" if len(v) > 1 and min(v) != max(v) else "")).replace(" %", "%")
count = lambda per_app: "—" if not any(per_app) else str(per_app[0]) if len(set(per_app)) == 1 else ", ".join(map(str, per_app))
def row(label, values, unit, digits=0):
    """values: one list of numbers per app"""
    print(f"| {label} | {' | '.join(cell(v, unit, digits) for v in values)} | {count([len(v) for v in values])} |")
print("## Medians (lowest and highest run in brackets)\n\n| Measure | React Native | Exact | Nitro UI | Runs per app |\n|---|---|---|---|---|")
row("Warm launch, first frame", [[x for one in series.get(a, []) for x in one] for a in APPS], "ms")
row("Launch from a tap on the icon, 50 % of the settled detail", [warm(a, "visible") for a in APPS], "ms")
row("Launch from a tap on the icon, 90 % of the settled detail", [warm(a, "complete") for a in APPS], "ms")
row("First launch after the reboot, 50 % of the settled detail", [first(a, "visible") for a in APPS], "ms")
row("CPU at rest", [[float(x[2]) for x in idle if x[0] == a] for a in APPS], "%", 1)
row("Memory at rest, at the end of the run", [[int(x[5]) for x in idle if x[0] == a] for a in APPS], "MB")
sc = lambda a, k: [float(r[k]) for r in S if r["app"] == a and r.get(k)]
row("Robot scroll, time to message 1", [sc(a, "seconds_to_message_1") for a in APPS], "s", 1)
row("Robot scroll, stops per pass", [sc(a, "stops") for a in APPS], "")
row("Robot scroll, time stopped per pass", [sc(a, "seconds_stopped") for a in APPS], "s", 1)
row("Robot scroll, frames with readable messages", [[readable(r) for r in S if r["app"] == a] for a in APPS], "%")
row("Robot scroll, conversation gone by between readable frames", [sc(a, "gone_by_between_readable_%") for a in APPS], "%")
passes = [[r for r in S if r["app"] == a] for a in APPS]
jumps = " | ".join(f"{sum(r['jumps'] != 'none' for r in one)} of {len(one)}" if one else "—" for one in passes)
print(f"| Robot scroll, passes with a jump | {jumps} | {count([len(one) for one in passes])} |")
print()
print(detail.getvalue(), end="")
