# The prompt given to the three apps before the December re-measure

Each of the three apps (`rn/`, `exact-app/`, `nitro-ui/`) received this text, word for word, with only the folder name changed. What each agent changed is in the commit that follows this file.

---

You are changing the chat app in this folder before a public re-measure. Three apps built with three frameworks (React Native, Exact, Nitro UI) receive this same prompt. Apply the rules below and change nothing else: the look and every feature stay as they are.

## Rules, the same for the three apps

**1. Messages are runtime data.**
The app ships `data/messages.json` unchanged and reads it when it runs, the way it would read its local database. Reading means that the file's text is parsed on the phone. Package the text however the framework allows, including as a string inside the app's code, but do not let the build turn it into parsed data, code or bytecode. Nothing computed from the messages may be produced at build time: no prepared rows, no first screen prepared in the build, no image generated per message, no precomputed size. Assets that are not derived from the messages are fine (icons, a wallpaper, a few generic waveform shapes). The photos and their pixel sizes may stay as they are: a real message carries the size of its image.

**2. Prepare what the screen needs, not more.**
At launch, prepare only the newest window of messages. Prepare older messages when their page is loaded. An incoming message must still never reprocess the history.

**3. The same conversation on the three apps.**
- The 10,000 messages, in file order, all reachable by scrolling up to message 1.
- Clock times shown as written in the file. The timestamps are wall-clock times written with a `Z`: read them with UTC getters.
- Whole days are shifted so that the last day of the file is yesterday. One separator per day.
- One incoming message per second, always text, never a photo or a voice note. The k-th incoming message since launch (k = 0, 1, 2, …) carries the text of the k-th text message written by "them" in the file, in file order, starting again from the first when the list is exhausted. It is dated now and sits under today's separator.

**4. Paging.**
The next page of older messages is requested when the reader is still at least 5 screens away from the edge of what is loaded. If the app already asks earlier than that, leave it.

**5. Nothing else.**
No other performance work. No dependency change. No change to library patches, to the list component, or to page and window sizes. If the app has its own tests and they assert a behaviour these rules remove, update those tests and say so.

## What to hand back

- The files you changed, and why.
- For each rule: what the app did before, and what it does now.
- Anything in the rules you could not apply, and why.
- Proof that it still builds (a Release build for a generic iOS device) and that its own checks pass.
