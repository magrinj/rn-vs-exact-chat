# Measurement protocol, December 2026

This file says what is measured, on which builds, and how. The numbers in the README come from the session of 7 December 2026.

## Why

The first results mixed two dates and two iOS versions, the Nitro UI app carried text heights precomputed for the test phone, every app prepared part of the conversation at build time, and the scroll numbers rested on a single hand run per app. See the note at the top of the README.

## What changed in the apps

Two things, and nothing else.

**1. Versions.** They are those of 4 December 2026, the day the three apps were built for this run.

| App | First version | For this run |
|---|---|---|
| React Native | Expo 58.0.23, Legend List 3.7.2, Reanimated 4.7.1 and worklets 0.13.0 with two patches | Expo 58.1.1 with the versions it recommends (React Native 0.88.1, react-native-keyboard-controller 1.22.7), except two: Reanimated 4.8.0 and worklets 0.14.1 instead of the older ones Expo recommends, because they now ask for a new frame only when something is queued, which is the change the two patches made. Legend List 3.9.2. No patch |
| Exact | `expo/exact` at `57c86055` (10 November) | `expo/exact` at `8e02f1191` (4 December, about 6,600 commits later) |
| Nitro UI | 0.2.1 | 0.3.0. The patch of its renderer is still needed: the list of 0.3.0 is the same as in 0.2.1. It makes the list use each row's own height, which the app measures before showing the row, instead of an estimate for rows not yet displayed (rows in a chat all have different heights). It keeps the reading position when rows are added above. And it ignores a request to pin the list to the bottom while a finger is on it |

Versions that exist and are not the ones measured:

- **Legend List 4.0.0-next.1**, a pre-release asked for in the comments. It was tried on 4 December: with it the React Native app uses 6.5 to 6.9% of a core at rest, against 2.7% with 3.9.2 in this session. The same app built with one and then the other, two runs each, gave 6.4 and 6.8% against 2.1 and 2.8% (the runs are in [`bench/results/2026-12-04/`](bench/results/2026-12-04/)).
- **Released after the builds**: Legend List 3.9.3 and Nitro UI 0.4.0 on 6 December, React Native 0.88.2 on 7 December. Nitro UI 0.4.0 gives its list a scroll callback and less JavaScript work when the data changes; it has none of what the patch adds.
- **Released before the builds and not taken**: Reanimated 4.8.1, published on the morning of 4 December (the app has 4.8.0), and react-native-keyboard-controller 1.25.0 (Expo 58.1.1 recommends 1.22.7).

**2. One prompt, the same for the three apps: [`PROMPT.md`](PROMPT.md).** Its five rules:

1. Messages are runtime data: the app ships `messages.json` unchanged and parses its text on the phone. Nothing computed from the messages is produced at build time.
2. At launch, only the newest window is prepared; older messages are prepared when their page loads.
3. The same conversation everywhere: same messages, same clock times, last day of the file shown as yesterday, and the same incoming message every second (always text, in file order).
4. The next page is requested at least 5 screens before the edge.
5. Nothing else changes.

What that removed:

| App | Removed by the rules |
|---|---|
| React Native | rows prepared at build, one waveform image per voice note (853 images, now 16 generic shapes), incoming messages picked at random, last day shown as today, next page requested one screen before the edge |
| Exact | first window of messages prepared in the build, the first incoming message scanning the whole file |
| Nitro UI | rows prepared at build, text heights precomputed for the iPhone 17 Pro (now measured at runtime), a photo every 9 s and a voice note every 13 s among the incoming messages, real 2025 dates instead of a shifted last day |

Before the session of 4 December, the word `transient` had also been added to the Exact app's contract, so that no launch could show anything kept from the previous one. It was outside the five rules and it changed the first frame by 16 ms. It is gone: the app measured here does not have it. On the film, every launch of each of the three apps opens on the same screen: nothing is kept from the previous launch.

The diff of each app is in the same commit as this file.

## What still differs between the apps

These were chosen by the agent that built each app and are left as they are.

| App | Rows per page | A page is requested | Rows kept at most |
|---|---|---|---|
| React Native | 200 | 5 screens before the edge | 600 |
| Exact | 200 | 5 screens before the edge, and paging also follows the scroll position | 400 |
| Nitro UI | 300 | 150 rows before the edge (more than 5 screens) | 900 |

