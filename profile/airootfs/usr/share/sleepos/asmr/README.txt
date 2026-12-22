SleepOS ASMR folder
====================

Drop your ASMR audio here and `asmr-play` will pick a random one:

    /usr/share/sleepos/asmr/           system-wide (requires sudo to add files)
    ~/.local/share/sleepos/asmr/       just you (mkdir -p first)

Supported: .mp3 .ogg .oga .opus .flac .wav .m4a

Usage:
    asmr-play              play a random track (needs mpv)
    asmr-play --list       show what it found
    asmr-play --stop       stop playback

When the 1 AM check asks "Are you actually awake?" and you answer yes,
SleepOS will start a random track from here automatically
(disable with ASMR_AUTOPLAY=0 in /etc/hygiene.conf).
