#!/bin/zsh
# session.sh <film|rest>…   The measurement session (see PROTOCOL.md). Results go to runs/$SESSION.
#   film  Everything that is read from the screen, in one recording (screen.mov, screen.csv). Every action is written
#         to session.log with the time of the clock the recording uses, and the recording is cut afterwards from that log.
#         Round 0 is run right after a reboot (first launch of each app since the phone started), then rounds 1 to 4.
#         A round, for each app: tap its icon, 4 s, fast robot for 25 s (hubflick), kill the app. From round 1 on,
#         two more laps of plain launches: tap, 4 s, kill. The Mac's pointer is taken for the whole part (about 15 min).
#   rest  What needs no picture, Device Hub closed: Apple's launch metric (warm.sh), then the app at rest (idle.sh).
# Needs DEVICE (iPhone UDID). film also needs HUB="x yFrom yTo" (see hub.sh) and ICONS="rn=x,y exact=x,y nitro=x,y",
# where the three icons are in the Device Hub window, in screen points; Device Hub must show the phone's home
# screen, on the page that holds the three icons.
cd "${0:A:h}"
zmodload zsh/datetime
dev=${DEVICE:?set DEVICE to the iPhone UDID}
out=runs/${SESSION:?set SESSION to a name for this session}
mkdir -p $out
# the clock screenrec stamps its frames with (time since the Mac started), minus the wall clock
off=$(python3 -c 'import time; print(time.clock_gettime(time.CLOCK_UPTIME_RAW) - time.time())')
log() { printf '%.3f %s\n' $((EPOCHREALTIME + off)) "$*" | tee -a $out/session.log }

film() {
  local hub=(${=HUB:?set HUB to "x yFrom yTo"}) hubapp="$(xcode-select -p)/../Applications/DeviceHub.app" kv round lap a
  typeset -A icon
  for kv in ${=ICONS:?set ICONS to "rn=x,y exact=x,y nitro=x,y"}; do icon[${kv%%=*}]=${kv#*=}; done
  # round 0 follows the icons from left to right; after that the order turns
  local order=("nitro exact rn" "rn exact nitro" "exact nitro rn" "nitro rn exact" "rn nitro exact")
  caffeinate -d -w $$ &
  source ./rec.zsh
  start_rec $out/screen 1800 || return 1
  log "recording $(head -1 $out/screen.rec.log)"
  log "HUB=\"$HUB\" ICONS=\"$ICONS\""
  open -a $hubapp; sleep 3
  local frames=0
  alive() {  # the recording must still be getting pictures
    local n=$(wc -l < $out/screen.csv)
    (( n > frames )) || { log "abort: no new picture from the phone"; return 1 }
    frames=$n
  }
  killapp() {  # kill whichever of the three apps is running, and write which one it was
    local was= a pid
    xcrun devicectl device info processes --device $dev > $out/.ps 2> /dev/null
    for a in rn exact nitro; do
      for pid in $(awk -v p="/$a.app/" 'index($0, p) { print $1 }' $out/.ps); do
        xcrun devicectl device process terminate --device $dev --pid $pid --kill > /dev/null 2>&1; was+=" $a"
      done
    done
    log "killed${was:- nothing}"
    sleep 3
  }
  launch() {  # launch <app> [scroll]
    local a=$1 try
    for try in 1 2; do
      alive || return 1
      open -a $hubapp; sleep 0.5
      log "tap $a round=$round $(./hubtap ${(s:,:)icon[$a]})"
      sleep 4
      # a chat on screen has 13 to 20 % of its pixels in the green of the outgoing bubbles, the home screen none
      (( $(tail -5 $out/screen.csv | awk -F, 'NF == 4 && $2 > m { m = $2 } END { print m + 0 }') > 0.05 )) && break
      log "miss $a"; killapp
      (( try == 2 )) && { log "abort: $a did not open"; return 1 }
    done
    if [[ $2 == scroll ]]; then
      log "scroll $a round=$round start"
      log "scroll $a round=$round end $(./hubflick $hub 25 62 170 | tr '\n' ' ')"
      sleep 2
    fi
    killapp
  }
  local ok=1
  for round in 0 1 2 3 4; do
    for a in ${=order[round+1]}; do launch $a scroll || { ok=0; break 2 }; done
    (( round )) && for lap in 1 2; do for a in ${=order[round+1]}; do launch $a || { ok=0; break 3 }; done; done
  done
  log "end ok=$ok"
  kill -INT $rec; wait $rec 2> /dev/null
  log "recorder $(tail -1 $out/screen.rec.log)"
  (( ok ))
}

rest() {
  osascript -e 'tell application id "com.apple.dt.Devices" to quit'; sleep 5
  NOVIDEO=1 ./warm.sh 2>&1 | tee $out/metric.log
  ./idle.sh 2>&1 | tee $out/idle.log
  mv runs/warm-ff-* runs/idle-* $out/
}

for s in $@; do log "#### $s $(date '+%F %T')"; $s || exit 1; done
