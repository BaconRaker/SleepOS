# SleepOS — show sleepfetch in interactive shells
if [[ $- == *i* ]] && [[ -x /usr/local/bin/sleepfetch ]]; then
  sleepfetch
fi
