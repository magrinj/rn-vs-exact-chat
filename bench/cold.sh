#!/bin/zsh
# Cold starts: one reboot per app, then that app's first launch since boot, recorded.
# After each reboot the phone has to be unlocked by hand; the script waits for it, then leaves the phone alone for 60 s.
# cold.sh [apps…]   default: rn exact nitro
cd "${0:A:h}"
dev=${DEVICE:?set DEVICE to the iPhone UDID}
mkdir -p runs
source ./rec.zsh
apps=($@); (( $#apps )) || apps=(rn exact nitro)
for a in $apps; do
  echo "== $a: reboot $(date +%T)"
  xcrun devicectl device reboot --device $dev > /dev/null 2>&1
  sleep 30
  echo ">>> UNLOCK THE IPHONE ($a)"
  until xcrun devicectl device info lockState --device $dev 2>/dev/null | grep -q "passcodeRequired: false"; do sleep 3; done
  echo "unlocked $(date +%T), leaving it alone for 60 s"; sleep 60
  start_rec runs/cold-$a 240 || exit 1
  (cd ui && TEST_RUNNER_BENCH_APP=$a TEST_RUNNER_ITER=1 xcodebuild -project Bench.xcodeproj -scheme Bench -destination id=$dev \
    -derivedDataPath build test-without-building -only-testing:BenchUITests/BenchTests/testLaunchForVideo 2>&1) | grep -E "error:|Test Case.*(passed|failed)" | head -2
  kill -INT $rec; wait $rec 2>/dev/null
  python3 analyze_launch2.py runs/cold-$a
done
