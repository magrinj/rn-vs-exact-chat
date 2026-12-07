#!/bin/zsh
# robot.sh <app> <label> [seconds]   One filmed robot pass (see PROTOCOL.md): records the phone's screen, sends the
# fling stream for <seconds>, then follows the recording frame by frame.
# Needs DEVICE (iPhone UDID), ./screenrec, ./ocr and the ui/ test project built (see README).
cd "${0:A:h}"
app=$1; label=$2; secs=${3:-120}
dev=${DEVICE:?set DEVICE to the iPhone UDID}
mkdir -p runs
source ./rec.zsh
start_rec runs/$label $((secs + 120)) || exit 1   # stopped as soon as the test ends
(cd ui && env TEST_RUNNER_BENCH_APP=$app TEST_RUNNER_ROBOT_SECONDS=$secs ${ROBOT_PERIOD:+TEST_RUNNER_ROBOT_PERIOD=$ROBOT_PERIOD} ${ROBOT_DELAY:+TEST_RUNNER_ROBOT_DELAY=$ROBOT_DELAY} ${ROBOT_BURST:+TEST_RUNNER_ROBOT_BURST=$ROBOT_BURST} ${ROBOT_NOWAIT:+TEST_RUNNER_ROBOT_NOWAIT=1} ${ROBOT_FROM:+TEST_RUNNER_ROBOT_FROM=$ROBOT_FROM} ${ROBOT_TO:+TEST_RUNNER_ROBOT_TO=$ROBOT_TO} ${FLING:+TEST_RUNNER_FLING=$FLING} \
  xcodebuild -project Bench.xcodeproj -scheme Bench -destination id=$dev -derivedDataPath build test-without-building \
  -only-testing:BenchUITests/BenchTests/testRobotStream 2>&1) > runs/$label.log
grep BENCH runs/$label.log
kill -INT $rec 2>/dev/null; wait $rec 2>/dev/null
[[ -n $NOTRACK ]] || python3 track.py runs/$label.mov ${STEP:+--step $STEP}   # NOTRACK=1: read the recordings later
