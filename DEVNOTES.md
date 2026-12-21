# SleepOS (working name)

An Arch-based live/install image with one opinion: **the machine looks after you.**

Two hooks, both in `profile/airootfs/`:

- `usr/local/bin/hygiene-night` — runs from `hygiene-night.timer` at 01:00. If media is
  playing (MPRIS), it waits for the track to finish, then suspends/powers off.
  Otherwise it gives `GRACE` seconds and acts.
- `usr/local/bin/hygiene-uptime` — runs hourly from `hygiene-uptime.timer`; if uptime
  ≥ `GRIND_DAYS` days, it tells you to take a break.

Both read `/etc/hygiene.conf`.

## Build

```bash
mkdir -p work out
sudo mkarchiso -v -w work -o out ./profile
```

`mkarchiso` needs root. Output: `out/sleepos-*.iso`.

## Test

```bash
install -y qemu-desktop          # qemu is not installed on this machine yet
run_archiso -i out/sleepos-*.iso
```

## Post-install (after archinstall)

archinstall installs a clean Arch + Plasma; the hygiene files exist only in the live
image. After the installer finishes, in the live terminal:

```bash
sudo mount /dev/<root-partition> /mnt     # if not already mounted
sudo sleepos-enroll /mnt
sudo umount /mnt
reboot
```

`sleepos-enroll` copies `hygiene.conf`, the scripts, the units, slur_mode,
branding/art/sleepfetch, sets the user's wallpaper autostart + bashrc, and via
`arch-chroot` makes sure `libnotify`, `playerctl` and (if missing) KDE Plasma +
sddm are installed, sddm is enabled, and the hostname is `sleepos` instead of
`archlinux`.

## slur_mode + ASMR prompt

- `SLUR_MODE=1` in `/etc/hygiene.conf` → `/etc/profile.d/sleepos-slur.sh` makes
  "command not found" and a blocked `rm -rf /` (or `~/`, or a top-level dir) print
  an honest line from `/usr/local/bin/slur`.
- `ASMR_PROMPT=1` → `hygiene-night` asks "Are you actually awake?" via `kdialog`
  with a 10 s timeout; answering yes shows the water/toilet advice plus a random
  suggestion from `/etc/sleepos/asmr.txt`.

## Art + branding

- `art/wallpaper.svg` → `art/wallpaper.png` (1920x1080, rendered with rsvg-convert);
  shipped at `/usr/share/sleepos/wallpaper.png`
- `art/logo.svg` → `/usr/share/sleepos/logo.svg`
- `etc/os-release` (NAME=SleepOS, ID=sleepos, ID_LIKE=arch), `etc/issue`, `etc/motd`
- SDDM: `usr/share/sddm/themes/breeze/theme.conf.user` sets background + logo
- Plasma: `home/sleepy/.config/autostart/sleepos-wallpaper.desktop` runs
  `plasma-apply-wallpaperimage /usr/share/sleepos/wallpaper.png` at login

## License

PolyForm Noncommercial 1.0.0 — see `LICENSE` (covers profile, scripts, art,
docs; the packages inside the ISO keep their own licenses). Free to use,
change and share, not to sell.
