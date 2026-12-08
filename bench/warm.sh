#!/bin/zsh
# Warm launches, apps alternating: Apple's launch metric (first frame), then recorded launches (messages on screen).
# warm.sh [apps…]   default: rn exact nitro
cd "${0:A:h}"
dev=${DEVICE:?set DEVICE to the iPhone UDID (xcrun devicectl list devices)}
apps=($@); (( $#apps )) || apps=(rn exact nitro)
t() { (cd ui && env TEST_RUNNER_BENCH_APP=$1 TEST_RUNNER_ITER=$2 xcodebuild -project Bench.xcodeproj -scheme Bench \
  -destination id=$dev -derivedDataPath build test-without-building -only-testing:BenchUITests/BenchTests/$3 \
  -resultBundlePath ../runs/$4.xcresult 2>&1) | grep -E "measured|error:|BENCH" ; }
mkdir -p runs
source ./rec.zsh
for r in 1 2; do for a in $apps; do
  echo "== launch metric $a round $r"; rm -rf runs/warm-ff-$a-$r.xcresult; t $a 10 testLaunchFirstFrame warm-ff-$a-$r
done; done
[[ -n $NOVIDEO ]] && exit 0
for r in 1 2; do for a in ${(Oa)apps}; do
  echo "== video $a round $r"; rm -rf runs/warm-video-$a-$r.xcresult
  start_rec runs/warm-video-$a-$r 180 || exit 1
  t $a 5 testLaunchForVideo warm-video-$a-$r; kill -INT $rec; wait $rec 2>/dev/null
  python3 analyze_launch2.py runs/warm-video-$a-$r
done; done
