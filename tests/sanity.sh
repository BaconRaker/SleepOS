#!/usr/bin/env bash
# SleepOS — sanity check.  Run inside the live ISO or an installed SleepOS:
#
#   bash tests/sanity.sh            (as the normal user)
#   sudo bash tests/sanity.sh       (checks everything incl. root-only files)
#
# For testing the repo itself without an image:
#
#   ROOT=profile/airootfs bash tests/sanity.sh
#
set -u
ROOT="${ROOT:-}"
pass=0; fail=0; skip=0

ok()   { pass=$((pass+1)); printf '  \033[32m✓\033[0m %s\n' "$1"; }
bad()  { fail=$((fail+1)); printf '  \033[31m✗\033[0m %s\n' "$1"; }
skipit() { skip=$((skip+1)); printf '  \033[33m–\033[0m %s (skipped)\n' "$1"; }
say()  { printf '\n\033[1;36m%s\033[0m\n' "$1"; }

have()  { [ -f "$ROOT$1" ]; }
exe()   { [ -f "$ROOT$1" ] && { [ -n "$ROOT" ] || [ -x "$ROOT$1" ]; }; }

say "Files & permissions"
for b in sleepfetch asmr-play sleepos-enroll sleepos-caffeine sleepos-status sleepos-doctor \
         hygiene-night hygiene-morning hygiene-uptime; do
  if exe "/usr/local/bin/$b"; then ok "bin $b"
  else bad "bin $b ($([ -f "$ROOT/usr/local/bin/$b" ] && echo 'not executable' || echo missing))"; fi
done
if have /usr/local/lib/sleepos/ui.sh; then ok "lib ui.sh"; else bad "lib ui.sh missing"; fi

say "Configuration"
if have /etc/hygiene.conf; then
  if bash -n "$ROOT/etc/hygiene.conf" 2>/dev/null; then ok "/etc/hygiene.conf parses"; else bad "/etc/hygiene.conf syntax error"; fi
else bad "/etc/hygiene.conf missing"; fi
if have /etc/sleepos/asmr.txt; then ok "/etc/sleepos/asmr.txt"; else bad "/etc/sleepos/asmr.txt missing"; fi
if have /etc/sleepos/nightlines.txt; then ok "/etc/sleepos/nightlines.txt"; else bad "/etc/sleepos/nightlines.txt missing"; fi
if have /etc/sleepos-release; then
  # shellcheck disable=SC1091
  v=$(. "$ROOT/etc/sleepos-release" 2>/dev/null && printf '%s' "${VERSION:-}")
  if [ -n "$v" ]; then ok "/etc/sleepos-release -> $v"; else bad "/etc/sleepos-release has no VERSION"; fi
else bad "/etc/sleepos-release missing"; fi

say "Script syntax (bash -n)"
for f in "$ROOT"/usr/local/bin/* "$ROOT/usr/local/lib/sleepos/ui.sh" "$ROOT/etc/profile.d/sleepos-slur.sh"; do
  [ -f "$f" ] || continue
  if bash -n "$f" 2>/dev/null; then ok "syntax $(basename "$f")"; else bad "syntax $(basename "$f")"; fi
done

say "systemd units"
for u in hygiene-night.timer hygiene-night.service hygiene-uptime.timer hygiene-uptime.service sleepos-live-home.service; do
  if have "/etc/systemd/system/$u"; then ok "unit $u"; else bad "unit $u"; fi
done
if [ -z "$ROOT" ] && command -v systemctl >/dev/null 2>&1; then
  if systemctl is-enabled hygiene-night.timer >/dev/null 2>&1; then ok "hygiene-night.timer enabled"; else bad "hygiene-night.timer not enabled"; fi
  if systemctl is-enabled hygiene-uptime.timer >/dev/null 2>&1; then ok "hygiene-uptime.timer enabled"; else bad "hygiene-uptime.timer not enabled"; fi
else
  skipit "systemd enable state"
fi

say "Desktop"
for d in sleepos-asmr sleepos-caffeine sleepos-fetch sleepos-status; do
  if have "/usr/share/applications/$d.desktop"; then ok "desktop $d"; else bad "desktop $d"; fi
done
if have /usr/share/icons/hicolor/scalable/apps/sleepos.svg; then ok "icon sleepos.svg"; else bad "icon sleepos.svg"; fi
if have /usr/share/sleepos/wallpaper.png; then ok "wallpaper installed"; else bad "wallpaper installed"; fi
if have /usr/share/sleepos/logo.svg; then ok "logo installed"; else bad "logo installed"; fi
if have /etc/xdg/autostart/sleepos-morning.desktop; then ok "morning autostart"; else bad "morning autostart"; fi
if have /usr/share/sddm/themes/breeze/theme.conf.user; then ok "sddm theme overlay"; else bad "sddm theme overlay"; fi
if have /etc/sddm.conf.d/10-autologin.conf; then ok "sddm autologin (live)"; else bad "sddm autologin (live)"; fi
if have /etc/sddm.conf.d/20-theme.conf; then ok "sddm theme conf"; else bad "sddm theme conf"; fi
if have /home/sleepy/.config/autostart/sleepos-wallpaper.desktop; then ok "live wallpaper autostart"; else bad "live wallpaper autostart"; fi

say "Shell integration"
if grep -qs sleepfetch "$ROOT"/home/*/.bashrc 2>/dev/null; then ok "sleepfetch in user .bashrc"; else bad "sleepfetch in user .bashrc"; fi
if have /etc/profile.d/sleepos-slur.sh; then ok "profile.d/sleepos-slur.sh"; else bad "profile.d/sleepos-slur.sh"; fi
if have /etc/bash.bashrc; then
  if grep -qs 'sleepos-slur\|slur' "$ROOT/etc/bash.bashrc"; then ok "bash.bashrc slur"; else bad "bash.bashrc slur"; fi
  if grep -qs 'hygiene\|sleepos' "$ROOT/etc/bash.bashrc"; then ok "bash.bashrc sleepos block"; fi
fi

say "Packages (live / installed)"
if [ -z "$ROOT" ] && command -v pacman >/dev/null 2>&1; then
  for p in playerctl kdialog libnotify mpv; do
    if pacman -Qq "$p" >/dev/null 2>&1; then ok "pkg $p"; else bad "pkg $p missing"; fi
  done
else
  skipit "pacman package check"
fi

printf '\n  %d passed, %d failed, %d skipped\n' "$pass" "$fail" "$skip"
[ "$fail" -eq 0 ]
