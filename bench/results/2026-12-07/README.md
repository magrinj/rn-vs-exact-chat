# Session of 7 December 2026: every run

iPhone 17 Pro, iOS 27.2.1 (24B156), Release builds, one session. Protocol: [`PROTOCOL.md`](../../../PROTOCOL.md).

| When | What |
|---|---|
| about 14:24 | the phone is restarted and unlocked |
| 14:39 to 14:52 | one film of the screen (12 min 38 s, 42,120 frames): round 0, then rounds 1 to 4 |
| 14:52 to 14:57 | Apple's launch metric, Device Hub closed |
| 14:58 to 15:08 | the apps at rest, five runs (see the protocol for why not nine) |

Files in this folder:

- `session-log.txt`: every action of the film, with the time of the clock the film uses (seconds since the Mac started).
- `screen.csv`: one line per frame of the film (time on that clock, share of green bubbles, share of white, change from the previous frame). The film's first frame is at 38955.9279.
- `launches.csv`: one line per launch, cut from the film by `bench/session.py`. Times are in ms after the frame where the icon darkens under the finger; `at` is that frame's time in the film, in seconds. `visible` and `complete` are the 50% and 90% frames of the protocol, `at_30`, `at_70` and `at_95` the same for other shares.
- `scrolls.csv` and `scroll-<app>-<round>.track.csv`: one line per robot scroll, and for each scroll the frames on which messages were identified (time in the film, lowest, highest and middle message shown).
- `metric-log.txt` and `idle-log.txt`: what the launch metric and the rest runs printed, with the paths of the Mac removed. `python3 bench/summary.py bench/results/2026-12-07` writes the tables below from the files of this folder.
- Three clips cut from the film by `bench/clips.py`, with nothing picked by eye:
  - `nitro-jumps.mp4`: the three jumps of Nitro UI's list, each at real speed, then 8 times slower.
  - `launch-side-by-side.mp4`: each app's median launch, lined up on the frame where the icon darkens, 8 times slower.
  - `scroll-side-by-side.mp4`: each app's median robot pass, lined up on the first movement of the list, 8 to 10 s into the scroll, at real speed and then 4 times slower. Those two seconds are the ones where React Native's share of readable frames (58%) is that of its whole pass.

The film itself (2.8 GB) is not in the repository.

Positions used in the Device Hub window (screen points of the Mac, window of 1695 × 1021 points at 9, 41): the robot drags at x 875 from y 344 to y 776; the icons are at 876, 298 (React Native), 796, 298 (Exact) and 716, 298 (Nitro UI).

<!-- tables: written by bench/summary.py -->
## Medians (lowest and highest run in brackets)

| Measure | React Native | Exact | Nitro UI | Runs per app |
|---|---|---|---|---|
| Warm launch, first frame | 119 ms (117–122) | 130 ms (127–140) | 145 ms (142–151) | 20 |
| Launch from a tap on the icon, 50 % of the settled detail | 317 ms (300–384) | 284 ms (266–334) | 284 ms (266–300) | 12 |
| Launch from a tap on the icon, 90 % of the settled detail | 334 ms (317–384) | 368 ms (350–417) | 384 ms (366–400) | 12 |
| First launch after the reboot, 50 % of the settled detail | 450 ms | 367 ms | 417 ms | 1 |
| CPU at rest | 2.7% | 3.9% (3.8–4.0) | 1.3% | 2, 2, 1 |
| Memory at rest, at the end of the run | 68 MB | 28 MB (27–28) | 61 MB | 2, 2, 1 |
| Robot scroll, time to message 1 | 17.1 s (14.0–21.5) | 13.1 s (12.8–20.0) | 11.1 s (6.6–12.6) | 5 |
| Robot scroll, stops per pass | 5 (2–9) | 1 (1–8) | 0 | 5 |
| Robot scroll, time stopped per pass | 5.4 s (2.0–9.0) | 1.1 s (0.9–8.1) | 0.0 s | 5 |
| Robot scroll, frames with readable messages | 58% (45–67) | 98% (97–98) | 98% (97–99) | 5 |
| Robot scroll, conversation gone by between readable frames | 84% (78–91) | 6% (4–6) | 2% (1–4) | 5 |
| Robot scroll, passes with a jump | 0 of 5 | 0 of 5 | 3 of 5 | 5 |

## Warm launch, first frame (`XCTApplicationLaunchMetric`, ms)

| App | Series 1 | Series 2 | Median | Range |
|---|---|---|---|---|
| React Native | [121, 120, 119, 119, 121, 119, 120, 118, 120, 119] | [122, 120, 120, 119, 118, 121, 117, 119, 119, 117] | 119 | 117–122 |
| Exact | [140, 131, 128, 128, 127, 130, 127, 128, 140, 130] | [140, 130, 134, 132, 129, 132, 135, 131, 128, 129] | 130 | 127–140 |
| Nitro UI | [151, 144, 142, 147, 147, 142, 143, 145, 142, 142] | [151, 145, 145, 145, 145, 146, 146, 143, 144, 146] | 145 | 142–151 |

## Launch from a tap on the icon (one film, ms after the frame where the icon darkens under the finger)

"50 %" and "90 %" are the first frames whose transcript has that share of the detail of the settled screen.