- Exact is the only app whose agent was asked, in November, to fix page loading during very fast scrolls.
- Nitro UI is the only app that runs on a patched library, and the only one with a native module of its own (it measures text).
- Each app has its own layout, so the same messages do not make exactly the same height. The contact is called Léa Martin in the Nitro UI app and Camille in the two others.
- Row heights are found on the phone in the three apps, but not at the same moment:
  - React Native: the app gives Legend List the height of the rows whose size does not depend on text (day separators, voice notes, photos without a caption). Rows with text are measured by the list when it renders them; until then it counts an estimate for each: 89 pt at first, then the average of the rows it has measured. The 89 is a constant in the app's code, the mean height of this conversation's rows.
  - Exact: the list counts 88 pt for a row it has not laid out yet, also a constant in the app's code, and measures every row itself.
  - Nitro UI: when a page loads, the app measures the text of its rows with a native call and gives the list the height of every row, so the list never works from an estimate. That measuring is part of what is timed, at launch and at every page.

Anyone who knows one of these frameworks better is welcome to send a pull request for its app. It will be measured the same way.

## Conditions

- One iPhone 17 Pro, iOS 27.2.1, one session, the same day for every number in the table.
- Plugged in over USB, Do Not Disturb on, Auto-Lock off.
- The session starts with a reboot of the phone. The film starts about 15 minutes later.
- **One film for everything that is read from the screen.** `bench/session.sh film` records the phone's screen once, from before the first launch to after the last scroll, and writes every action it takes to a log, with the time of the clock the film uses. Launches and scrolls are cut out of the film afterwards, from that log (`bench/session.py`).
- **Every launch is a tap on the app's icon.** Xcode 27's Device Hub shows the phone's screen in a window of the Mac and turns a mouse press there into a finger touch on the phone (Xcode 27 release notes: a click produces a touch of type `direct`). `bench/hubtap.swift` presses on the icon and releases about 0.1 s later. The three icons are alone on one page of the home screen. No finger is involved, and the session adds no code to the apps. The React Native app still holds the test hooks of the first version; they stay off unless a setting is passed at launch, and nothing passes it.
- **Round 0** is each app's first launch since the reboot, in the order of the icons from left to right (Nitro UI, Exact, React Native). Each app is launched, left alone for 4 s, scrolled by the robot for 25 s, then closed. The first app launched also pays for what the system loads for the first time, so this round does not rank the apps.
- **Rounds 1 to 4**: the same for each app in turn, then two more laps of plain launches (tap, 4 s, close). The order turns from one round to the next. That makes 12 warm launches and 5 scrolls per app. Every warm launch follows a launch of another app, except React Native's first one, which follows its own round 0.
- An app is closed by killing its process, a little under 4 s before the next tap.
- After the film, Device Hub is closed, and what needs no picture is measured: Apple's launch metric, then the apps at rest, the three apps alternating.

## Measures

| Measure | How | Runs per app |
|---|---|---|
| Warm launch, first frame | `XCTApplicationLaunchMetric`: from the launch request to the app's first frame, as iOS reports it. For React Native that frame is still white, so this row is reported but not ranked | 2 series of 10 |
| Launch from a tap on the icon | read from the film, see below. Time zero is the frame where the icon darkens under the finger. This row does not rank the apps | 12 |
| First launch after the reboot | round 0, read the same way | 1 |
| CPU and memory at rest | Instruments (Activity Monitor), 65 s at the newest message with one incoming message per second. CPU is averaged over the last 50 s | 3 |
| Robot scroll to message 1 | see below | 5 |

Hand scrolling is not a measure: it depends on the finger.

### Launch, read from the film

For every tap in the log, `bench/session.py` finds these frames:

- **finger**: the first frame that differs from the still home screen after the press. The icon darkens under the finger. This is time zero.
- **transition**: the first frame where the whole screen starts to change. The touch lasts about 0.12 s (0.11 to 0.16), and the transition starts 0.15 to 0.18 s after time zero (0.25 s for the very first launch after the reboot).
- **50%**: the first frame whose transcript band (20 to 80% of the height) has half the detail of the settled screen.
- **90%**: the first frame with 90% of it. The same is written down for 30, 70 and 95%.

