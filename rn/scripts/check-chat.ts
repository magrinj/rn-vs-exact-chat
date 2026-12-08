// npx tsx scripts/check-chat.ts
import assert from 'node:assert';
import messages from '../src/data/messages.json';
import { MAX, PAGE, atFirst, dayLabel, end, followArrival, initialWin, nextIncoming, pageDown, pageUp, pushNow, rowsIn, type MsgRow, type Row } from '../src/chat';

// launch: only the newest window is prepared
let w = initialWin();
assert.ok(rowsIn({ lo: -Infinity, hi: end() }).length <= PAGE + 1);
const theirTexts = messages.filter((m) => m.author === 'them' && m.type === 'text').map((m) => m.text);
const fileLast = rowsIn(w).at(-1) as MsgRow;
assert.equal(fileLast.m.id, 10000);
assert.equal(dayLabel(fileLast.day), 'Hier'); // last day of the file is yesterday

// incoming: the k-th arrival carries the k-th text by "them", dated now under today's separator
for (let k = 0; k < 1000; k++) {
  const prev = end();
  pushNow('them', nextIncoming());
  w = followArrival(w, prev, true);
  assert.equal(w.hi, end());
  assert.ok(w.hi - w.lo <= MAX + PAGE);
  assert.equal((rowsIn(w).at(-1) as MsgRow).m.text, theirTexts[k % theirTexts.length]);
}
const prepared = rowsIn({ lo: -Infinity, hi: end() });
const live = prepared.slice(prepared.indexOf(fileLast) + 1);
const today = live.filter((r) => r.kind === 'day');
assert.equal(live[0], today[0]);
assert.equal(today.length, 1);
assert.equal(dayLabel(today[0].day), "Aujourd'hui");
const lastTwo = live.slice(-2) as MsgRow[];
assert.equal(lastTwo[0].tail, false); // grouping fixed up on the previous bubble
assert.equal(lastTwo[1].first, false);

// scroll up to message 1 page by page: older pages prepared on demand, window stays bounded
let pages = 0;
while (!atFirst(w)) {
  w = pageUp(w);
  pages++;
  assert.ok(w.hi - w.lo <= MAX);
}
assert.equal((rowsIn(w)[1] as MsgRow).m.id, 1);
console.log('reached message 1 after', pages, 'pages');

// the whole file, in order, one separator per day, times as written (UTC)
const all: Row[] = rowsIn({ lo: -Infinity, hi: end() });
const fileRows = all.filter((r): r is MsgRow => r.kind === 'msg').slice(0, 10000);
assert.deepEqual(fileRows.map((r) => r.m.id), messages.map((m) => m.id));
fileRows.forEach((r) => assert.equal(r.time, r.m.timestamp.slice(11, 16)));
const same = (i: number, j: number) => !!messages[j] && messages[j].author === messages[i].author && messages[j].timestamp.slice(0, 10) === messages[i].timestamp.slice(0, 10);
fileRows.forEach((r, i) => assert.deepEqual([r.first, r.tail], [!same(i, i - 1), !same(i, i + 1)]));
const days = all.filter((r) => r.kind === 'day').map((r) => r.day);
assert.equal(new Set(days).size, days.length);
assert.equal(new Set(all.map((r) => r.key)).size, all.length);

// reading history: arrivals don't touch the window (same object -> no render)
const prev = end();
pushNow('them', nextIncoming());
assert.strictEqual(followArrival(w, prev, false), w);

// back down to the live end
while (w.hi < end()) w = pageDown(w);
assert.ok(w.hi - w.lo <= MAX);
console.log('ok');
