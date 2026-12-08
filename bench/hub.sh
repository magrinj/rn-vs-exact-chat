#!/bin/zsh
# hub.sh <app> <label> [seconds=30]   One filmed pass of the fast robot (see PROTOCOL.md): launches the app fresh,
# records the phone's screen, sends the flicks through Device Hub for <seconds>, then follows the recording.
# Needs DEVICE (iPhone UDID), HUB="x yFrom yTo" (where to drag in the Device Hub window, in screen points), ./screenrec,
# ./ocr, ./hubflick, and Device Hub open on the phone's screen (View Screen). The Mac's pointer is taken during the pass.
cd "${0:A:h}"
app=$1; label=$2; secs=${3:-30}
dev=${DEVICE:?set DEVICE to the iPhone UDID}
hub=(${=HUB:?set HUB to "x yFrom yTo"})
typeset -A bid=(rn com.magrinj.rn exact fr.magrin.chatbench nitro fr.magrin.nitrochat)
mkdir -p runs
xcrun devicectl device process launch --terminate-existing --device $dev $bid[$app] > /dev/null 2>&1 || { echo "could not launch $app"; exit 1 }
source ./rec.zsh
start_rec runs/$label $((secs + 60)) || exit 1
open -a "$(xcode-select -p)/../Applications/DeviceHub.app"; sleep 2
./hubflick $hub $secs ${HUB_FLICK_MS:-60} ${HUB_EVERY_MS:-170} | tee runs/$label.log
sleep 2
kill -INT $rec 2>/dev/null; wait $rec 2>/dev/null
[[ -n $NOTRACK ]] || python3 track.py runs/$label.mov