Detail is the mean difference between a frame and its own blur (a 9 × 9 box): text and bubble outlines have it, a blank screen or the blurred home screen has almost none. The settled screen is the last frame within 0.95 s of the start of the transition, before the first incoming message.

**What this reading is worth.** It does not mean the same thing for the three apps, and no line of it ranks them:

- Exact's and Nitro UI's messages are in the app's window from the first frames of the transition and fade in with iOS's own animation. Their times are therefore those of that animation: the same from one launch to the next, counted from the start of the transition. They say that the app was ready before the animation, not when.
- React Native's window is white during most of the transition, with its header and input bar, and its messages appear in one step.
- The order of the apps depends on the share of detail that is asked for. Medians of the warm launches, in ms after time zero: at 30%, 317, 250 and 250 (React Native, Exact, Nitro UI); at 50%, 317, 284 and 284; at 70%, 317, 318 and 317; at 90%, 334, 368 and 384; at 95%, 350, 384 and 400.
- A share is taken of each app's own settled screen, and these do not hold the same amount of detail (12.1 for React Native, 14.7 for Exact, 15.3 for Nitro UI, whose chat backgrounds are patterned). That favours React Native at 90% and above.

Other things to know:

- The film has up to 60 frames per second, so each time is good to about ±17 ms. In every launch the capture skips two or three frames around the moment the icon is released, before the transition. The frame before the 50% frame is never missing.
- The home screen has about as much detail as a chat. The reading therefore starts once the transition has blurred it away, when the detail is under a quarter of the settled screen's. It fell to between 0.15 and 0.20 of it in every warm launch, which is not far under the line.
- The Mac sends the press, and the icon darkens on the film 71 to 127 ms later. That delay is not in the launch times: the clock starts on the film.
- The script checks, 4 s after a tap, that a chat is on screen, and when it closes the app it writes which app was running. A tap that opened nothing is sent again, and only the second one is counted.
- Before any frame is read, the script checks that the frames it cut from the film are the ones the per-frame data describes.

### Robot scroll

- **The robot.** `bench/hubflick.swift` posts mouse drags in the Device Hub window: an upward fling of 500 pt in 62 ms (about 8,000 pt/s), one every 0.17 s (about 6 per second), for 25 seconds, starting from the newest message. That is 148 flings in every pass. The stream is paced on the clock and does not depend on what the app does.
  - The drag is given in screen points of the Mac. A slow drag of 300 screen points moved the phone's content by 347 pt (six lines of text, 346 to 349 pt), so 432 screen points make the 500 pt of the fling.
  - While Device Hub shows the screen, the phone streams its picture to the Mac, on top of the recording. That load is the same for the three apps.
  - The Mac's pointer is taken during the film, and the timing of the touches depends on the Mac and on Device Hub. A touch can be lost on the way: two launch taps were.
  - During the streams the film has 53 to 54 frames per second, against 58 at rest: 126 to 163 frames are missing in each pass, for the three apps alike.
- Every pass is in the film. Nothing is asked of the app while it scrolls, so an app's accessibility tree plays no part.
- Each pass is followed frame by frame (`bench/track.py`): every frame is matched to the messages it shows, by their text and clock time together. Five numbers come out of it:
  - **Time to message 1**: from the first readable frame that is more than five messages away from the newest to the first frame that shows message 1. It does not rank the apps: it is mostly made of the stops and of the jumps below.
  - **Stops**: stretches of 0.4 s or more during which the list advances by less than 150 messages per second while the gestures go on. The first second, where the list picks up speed, is left out. This measure was added when the passes were read, and its two thresholds were chosen then.
  - **Frames with readable messages**: the share of recorded frames, during the scroll, on which messages can be identified. A list that is blank or half drawn while it moves scores low.
  - **Conversation gone by between readable frames**: of all the messages the list went past, the share that went past between two readable frames with unreadable frames between them.
  - **Jumps**: two captured frames in a row, both readable, that are far apart in the conversation (more than 150 messages, and more than four times the usual step around them), which means the list was moved rather than scrolled. Each one is reported with its size. Two captured frames can be up to 50 ms apart. A jump can only be seen where the list is readable. The messages a jump skips are not in the previous number. When several jumps follow one another frame after frame, only the first is counted, because the next ones no longer stand out from their neighbours.
