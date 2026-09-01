#!/usr/bin/env bash
# ~/.config/hypr/scripts/wallpaper.sh
# Called by Hyprland on workspace change via hyprland socket

function set_wallpaper() {
    local workspace=$1
    local paper=""

    case $workspace in
        1) paper="$HOME/wallpapers/aesthetic vocaloid pink blue.png";;
        2) paper="$HOME/wallpapers/purple pastel .jpg" ;;
        3) paper="$HOME/wallpapers/blue pixel like lofi.jpg" ;;
        4) paper="$HOME/wallpapers/dark blue forest pastel.jpg" ;;
        5) paper="$HOME/wallpapers/pink music loving with blue.jpg" ;;
        # workspaces 6-10 fall back to the default
        *) paper="$HOME/wallpapers/purple pastel .jpg" ;;
    esac

    hyprctl hyprpaper wallpaper ", $paper"
}

# listen to hyprland socket for workspace events
socat - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | \
while read -r line; do
    if [[ "$line" == workspacev2* ]]; then
        workspace="${line##*>>}"
        workspace="${workspace%%,*}"    # strip the ,1 part
        set_wallpaper "$workspace"
    fi
done
