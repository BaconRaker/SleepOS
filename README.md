<div align="center">

<img src="art/logo.png" alt="SleepOS logo" width="180">

# SleepOS

**The distro that gets you to bed.**

An Arch-based Linux distro with one opinion: your computer should look after you.

[![License: PolyForm Noncommercial](https://img.shields.io/badge/license-PolyForm%20Noncommercial%201.0.0-6f5bd8)](LICENSE)
[![Base: Arch Linux](https://img.shields.io/badge/base-Arch%20Linux-1793d1?logo=archlinux&logoColor=white)](https://archlinux.org)
[![Desktop: KDE Plasma 6](https://img.shields.io/badge/desktop-KDE%20Plasma%206-1d99f3?logo=kde&logoColor=white)](https://kde.org/plasma-desktop/)
[![Version](https://img.shields.io/badge/version-2026.12.27-8f7ae8)](../../releases)

[**Website**](https://sleepos.baconraker.workers.dev) · [**Download 2026.12.27**](https://pub-8e2d50a62d8f46e5a6605be3ae8d2522.r2.dev/sleepos-2026.12.27-x86_64.iso) · [Forum thread](https://bbs.archlinux.org/viewtopic.php?pid=2317187#p2317187)

<img src="art/wallpaper.png" alt="SleepOS wallpaper" width="720">

</div>

---

## Screenshots

<a href="art/screenshot-desktop.png"><img src="art/screenshot-desktop.png" alt="SleepOS live desktop with sleepfetch in Konsole" width="720"></a>

<a href="art/screenshot-wallpaper.png"><img src="art/screenshot-wallpaper.png" alt="SleepOS wallpaper" width="720"></a>

---

## Why a distro and not a script?

Because defaults are the product. Everything in SleepOS could be assembled on stock Arch from the wiki in an evening — and nobody does. The distro ships with the bedtime check already on, a wallpaper that's dark for a reason, honest error messages, and one human-readable file (`/etc/hygiene.conf`) to change any of it. Turn the timers off and it's just Arch with a moon.

---

## What's in the box

| | |
|---|---|
| 🌙 **The 1 AM check** | At 01:00: *"It's 01:00 — time to sleep. Sleeping in 60 s."* with **[Sleep now] / [Wait, I'm awake]** (timeout = sleep). If music is playing: *"Nice music — finish this track, then I'm turning off."*, then *"Still up?"* with **[Sleep now] / [30 more minutes]**. *30 more minutes* → water/toilet advice, a random ASMR suggestion, `asmr-play`, and it comes back in 30 min. Before suspending it checks `systemd-inhibit` — a held sleep/shutdown block (downloads, video) postpones the check by 30 min. |
| 🌅 **The morning check** | At login after you slept: *"Good morning. Bed at 01:07 (7 min past your 01:00 target). Slept about 6 h 20 m."* Bedtimes go to `/var/log/sleepos-sleep.log`, the last night shows up in sleepfetch. |
| 🎧 **asmr-play** | Plays a random track from `/usr/share/sleepos/asmr/` or `~/.local/share/sleepos/asmr/` (mp3/ogg/opus/flac/wav/m4a). When you answer *"Are you actually awake?"* with yes, SleepOS starts one for you. |
| ☕ **Stay Up Tonight** | `sleepos-caffeine` (also in the app menu) skips tonight's 1 AM check — resets on reboot. `--off` / `--status`. |
| 🩺 **sleepos-doctor** | "Is everything okay?" — checks timers, session reachability, helpers (kdialog, playerctl, notify-send, mpv), ASMR folder, sleep log and caffeine in one list with ✓/✗ and a hint for each problem. |
| 🌙 **Night lines** | The 1 AM dialog and the good-night line pick a kind sentence from `/etc/sleepos/nightlines.txt` — *"nothing out here is worth losing tomorrow for."* Add your own. |
| 🌙 **Stay-up company** | `COMPANY=1`: while `sleepos-caffeine` is on, a quiet *"you're still up — that's fine, I'm here"* at most twice a night. |
| 🌙 **Wind down** | `WIND_DOWN=1`: one gentle notice an hour before bedtime — *"maybe close the tab you're not reading."* |
| ⏰ **Wake alarm** | `WAKE_ALARM=07:00` (empty = off): before suspending, `hygiene-night` sets the RTC wakealarm so the PC wakes itself. Needs an RTC that supports wake-from-suspend — fails silently otherwise. |
| 📊 **sleepos-status** | One screen: version, timers and their next run, tonight's state, any sleep block, last sleep with 7-day average, settings. |
| 📈 **7-day average** | The morning check and sleepfetch show `7d avg 6h 45m` from the sleep history (`~/.local/state/sleepos/sleep.log`); `sleepos-status` draws it as an ASCII bar graph (█ = 25 min, full bar = 10 h). |
| 🖥️ **App menu entries** | *SleepOS Info* (sleepfetch), *SleepOS Status* (`sleepos-status`), *SleepOS ASMR*, *Stay Up Tonight* — all with the crescent-moon icon |
| ⏳ **The grind check** | Hourly. If the PC has been up 5+ days, it tells you to take a break. |
| 💬 **slur_mode** | Honest error messages instead of `an unexpected error has occurred`:<br>`sl` → *"sleepos: womp womp. — command not found: sl"*<br>`rm -rf /` → *"sleepos: no no. baby mode. sudo privileges: none."* (refused, nothing deleted) |
| 🌌 **sleepfetch** | Your own fetch: moon ASCII art + system info + **"Sleep at 01:00:00 CET"**. |
| 🎨 **Branding** | Night-sky wallpaper, crescent-moon logo, SleepOS SDDM theme, `os-release`, motd — *"Go to sleep."* |
| 📦 **"Install SleepOS"** | archinstall right in the application menu: your user, your password, your disk. |
| 🧹 **sleepos-enroll** | After the installer: **one command** — finds and mounts the new root, copies the sleep coach, slur_mode, sleepfetch, branding into it and fills in anything missing. |

## Install in short

1. Write the ISO to a USB stick (8 GB+): `sudo dd if=sleepos-*.iso of=/dev/sdX bs=4M status=progress`
2. Boot it → live Plasma, logged in as `sleepy`.
3. Menu → **Install SleepOS** → pick your disk, ext4, bootloader, **your own user and password**. (Needs internet.)
4. When it finishes choose **Exit** (not reboot), then in the Konsole:

   ```bash
   sudo sleepos-enroll
   reboot
   ```

   `sleepos-enroll` finds the installed root partition itself, mounts it, copies
   SleepOS in, and unmounts when it's done. If it finds more than one
   candidate it lists them: `sudo sleepos-enroll /dev/nvme0n1p2` (or the mount
   point) works too.

   <details><summary>Fallback — do it by hand</summary>

   ```bash
   lsblk
   sudo mount /dev/<root-partition> /mnt     # e.g. /dev/nvme0n1p2
   sudo sleepos-enroll /mnt
   sudo umount /mnt
   reboot
   ```
   </details>

5. **Unplug the USB.** Log in at the crescent-moon SDDM screen. You're in SleepOS.

The full guide — settings, troubleshooting, VM testing — is in [README.txt](README.txt).

## Settings — `/etc/hygiene.conf`

```conf
NIGHT_START=1        # hour (24h) the night check starts
NIGHT_END=6          # hour it stops
GRACE=60             # seconds to wait before acting, when nothing is playing
ACTION=suspend       # suspend | poweroff
GRIND_DAYS=5         # days of uptime before the break reminder
MAX_MEDIA_WAIT=600   # max seconds to wait for a playing track to finish
SLUR_MODE=1          # 1 = honest error messages, 0 = boring ones
ASMR_PROMPT=1        # 1 = ask "are you actually awake?" before sleeping
ASMR_DIR=/usr/share/sleepos/asmr   # folder with ASMR audio for asmr-play
ASMR_AUTOPLAY=1      # 1 = start asmr-play after you answer "yes, I'm awake"
RECHECK_MIN=30       # after "yes I'm awake", ask again in this many minutes
INHIBIT_CHECK=1      # 1 = respect systemd-inhibit sleep/shutdown blocks
NIGHTLINES=/etc/sleepos/nightlines.txt  # kind lines for the 1 AM dialog + good night
COMPANY=0            # 1 = while sleepos-caffeine is on, a quiet "I'm here" (max 2x/night)
WIND_DOWN=0          # 1 = gentle notice an hour before NIGHT_START
WAKE_ALARM=          # e.g. WAKE_ALARM=07:00 — RTC wake alarm before suspending (off)
BED_TARGET=01:00     # the bedtime the morning check measures against
SLEEP_LOG=/var/log/sleepos-sleep.log
ASMR_LIST=/etc/sleepos/asmr.txt
```

Turn it all off: `sudo systemctl disable --now hygiene-night.timer hygiene-uptime.timer`

## Project layout

```
profile/          archiso profile (the distro)
  airootfs/       files that end up in the image
  packages.x86_64 packages included in the live image
art/              logo.svg, logo.png, wallpaper.svg, wallpaper.png
README.txt        full user guide
DEVNOTES.md       developer notes (how it's built)
LICENSE           PolyForm Noncommercial 1.0.0
```

## Build from source

```bash
sudo pacman -S archiso
sudo mkarchiso -v -w work -o out ./profile
```

## VM quick-test

```bash
qemu-system-x86_64 -enable-kvm -m 4096 -smp 4 -machine q35 -cpu max -boot d \
  -cdrom sleepos-2026.12.21-x86_64.iso \
  -device virtio-vga -netdev user,id=n0 -device virtio-net-pci,netdev=n0
```

## License

[PolyForm Noncommercial 1.0.0](LICENSE) — use it, change it, share it, **don't sell it**.
The packages inside the ISO keep their own licenses.

<div align="center">
<sub>Made with attitude, and one honest machine. · Go to sleep.</sub>
</div>
