#!/usr/bin/env python3
"""incoming.py <recording>.frames1.json [count]
Checks the incoming messages of an app left alone after launch: the k-th one must carry the text of the k-th text
message written by "them" in data/messages.json. Prints when each expected text is first seen on screen."""
import json, sys, os
import track

n = int(sys.argv[2]) if len(sys.argv) > 2 else 20
expected = [track.norm(m["text"].replace("\n", " ")) for m in track.MSGS if m["author"] == "them" and m["type"] == "text"][:n]
frames = json.load(open(sys.argv[1]))
seen = {}
for t, lines in frames:
    lines = [track.norm(x) for x in lines]
    # only what sits under today's separator counts: the same sentences also appear in the history above it
    if "Aujourd'hui" not in lines: continue
    below = lines[lines.index("Aujourd'hui") + 1:]
    for k, text in enumerate(expected):
        if k not in seen and any(len(l) >= 6 and (text.startswith(l) or l.startswith(text)) for l in below):
            seen[k] = t
got = [seen.get(k) for k in range(n)]
last = max((k for k in range(n) if got[k] is not None), default=-1)
order = all(got[k] is not None and (k == 0 or got[k] >= got[k - 1]) for k in range(last + 1))
print(f"{os.path.basename(sys.argv[1])}: incoming messages 0..{last} seen, in file order: {'yes' if order else 'NO'}")
print("  first seen (s):", [None if g is None else round(g, 1) for g in got[:last + 2]])
print("  texts:", expected[:4])
