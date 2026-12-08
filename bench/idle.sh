#!/bin/zsh
# 65 s at rest at the newest message (one message arriving per second), Instruments Activity Monitor; then idle.py on each trace.
# idle.sh [apps…]   default: rn exact nitro, 3 rounds, apps alternating
cd "${0:A:h}"
dev=${DEVICE:?set DEVICE to the iPhone UDID}
# name = the app's display name, which is what Activity Monitor shows (the Nitro UI app is called Chat too)
typeset -A bid=(rn com.magrinj.rn exact fr.magrin.chatbench nitro fr.magrin.nitrochat) name=(rn Chat exact WhatsApp nitro Chat)
mkdir -p runs
apps=($@); (( $#apps )) || apps=(rn exact nitro)
for r in 1 2 3; do for a in $apps; do
  rec() { rm -rf runs/idle-$a-$r.trace; xcrun xctrace record --template 'Activity Monitor' --device $dev --output runs/idle-$a-$r.trace --time-limit 65s --launch -- $bid[$a] 2>&1 | tail -1 }
  rec
  # xctrace gives up ("Timed out waiting for device to boot") when the Mac's connection to the phone has gone idle:
  # one launch through XCTest wakes it, then the trace is recorded again.
  [[ -d runs/idle-$a-$r.trace ]] || { (cd ui && TEST_RUNNER_BENCH_APP=$a TEST_RUNNER_ITER=1 xcodebuild -project Bench.xcodeproj -scheme Bench -destination id=$dev \
    -derivedDataPath build test-without-building -only-testing:BenchUITests/BenchTests/testLaunchFirstFrame > /dev/null 2>&1); rec }
  python3 idle.py runs/idle-$a-$r.trace $name[$a]
done; done
