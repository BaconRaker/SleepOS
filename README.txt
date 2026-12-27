SleepOS
=======
The distro that gets you to bed.

An Arch-based Linux distro with one opinion: your computer should look after
you. It wakes you up at 1 AM, it refuses to let you delete your root, and it
tells you the truth instead of "an unexpected error has occurred".


WHAT'S IN THE BOX
-----------------
* KDE Plasma 6 (Wayland) desktop
* "The 1 AM check"  - at 01:00, if nothing is playing: "It's 01:00 - time to
  sleep. Sleeping in 60 s." with [Sleep now] / [Wait, I'm awake] (60 s
  timeout = sleep). If music is playing: "Nice music - finish this track,
  then I'm turning off." When the track ends it asks "Still up?" (10 s) with
  [Sleep now] / [30 more minutes] - timeout = sleep. "30 more minutes" gives
  water/toilet advice, a random ASMR suggestion, starts asmr-play and comes
  back in 30 minutes. Before suspending it checks systemd-inhibit: if
  something holds a sleep/shutdown block (downloads, video, backups), it says
  so and comes back in 30 minutes. The bedtime goes to the sleep log.
* "Stay Up Tonight" - sleepos-caffeine (in the app menu as well) skips the 1 AM
  check for tonight; the flag in /run resets on reboot. --off / --status.
* "The morning check" - at login after you slept: "Good morning. Bed at 01:07
  (7 min past your 01:00 target). Slept about 6 h 20 m."
* asmr-play       - plays a random track from /usr/share/sleepos/asmr or
  ~/.local/share/sleepos/asmr (mp3/ogg/opus/flac/wav/m4a; needs mpv).
* "The grind check" - hourly; if the PC has been up for 5+ days it tells you
  to take a break.
* slur_mode        - honest error messages. Unknown command? "sleepos: womp
  womp. - command not found: sl". rm -rf / or ~/? "sleepos: no no. baby mode.
  sudo privileges: none." (Refused, nothing deleted.)
* sleepfetch       - your own fetch: moon ASCII art + system info + "Sleep at
  01:00:00 CET".
* Branding: night-sky wallpaper, crescent-moon logo, SleepOS SDDM theme,
  os-release, motd ("Go to sleep.").
* archinstall      - "Install SleepOS" in the application menu.
* sleepos-enroll   - copies all the above into an installed system.


REQUIREMENTS
------------
* A USB stick, 8 GB or more (the ISO is ~2.1 GB)
* A PC that boots UEFI or BIOS (both work)
* An internet connection during installation (archinstall downloads packages)
* A backup of anything you don't want to lose - installing wipes the disk


INSTALL - WRITING THE USB
-------------------------
Linux:
    sudo dd if=sleepos-<date>-x86_64.iso of=/dev/sdX bs=4M status=progress

Windows / macOS: use Balena Etcher or Rufus and pick the ISO.

Or test it without a USB: boot it in a VM (see "TEST IN A VM" below).


INSTALL - STEP BY STEP
----------------------
1. Boot the USB. The live desktop comes up as user "sleepy" (auto-login).
   The live language is English; keyboard be-latin1/azerty, timezone
   Europe/Brussels. Everything is configurable, see "SETTINGS".

2. Open the application menu -> "Install SleepOS"
   (runs archinstall in Konsole).

3. Follow the wizard:
   - Disk configuration: pick your disk -> best-effort default layout
     (your whole disk is wiped)
   - Main filesystem: ext4 (or btrfs if you want snapshots)
   - Bootloader: systemd-boot (UEFI) / GRUB (BIOS)
   - Profile / desktop: KDE Plasma (optional - if you skip it,
     sleepos-enroll will install it for you)
   - User account: "Add user" -> type your own name and password, tick sudo
   - Root password: set one
   - Timezone / keyboard: whatever you want
   - Install -> wait for it (it downloads packages; needs internet)

4. When it finishes, choose "Exit" - do NOT reboot from the installer yet.

