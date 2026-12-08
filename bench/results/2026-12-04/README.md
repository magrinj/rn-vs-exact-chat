# Session of 4 December 2026: every run

iPhone 17 Pro, iOS 27.2.1 (24B156), Release builds, one session (15:52 to 17:47). Protocol: [`PROTOCOL.md`](../../../PROTOCOL.md).

This session is now a rehearsal: the numbers in the README come from [the session of 7 December](../2026-12-07/). Here React Native ran on Legend List 4.0.0-next.1, the Exact app had the word `transient` in its contract, launches were started by XCTest and the scroll robot was XCTest's (one fling every 0.34 s). The protocol says what changed and why.

## Warm launch, first frame (`XCTApplicationLaunchMetric`, ms)

| App | Series 1 | Series 2 | Median | Range |
|---|---|---|---|---|
| React Native | [122, 118, 115, 118, 115, 119, 118, 115, 114, 115] | [112, 119, 118, 117, 118, 117, 120, 116, 116, 119] | 118 | 112–122 |
| Exact | [108, 103, 104, 105, 103, 103, 104, 104, 104, 105] | [99, 102, 104, 104, 105, 104, 104, 103, 102, 104] | 104 | 99–108 |
| Nitro UI | [148, 144, 143, 141, 143, 143, 143, 142, 141, 143] | [146, 143, 148, 146, 143, 143, 143, 140, 144, 143] | 143 | 140–148 |
| Exact without `transient` | [124, 122, 120, 120, 119, 120, 119, 121, 121, 122] | — | 120 | 119–124 |

## Warm launch, from the first frame of the launch transition (screen recording, ms)

| App | Measure | Series 1 | Series 2 | Median | Range |
|---|---|---|---|---|---|
| React Native | messages visible | [208, 175, 242, 308, 242] | [308, 242, 233, 200, 192] | 238 | 175–308 |
| React Native | screen complete | [275, 242, 242, 308, 258] | [342, 275, 317, 333, 208] | 275 | 208–342 |
| Exact | messages visible | [192, 158, 192, 158, 208] | [225, 158, 208, 192, 125] | 192 | 125–225 |
| Exact | screen complete | [275, 242, 258, 225, 308] | [308, 158, 308, 275, 258] | 266 | 158–308 |
| Nitro UI | messages visible | [225, 175, 192, 225, 192] | [225, 308, 125, 200, 175] | 196 | 125–308 |
| Nitro UI | screen complete | [308, 192, 258, 325, 308] | [325, 308, 275, 300, 292] | 304 | 192–325 |
| Exact without `transient` | messages visible | [208, 175, 117, 242, 242] | — | 208 | 117–242 |
| Exact without `transient` | screen complete | [292, 258, 275, 342, 342] | — | 292 | 258–342 |

## Cold start, one launch per app after a reboot (screen recording, ms)

| App | Messages visible | Screen complete | Note |
|---|---|---|---|
| React Native | 283 | 283 | white screen until then |
| Exact | 34 | 92 | messages already in the first frame of the transition |
| Nitro UI | 150 | 167 | messages fading in from the first frames of the transition |

## Idle, 60 s at the newest message, one incoming message per second (Instruments, Activity Monitor)

| App | CPU, 3 runs (%) | Memory at 10 s (MB) | Memory at 35 s | Memory at 65 s |
|---|---|---|---|---|
| React Native | [6.8, 6.9, 6.5] | [58, 64, 77] | [96, 85, 82] | [86, 95, 85] |
| Exact | [3.5, 3.4, 3.2] | [26, 26, 26] | [27, 27, 27] | [27, 27, 27] |
| Nitro UI | [1.0, 1.3, 1.1] | [57, 57, 57] | [59, 59, 58] | [57, 57, 57] |
| Exact without `transient` | [3.1, 3.6, 3.4] | [26, 26, 27] | [27, 27, 27] | [27, 27, 27] |

## Robot scroll to message 1 (353 flings in 120 s for every pass, none sent late)

| App | Pass | Seconds to message 1 | Frames with readable messages | Jumps |
|---|---|---|---|---|
| React Native | 1 | 23.5 | 290 of 491 (59 %) | none |
| React Native | 2 | 21.4 | 276 of 543 (51 %) | none |
| React Native | 3 | 20.7 | 285 of 523 (54 %) | none |
| React Native | 4 | 23.8 | 360 of 611 (59 %) | none |
| React Native | 5 | 23.4 | 339 of 568 (60 %) | none |
| Exact | 1 | 25.8 | 612 of 633 (97 %) | none |
| Exact | 2 | 25.0 | 585 of 592 (99 %) | none |
| Exact | 3 | 25.6 | 618 of 634 (97 %) | none |
| Exact | 4 | 25.7 | 636 of 650 (98 %) | none |
| Exact | 5 | 25.9 | 644 of 653 (99 %) | none |
| Nitro UI | 1 | 26.6 | 613 of 627 (98 %) | none |
| Nitro UI | 2 | 26.8 | 604 of 616 (98 %) | none |
| Nitro UI | 3 | 26.3 | 615 of 626 (98 %) | none |
| Nitro UI | 4 | 26.9 | 609 of 627 (97 %) | none |
| Nitro UI | 5 | 26.8 | 639 of 653 (98 %) | none |
| Exact without `transient` | 1 | 25.5 | 504 of 512 (98 %) | none |
| Exact without `transient` | 2 | 25.0 | 587 of 596 (98 %) | none |

| App | Seconds to message 1: median (range) | Frames with readable messages: median (range) |
|---|---|---|
| React Native | 23.4 (20.7–23.8) | 59 % (51–60) |
| Exact | 25.7 (25.0–25.9) | 98 % (97–99) |
| Nitro UI | 26.8 (26.3–26.9) | 98 % (97–98) |
| Exact without `transient` | 25.2 (25.0–25.5) | 98 % (98–98) |

Four of the fifteen recordings (Exact 1, 3 and 5, Nitro UI 4) came out empty: the screen capture had been restarted too soon after the previous pass and got no picture. Those four passes were run again right after the series, so they do not alternate with the other apps.

## Check by hand (not a measure: one take per app, a different gesture for each)

| App | Seconds to message 1 | Frames with readable messages | Jumps |
|---|---|---|---|
| Nitro UI | 12.4 | 639 of 651 (98 %) | none |
| Exact | 16.9 | 909 of 941 (97 %) | none |
| React Native | 21.2 | 794 of 1189 (67 %) | none |

## App size

| App | `.app` bundle |
|---|---|
| React Native | 47.4 MB |
| Exact | 29.8 MB |
| Nitro UI | 26.0 MB |

## Legend List 3.9.2 against 4.0.0-next.1, the same React Native app at rest (4 December, 20:52 to 20:58)

The app of the first version, built once with each. Same measure as above, two runs each.

| Legend List | CPU (% of one core) | Memory at 10 s (MB) | Memory at 35 s | Memory at 65 s |
|---|---|---|---|---|
| 3.9.2 | [2.8, 2.1] | [51, 54] | [56, 59] | [61, 65] |
| 4.0.0-next.1 | [6.8, 6.4] | [78, 81] | [90, 77] | [86, 93] |
