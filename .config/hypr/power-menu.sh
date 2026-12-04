#!/usr/bin/env bash

ICON_LOCK=""
ICON_SUSPEND="⏾"
ICON_LOGOUT="⇥"
ICON_REBOOT="⟳"
ICON_SHUTDOWN="⏻"
ICON_NIGHTMODE="☯"

OPTIONS="${ICON_LOCK}  Lock
${ICON_SUSPEND}  Suspend
${ICON_LOGOUT}  Logout
${ICON_REBOOT}  Reboot
${ICON_SHUTDOWN}  Shutdown
${ICON_NIGHTMODE} Nightmode"

CHOICE=$(echo "$OPTIONS" | wofi --dmenu \
  --prompt "Power" \
  --width 320 \
  --height 280 \
  --location center \
  --style ~/.config/wofi/powermenu.css \
  --cache-file /dev/null)

case "$CHOICE" in
*Lock)
  hyprlock
  ;;
*Suspend)
  systemctl suspend
  ;;
*Logout)
  hyprctl dispatch exit
  ;;
*Reboot)
  systemctl reboot
  ;;
*Shutdown)
  systemctl poweroff
  ;;
*Nightmode)
  hyprsunset -t 2500
  pkill hyprsunset
  ;;
*)
  exit 0
  ;;
esac