- `bench/incoming.py` checks, on a recording of each app left alone after launch, that the incoming messages are the ones the file prescribes, in order.

### What was tried before this robot

The session of 4 December sent the flings with XCTest: the same fling, one every 0.34 s, the fastest XCTest can do with a list that glides between flings. It took the three apps 21 to 27 s to reach message 1, and the recording fell to 20 to 27 frames per second while it ran. What was tried and dropped, all checked on recordings:

- Several flings in one XCTest event (the first version of this test). XCTest plays them 50 ms apart whatever spacing is programmed: about 9 per second, not the 4 the code asked for nor the "about 8" the README stated. The list never glides, every app just follows the finger at about 8,000 pt/s and all three need about 100 s. That measured the gesture, not the apps.
- A faster finger (16,000 pt/s): the touch is too short, one of the apps does not take it as a scroll.
- A shorter interval: XCTest plays one event at a time and needs about 0.32 s for each.
- A second finger resting on the screen during a burst, so that XCTest keeps the pauses between flings: it does keep them, but iOS then pans with two fingers and gives the list no momentum.
- Something other than a finger kept busy during the pauses, for the same purpose (key presses, modifier keys, a mouse pointer, a Touch Bar touch): the pauses are kept, but XCTest then plays each fling as a slow drag and the list gets no momentum.
- Two or three flings per event: slower than one.
- A longer and faster fling (620 pt at 10,000 pt/s): about a quarter faster, but at 14,000 pt/s the touch is no longer taken as a scroll, so the margin is thin.

## What happened during the session of 7 December

- **Two of the 41 taps did not reach the phone**: nothing changes on the film after them. Both were taps on React Native's icon, 3.7 s after the Nitro UI app had been closed at the end of a scroll. The script saw that no chat was on screen and tapped again 8 s later. Those two launches of React Native therefore follow 12 s of rest instead of 4. Both took 366 ms to the 50% frame, against a median of 317: they are two of its three slowest.
- **The icons' positions** in the Device Hub window were found before the film, by pressing on the home screen and sliding away: the film shows which icon darkens, and nothing opens.
- **At rest, five runs instead of nine** (two for React Native, two for Exact, one for Nitro UI). From 15:08 on, Instruments either could not reach the phone or recorded its 65 seconds and never returned. Restarting the phone's measurement service changed nothing, and the cause was not found.
- **Exact's first frame** comes at 130 ms (127–140) in this session. The same app gave 120 ms (119–124, one series of 10) on 4 December, when React Native and Nitro UI were within 2 ms of what they are here. This is not explained.

## The session of 4 December

It was run with the first form of this protocol, and it is now a rehearsal: its numbers are in [`bench/results/2026-12-04/`](bench/results/2026-12-04/) and are not the ones in the README. What was different:

- React Native ran on Legend List 4.0.0-next.1, and Exact had the word `transient`.
- Launches were started by XCTest, and timed from the first frame of the launch transition. The cold start had one reboot per app.
- The scroll robot was XCTest's (see above), on separate recordings.

What happened during it:

- Four of the fifteen robot recordings came out empty: the screen capture had been restarted too soon after the previous pass. Those four passes were run again right after the series.
- The first run of the cold-start script made one reboot instead of three (a bug in its list of apps).
- The launch analysis did not handle a launch whose messages are already in the first frames of the transition, and could take the test runner leaving the screen for a launch. Both were fixed during the session.
- The frame tracker counted a jump between two readable frames close in time even when unreadable frames lay between them. It was changed to what is written above, and every pass was computed again. The change matters for React Native only: its list is unreadable between most readable frames, and the recording cannot tell a jump from a fast scroll there.

## Reported

Median and range for every measure with more than one run. No bold on differences smaller than the range.

## Published with the results

The per-frame data of the film, the log of the session, the output of the launch metric and of the rest runs, the launches and scrolls cut from the film, three clips, the scripts, and the exact commands. The film itself is 2.8 GB and is not in the repository.

## Not covered

Android, other iPhones, scrolling at an ordinary pace, and what the agent cost. Beto Moedano's independent run of the first version covers an iPhone Duo and a Pixel 8a (see the README).