5. In the live Konsole (the terminal you are in), run:

       sudo sleepos-enroll
       reboot

   sleepos-enroll finds the installed root partition, mounts it on /mnt, copies
   everything in, and unmounts it at the end. If several partitions qualify it
   lists them; then pass the right one: sudo sleepos-enroll /dev/nvme0n1p2
   (a partition or an already-mounted path works too).

   Fallback, by hand:

       lsblk
       sudo mount /dev/<root-partition> /mnt     (e.g. /dev/nvme0n1p2)
       sudo sleepos-enroll /mnt
       sudo umount /mnt
       reboot

   sleepos-enroll copies the sleep coach, slur_mode, sleepfetch, wallpaper,
   SDDM theme and branding into the installed system, enables the timers,
   installs anything missing (libnotify, kdialog, playerctl, KDE Plasma + SDDM if you
   skipped the profile), enables SDDM and sets the hostname to sleepos.

6. Unplug the USB stick. The PC boots from its hard drive.
   Log in at the SDDM login screen (the crescent-moon one) with your user.
   Welcome to SleepOS.


TEST IN A VM
------------
Live only:

    qemu-system-x86_64 -enable-kvm -m 4096 -smp 4 -machine q35 -cpu max -boot d \
      -cdrom sleepos-<date>-x86_64.iso \
      -device virtio-vga -netdev user,id=n0 -device virtio-net-pci,netdev=n0

To also test an install, attach a disk:

    qemu-img create -f qcow2 test.qcow2 20G
    qemu-system-x86_64 -enable-kvm -m 4096 -smp 4 -machine q35 -cpu max -boot d \
      -drive file=test.qcow2,if=virtio \
      -cdrom sleepos-<date>-x86_64.iso \
      -device virtio-vga -netdev user,id=n0 -device virtio-net-pci,netdev=n0

After installing + sleepos-enroll, boot the disk instead (drop -cdrom and
-boot d):

    qemu-system-x86_64 -enable-kvm -m 4096 -smp 4 -machine q35 -cpu max \
      -drive file=test.qcow2,if=virtio \
      -device virtio-vga -netdev user,id=n0 -device virtio-net-pci,netdev=n0


AFTER INSTALLING - DAILY USE
----------------------------
* sleepfetch runs in every Konsole and shows the next sleep check.
* Add your own ASMR audio: drop .mp3/.ogg/.opus/.flac into
      ~/.local/share/sleepos/asmr/     (or the system-wide
      /usr/share/sleepos/asmr/ with sudo)
  then:  asmr-play            (random track)
         asmr-play --list     (what it found)
         asmr-play --stop     (stop)
* Morning check by hand:  /usr/local/bin/hygiene-morning
* What is going on right now:  sleepos-status
* Kind lines at night live in /etc/sleepos/nightlines.txt (one per line)
* Everything okay? (checks timers, session, helpers, log, ASMR):  sleepos-doctor
  (version, timers, tonight's state, sleep block, last sleep + 7-day average,
  settings)
* sleepfetch shows "Slept 6h 20m · 7d avg 6h 45m" from the sleep history.
* Check the timers:  systemctl list-timers | grep hygiene
* Manual test:      edit the window in /etc/hygiene.conf first (env vars are
                    overridden by the file), then run the script:
                    sudo sed -i 's/^NIGHT_START=.*/NIGHT_START=0/; s/^NIGHT_END=.*/NIGHT_END=24/; s/^GRACE=.*/GRACE=5/; s/^ACTION=.*/ACTION=true/' /etc/hygiene.conf
                    sudo /usr/local/bin/hygiene-night
                    (reboot to undo, or set the values back)
* Type a command that doesn't exist -> see slur_mode answer:
      sl
* Try rm -rf /  -> refused with a slur line and nothing deleted.


