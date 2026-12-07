# start_rec <base> <seconds>   Starts the screen recorder on <base>.mov / <base>.csv and checks that frames arrive:
# started right after another recording stopped, it sometimes gets no picture from the phone. Sets $rec (its pid).
start_rec() {
  for try in 1 2 3 4 5; do
    ./screenrec $1.mov $1.csv $2 > $1.rec.log 2>&1 & rec=$!
    sleep 3
    [[ -f $1.csv && $(wc -l < $1.csv) -gt 1 ]] && return 0
    kill -INT $rec 2>/dev/null; wait $rec 2>/dev/null; sleep 5
  done
  echo "no picture from the phone after 5 tries: $1" >&2; return 1
}
