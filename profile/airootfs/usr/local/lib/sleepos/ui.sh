# shellcheck shell=bash
# SleepOS — GUI helpers for root-run scripts (services / timers).
# Finds the first logged-in user with a session bus and runs commands as them,
# with the right XDG_RUNTIME_DIR / D-Bus / Wayland env.
#
#   . /usr/local/lib/sleepos/ui.sh
#   sleepos_say "hello"

sleepos_ui_init() {
  UI_BUS=""; UI_UID=""; UI_USER=""; UI_WD=""
  for b in /run/user/*/bus; do
    [ -S "$b" ] || continue
    case "$b" in /run/user/0/*) continue ;; esac   # root's bus is not a desktop session
    UI_BUS=$b
    break
  done
  [ -n "$UI_BUS" ] || return 1
  UI_UID=${UI_BUS#/run/user/}
  UI_UID=${UI_UID%/bus}
  UI_USER=$(getent passwd "$UI_UID" 2>/dev/null | cut -d: -f1)
  [ -n "$UI_USER" ] || return 1
  for w in /run/user/"$UI_UID"/wayland-*; do
    [ -S "$w" ] || continue
    UI_WD=${w##*/}
    break
  done
  return 0
}

ui_run() {
  [ -n "${UI_UID:-}" ] || sleepos_ui_init || return 1
  runuser -u "$UI_USER" -- env \
    XDG_RUNTIME_DIR="/run/user/$UI_UID" \
    DBUS_SESSION_BUS_ADDRESS="unix:path=$UI_BUS" \
    ${UI_WD:+WAYLAND_DISPLAY="$UI_WD"} \
    "$@"
}

# Start a command in the user's session as a transient systemd unit
# (so it survives this service's cgroup being cleaned up).
ui_spawn() {
  [ -n "${UI_UID:-}" ] || sleepos_ui_init || return 1
  systemd-run --quiet --collect \
    --uid="$UI_UID" \
    --setenv=XDG_RUNTIME_DIR="/run/user/$UI_UID" \
    --setenv=DBUS_SESSION_BUS_ADDRESS="unix:path=$UI_BUS" \
    ${UI_WD:+--setenv=WAYLAND_DISPLAY="$UI_WD"} \
    "$@"
}

# Show a notification in the user's session (falls back to plain notify-send).
sleepos_say() {
  if command -v notify-send >/dev/null 2>&1; then
    ui_run notify-send -u critical -a SleepOS "SleepOS" "$1" 2>/dev/null || \
      notify-send -u critical -a SleepOS "SleepOS" "$1" 2>/dev/null
  fi
  echo "SleepOS: $1"
}