SETTINGS - /etc/hygiene.conf
----------------------------
Edit with:  sudo nano /etc/hygiene.conf   (changes apply on the next run)

    NIGHT_START=1        hour (24h) the night check starts
    NIGHT_END=6          hour it stops
    GRACE=60             seconds to wait before acting, if nothing is playing
    ACTION=suspend       suspend | poweroff
    GRIND_DAYS=5         days of uptime before the break reminder
    MAX_MEDIA_WAIT=600   max seconds to wait for a playing track to finish
    SLUR_MODE=1          1 = honest error messages, 0 = normal boring ones
    ASMR_PROMPT=1        1 = ask "are you actually awake?" before sleeping
    ASMR_LIST=/etc/sleepos/asmr.txt   list of ASMR suggestions to print
    ASMR_DIR=/usr/share/sleepos/asmr  folder with ASMR audio for asmr-play
    ASMR_AUTOPLAY=1      1 = start asmr-play after you answer "yes, I'm awake"
    RECHECK_MIN=30       after "yes, I'm awake" ask again in this many minutes
    INHIBIT_CHECK=1      1 = respect systemd-inhibit sleep/shutdown blocks
    BED_TARGET=01:00     the bedtime the morning check measures against
    SLEEP_LOG=/var/log/sleepos-sleep.log   bedtime log
    NIGHTLINES=/etc/sleepos/nightlines.txt  kind lines for the dialog + good night
    COMPANY=0            1 = quiet "you're still up, that's fine, I'm here" while
                         sleepos-caffeine is on (max 2x per night)
    WIND_DOWN=0          1 = gentle notice an hour before NIGHT_START
    WAKE_ALARM=          e.g. 07:00 — the PC wakes itself from suspend at that
                         time (empty = off; needs RTC wake-from-suspend support)

Turn everything off:
    sudo systemctl disable --now hygiene-night.timer hygiene-uptime.timer

Contents of /etc/sleepos/asmr.txt are the sleep suggestions shown after
answering the "are you awake" prompt.


TROUBLESHOOTING
---------------
* Installation fails to download: no internet in the live session.
* SDDM shows the full name instead of your username:
      sudo usermod -c "yourname" yourname
* Wrong timezone after install:   sudo timedatectl set-timezone Europe/Brussels
* Wrong console keyboard:   edit /etc/vconsole.conf (KEYMAP=be-latin1)
* Booting with the USB still in boots the live image again: unplug it, or
  pick the disk in the firmware's one-time boot menu (F12/F11/Esc).
* After install, if boot fails: boot the USB again, mount the root partition,
  run sleepos-enroll again, unmount, reboot.

NOTE: in the LIVE image the user "sleepy" has passwordless sudo (convenience).
The installed system does not have that - it gets a clean /etc/sudoers, with
only the user you create in the installer.


WHAT IS WHERE (live / image)
----------------------------
    /usr/local/bin/hygiene-night      1 AM check
    /usr/local/bin/hygiene-morning    morning check (autostart at login)
    /usr/local/bin/hygiene-uptime     grind check
    /usr/local/bin/asmr-play          play a random ASMR track
    /usr/local/bin/sleepos-enroll     copy everything into an installed system
    /usr/local/bin/sleepos-status     what is SleepOS doing right now
    /usr/local/bin/sleepfetch         system info + art
    /usr/local/bin/slur               the honest error lines
    /usr/local/lib/sleepos/ui.sh      helper: show GUI as the logged-in user
    /etc/hygiene.conf                 settings
    /etc/sleepos/asmr.txt             ASMR suggestion list
    /usr/share/sleepos/asmr/          ASMR audio folder (drop files here)
    /etc/systemd/system/hygiene-*.{service,timer}
    /etc/xdg/autostart/sleepos-morning.desktop
    /usr/share/sleepos/               wallpaper.png, logo.svg

READ ALSO
---------
    README.md    developer notes: build with mkarchiso, profile layout, art


THE FINE PRINT
--------------
SleepOS is provided as-is, without warranty. You chose to download it.

SleepOS's own files (profile, scripts, art, docs) are licensed under the
PolyForm Noncommercial License 1.0.0 - see LICENSE. Use it, change it, share
it, but do not sell it. The packages inside the ISO keep their own licenses.
