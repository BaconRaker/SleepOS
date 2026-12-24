#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="sleepos"
iso_label="SLEEPOS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="SleepOS <https://example.invalid>"
iso_application="SleepOS live"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="arch"
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86,arm64' '-b' '1M' '-Xdict-size' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
kernel_params_aarch64="clk_ignore_unused pd_ignore_unused arm64.nopauth"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/Installation_guide"]="0:0:755"
  ["/usr/local/bin/livecd-sound"]="0:0:755"
  ["/usr/local/bin/hygiene-night"]="0:0:755"
  ["/usr/local/bin/hygiene-uptime"]="0:0:755"
  ["/usr/local/bin/sleepos-enroll"]="0:0:755"
  ["/usr/local/bin/slur"]="0:0:755"
  ["/usr/local/bin/sleepfetch"]="0:0:755"
  ["/usr/local/bin/hygiene-morning"]="0:0:755"
  ["/usr/local/bin/asmr-play"]="0:0:755"
  ["/usr/local/bin/sleepos-caffeine"]="0:0:755"
  ["/usr/local/bin/sleepos-status"]="0:0:755"
  ["/usr/local/bin/sleepos-doctor"]="0:0:755"
  ["/home/sleepy"]="1000:1000:750"
  ["/etc/sudoers.d/10-installer"]="0:0:440"
)