| App | Launch | Transition starts | 50 % of the settled detail | 90 % |
|---|---|---|---|---|
| React Native | first since the reboot | 167 | 450 | 500 |
| Exact | first since the reboot | 167 | 367 | 451 |
| Nitro UI | first since the reboot | 251 | 417 | 451 |
| React Native | warm, transition starts | [150, 167, 167, 150, 167, 167, 150, 167, 167, 167, 150, 167] | median 167 | 150–167 |
| React Native | warm, 50 % | [317, 366, 317, 317, 300, 317, 366, 384, 317, 317, 300, 318] | median 317 | 300–384 |
| React Native | warm, 90 % | [317, 383, 334, 317, 333, 334, 366, 384, 333, 334, 317, 334] | median 334 | 317–384 |
| Exact | warm, transition starts | [150, 150, 183, 167, 167, 167, 150, 167, 167, 150, 150, 167] | median 167 | 150–183 |
| Exact | warm, 50 % | [284, 266, 334, 301, 285, 300, 284, 283, 300, 283, 267, 300] | median 284 | 266–334 |
| Exact | warm, 90 % | [367, 350, 417, 384, 368, 383, 367, 366, 383, 366, 351, 383] | median 368 | 350–417 |
| Nitro UI | warm, transition starts | [167, 167, 167, 183, 150, 167, 167, 167, 167, 167, 150, 183] | median 167 | 150–183 |
| Nitro UI | warm, 50 % | [284, 283, 284, 300, 266, 283, 284, 284, 283, 284, 267, 283] | median 284 | 266–300 |
| Nitro UI | warm, 90 % | [384, 383, 384, 400, 366, 383, 384, 384, 383, 384, 367, 383] | median 384 | 366–400 |

Median of the warm launches for other shares of the settled detail. React Native's messages appear in one step;
Exact's and Nitro UI's are in the window from the start and follow the fade of iOS's opening animation,
so their times are those of that animation, and the order of the apps depends on the share asked for:

| Share of the settled detail | React Native | Exact | Nitro UI |
|---|---|---|---|
| 30 % | 317 ms | 250 ms | 250 ms |
| 50 % | 317 ms | 284 ms | 284 ms |
| 70 % | 317 ms | 318 ms | 317 ms |
| 90 % | 334 ms | 368 ms | 384 ms |
| 95 % | 350 ms | 384 ms | 400 ms |

Detail of the settled screen (mean difference between the picture and its blur, on a 0 to 255 scale): React Native 12.1, Exact 14.7, Nitro UI 15.3. During the transition the detail falls to 0.06 to 0.20 of it; the reading starts once it is under 0.25.

Longest time without a frame just before the 50 % frame: 17 ms.

## At rest, 65 s at the newest message, one incoming message per second (Instruments, Activity Monitor)

| App | CPU (% of one core), one value per run | Memory at 10 s (MB) | Memory at 35 s | Memory at the end |
|---|---|---|---|---|
| React Native | [2.7, 2.7] | [57, 57] | [59, 60] | [68, 68] |
| Exact | [3.8, 4.0] | [26, 27] | [27, 28] | [27, 28] |
| Nitro UI | [1.3] | [60] | [61] | [61] |

## Robot scroll to message 1 (one film; round 0 is the launch that follows the reboot)

| App | Round | Seconds to message 1 | Stops | Frames with readable messages | Conversation gone by between readable frames | Jumps |
|---|---|---|---|---|---|---|
| React Native | 0 | 18.1 | 6, 5.8 s in all | 589 of 983 (60%) | 84% | none |
| React Native | 1 | 21.5 | 9, 9.0 s in all | 774 of 1158 (67%) | 78% | none |
| React Native | 2 | 14.0 | 2, 2.0 s in all | 347 of 765 (45%) | 91% | none |
| React Native | 3 | 17.1 | 5, 4.9 s in all | 541 of 926 (58%) | 84% | none |
| React Native | 4 | 17.1 | 5, 5.4 s in all | 499 of 928 (54%) | 88% | none |
| Exact | 0 | 16.0 | 4, 4.2 s in all | 853 of 868 (98%) | 4% | none |
| Exact | 1 | 13.1 | 1, 0.9 s in all | 684 of 703 (97%) | 6% | none |
| Exact | 2 | 12.8 | 1, 1.1 s in all | 669 of 692 (97%) | 6% | none |
| Exact | 3 | 20.0 | 8, 8.1 s in all | 1051 of 1076 (98%) | 6% | none |
| Exact | 4 | 12.9 | 1, 1.1 s in all | 682 of 695 (98%) | 4% | none |
| Nitro UI | 0 | 12.0 | none | 614 of 627 (98%) | 4% | none |
| Nitro UI | 1 | 12.6 | none | 641 of 657 (98%) | 4% | none |
| Nitro UI | 2 | 11.1 | none | 571 of 579 (99%) | 2% | 195 messages (2% of the conversation) at 321.6 s of the film |
| Nitro UI | 3 | 8.4 | none | 422 of 433 (97%) | 2% | 3,519 messages (35% of the conversation) at 440.3 s of the film |
| Nitro UI | 4 | 6.6 | none | 345 of 349 (99%) | 1% | 5,275 messages (53% of the conversation) at 641.4 s of the film |
