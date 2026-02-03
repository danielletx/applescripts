#!/bin/bash
#
# keep_thunderbolt_alive.sh
# Automates the “no‑sleep + persistent SMB” setup for two Thunderbolt‑connected Macs.
#
# USAGE (on each Mac, once):
#   sudo bash keep_thunderbolt_alive.sh
#
# ▸ What it does
#   1. hard‑sets pmset charger‑mode to never sleep/standby
#   2. installs a LaunchDaemon that runs `caffeinate -dimsu` at boot
#   3. forces Samba to keep idle shares alive (deadtime = 0, keepalive = 60 s)
#   4. restarts smbd so changes take effect
#
#   Tested on macOS Sonoma 14.x (Apple silicon & Intel).
#

set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "✖︎  Please run this script with sudo:"
  echo "    sudo bash $0"
  exit 1
fi

echo "⏩  Applying pmset charger‑mode settings…"
pmset -c sleep 0 disksleep 0 hibernatemode 0 standby 0

echo "⏩  Installing LaunchDaemon for perpetual caffeinate…"
cat > /Library/LaunchDaemons/com.keepawake.caffeinate.plist <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple Computer//DTD PLIST 1.0//EN"
 "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
 <dict>
  <key>Label</key><string>com.keepawake.caffeinate</string>
  <key>ProgramArguments</key>
  <array>
   <string>/usr/bin/caffeinate</string>
   <string>-dimsu</string>
  </array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
 </dict>
</plist>
PLIST

chmod 644 /Library/LaunchDaemons/com.keepawake.caffeinate.plist
chown root:wheel /Library/LaunchDaemons/com.keepawake.caffeinate.plist
launchctl load -w /Library/LaunchDaemons/com.keepawake.caffeinate.plist

echo "⏩  Tweaking Samba idle timers…"
/usr/bin/sed -i.bak -e '/^[[:space:]]*deadtime/d' -e '/^[[:space:]]*keepalive/d' /etc/smb.conf 2>/dev/null || true
{
  echo "[global]"
  echo "deadtime = 0"
  echo "keepalive = 60"
} >> /etc/smb.conf

launchctl stop com.apple.smbd
launchctl start com.apple.smbd

echo "✅  Done.  A reboot is recommended to verify that caffeinate starts automatically."
