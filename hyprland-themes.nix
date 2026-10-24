{ config, pkgs, lib, ... }:

let
  themes = {
    void = {
      hyprland = ''
        $GAPS_IN = 8
        $GAPS_OUT = 6
        $COLOR_ACTIVE_BORDER = 0xa8e6ccee
        $COLOR_INACTIVE_BORDER = 0x2a2b3daa
        $ROUNDING = 14
        $COLOR_SHADOW = 0x00000088
        $BLUR_VIBRANCY = 0.2
        $COLOR_BG = 0x13141c
      '';
      waybar-css = ''
        @define-color bg #13141c;
        @define-color text #e0e0e0;
        @define-color text-dim #6b6c7e;
        @define-color accent #a8e6cf;
        @define-color selected #ff8b94;
        @define-color cream #dcedc1;
        @define-color line #2a2b3d;
      '';
      css = ''
        @define-color bg #13141c;
        @define-color fg #e0e0e0;
        @define-color border #2a2b3d;
        @define-color accent #a8e6cf;
        @define-color module-bg #1a1b26;
        @define-color selected #ff8b94;
        @define-color entry-bg #1a1b26;
        @define-color gray #6b6c7e;
      '';
      kitty = ''
        allow_remote_control yes
        listen_on unix:/tmp/kitty
        background #13141c
        foreground #e0e0e0
        selection_background #2a2b3d
        selection_foreground #e0e0e0
        color0 #1a1b26
        color8 #4a4b5d
        color1 #ff8b94
        color9 #ff8b94
        color2 #a8e6cf
        color10 #a8e6cf
        color3 #dcedc1
        color11 #dcedc1
        color4 #87ceeb
        color12 #87ceeb
        color5 #dda0dd
        color13 #dda0dd
        color6 #98fb98
        color14 #98fb98
        color7 #6b6c7e
        color15 #e0e0e0
      '';
      fastfetch = ''
        {
          "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/master/doc/json_schema.json",
          "logo": { "source": "/home/nyxie/wallpapers/fastfetch-void.png", "height": 18 },
          "display": { "separator": " : " },
          "modules": [
            { "type": "custom", "format": "{##2f3041}      ˚  ｡˚  {##a8e6cf}❀ {##2f3041} ˚｡⋆  ˚{#}" },
            { "type": "custom", "format": "{##2f3041}  ╭───────  ⋆☆⋅⋆ ────── {##a8e6cf}◌{##2f3041} ────── ⋆⋅☆⋅ ───────╮{#}" },
            { "type": "os", "key": " {##a8e6cf}♡{##e0e0e0} OS", "keyColor": "38;2;168;230;207" },
            { "type": "kernel", "key": " {##a8e6cf}♡{##e0e0e0} Kernel", "keyColor": "38;2;168;230;207" },
            { "type": "packages", "key": " {##a8e6cf}♡{##e0e0e0} Packages", "keyColor": "38;2;168;230;207" },
            { "type": "wm", "key": " {##a8e6cf}♡{##e0e0e0} WM", "keyColor": "38;2;168;230;207" },
            { "type": "terminal", "key": " {##a8e6cf}♡{##e0e0e0} Terminal", "keyColor": "38;2;168;230;207" },
            { "type": "custom", "format": "{##2f3041}  ╰─⊹⊱──────⋆⋅☆⋅⋆─────── {##dda0dd}✧{##2f3041} ─────⋆⋅☆⋆─────⊰⊹─╯{#}" },
            "break",
            { "type": "cpu", "key": " {##a8e6cf}♡{##e0e0e0} CPU", "keyColor": "38;2;168;230;207" },
            { "type": "gpu", "key": " {##a8e6cf}♡{##e0e0e0} GPU", "keyColor": "38;2;168;230;207" },
            { "type": "memory", "key": " {##a8e6cf}♡{##e0e0e0} Memory", "keyColor": "38;2;168;230;207" },
            { "type": "disk", "key": " {##a8e6cf}♡{##e0e0e0} Disk", "keyColor": "38;2;168;230;207" },
            { "type": "custom", "format": "{##2f3041}  ╰──────────────────── {##a8e6cf}𑁍{##2f3041} ────────────────────╯{#}" },
            "break",
            { "type": "colors", "symbol": "circle", "paddingLeft": 8 }
          ]
        }
      '';
      wallpaper = "/home/nyxie/wallpapers/black-hole.png";
    };

    citypop = {
      hyprland = ''
        $GAPS_IN = 10
        $GAPS_OUT = 8
        $COLOR_ACTIVE_BORDER = 0x39c5bbee
        $COLOR_ACTIVE_BORDER_2 = 0x7aa2f7ee
        $COLOR_INACTIVE_BORDER = 0x292e42aa
        $ROUNDING = 0
        $COLOR_SHADOW = 0x00000088
        $BLUR_VIBRANCY = 0.25
        $CURSOR_THEME = miku-cursor-linux
        $COLOR_BG = 0x1a1b26
      '';
      waybar-css = ''
        @define-color bg #1a1b26;
        @define-color text #c0caf5;
        @define-color text-dim #565f89;
        @define-color accent #39c5bb;
        @define-color selected #f7768e;
        @define-color cream #7aa2f7;
        @define-color line #292e42;
      '';
      css = ''
        @define-color bg #1a1b26;
        @define-color fg #c0caf5;
        @define-color border #292e42;
        @define-color accent #39c5bb;
        @define-color module-bg #24283b;
        @define-color selected #f7768e;
        @define-color entry-bg #24283b;
        @define-color gray #565f89;
      '';
      kitty = ''
        allow_remote_control yes
        listen_on unix:/tmp/kitty
        background #1a1b26
        foreground #c0caf5
        selection_background #292e42
        selection_foreground #c0caf5
        color0 #24283b
        color8 #414868
        color1 #f7768e
        color9 #f7768e
        color2 #39c5bb
        color10 #39c5bb
        color3 #7aa2f7
        color11 #7aa2f7
        color4 #7aa2f7
        color12 #7aa2f7
        color5 #bb9af7
        color13 #bb9af7
        color6 #39c5bb
        color14 #39c5bb
        color7 #565f89
        color15 #c0caf5
      '';
      fastfetch = ''
        {
          "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/master/doc/json_schema.json",
          "logo": { "source": "/home/nyxie/wallpapers/fastfetch-citypop.png", "height": 18 },
          "display": { "separator": " : " },
          "modules": [
            { "type": "custom", "format": "{##292e42}      ˚  ⋆｡˚  {##39c5bb}❀ {##292e42} ˚｡⋆  ˚{#}" },
            { "type": "custom", "format": "{##292e42}  ╭───────  ⋆⋅☆⋅⋆ ────── {##39c5bb}◌{##292e42} ────── ⋅☆⋅⋆ ──────╮{#}" },
            { "type": "os", "key": " {##39c5bb}♡{##c0caf5} OS", "keyColor": "38;2;57;197;187" },
            { "type": "kernel", "key": " {##39c5bb}♡{##c0caf5} Kernel", "keyColor": "38;2;57;197;187" },
            { "type": "packages", "key": " {##39c5bb}♡{##c0caf5} Packages", "keyColor": "38;2;57;197;187" },
            { "type": "wm", "key": " {##39c5bb}♡{##c0caf5} WM", "keyColor": "38;2;57;197;187" },
            { "type": "terminal", "key": " {##39c5bb}♡{##c0caf5} Terminal", "keyColor": "38;2;57;197;187" },
            { "type": "custom", "format": "{##292e42}  ╰─⊹⊱──────⋆☆⋅⋆─────── {##f7768e}✧{##292e42} ──────⋆⋅☆⋅─────⊰⊹─╯{#}" },
            "break",
            { "type": "cpu", "key": " {##39c5bb}♡{##c0caf5} CPU", "keyColor": "38;2;57;197;187" },
            { "type": "gpu", "key": " {##39c5bb}♡{##c0caf5} GPU", "keyColor": "38;2;57;197;187" },
            { "type": "memory", "key": " {##39c5bb}♡{##c0caf5} Memory", "keyColor": "38;2;57;197;187" },
            { "type": "disk", "key": " {##39c5bb}♡{##c0caf5} Disk", "keyColor": "38;2;57;197;187" },
            { "type": "custom", "format": "{##292e42}  ╰──────────────────── {##39c5bb}𑁍{##292e42} ────────────────────{#}" },
            "break",
            { "type": "colors", "symbol": "circle", "paddingLeft": 8 }
          ]
        }
      '';
      wallpaper = "/home/nyxie/wallpapers/vocaloid.png";
    };

    earth = {
      hyprland = ''
        $GAPS_IN = 10
        $GAPS_OUT = 8
        $COLOR_ACTIVE_BORDER = 0x8fbc8fee
        $COLOR_INACTIVE_BORDER = 0x4a5d4aaa
        $ROUNDING = 14
        $COLOR_SHADOW = 0x00000055
        $BLUR_VIBRANCY = 0.2
        $COLOR_BG = 0x2b2d25
      '';
      waybar-css = ''
        @define-color bg #2b2d25;
        @define-color text #f0f4e8;
        @define-color text-dim #8f9e8a;
        @define-color accent #8fbc8f;
        @define-color selected #8b7355;
        @define-color cream #fdfbf7;
        @define-color line #4a5d4a;
      '';
      css = ''
        @define-color bg #2b2d25;
        @define-color fg #f0f4e8;
        @define-color border #4a5d4a;
        @define-color accent #8fbc8f;
        @define-color module-bg #363930;
        @define-color selected #8b7355;
        @define-color entry-bg #363930;
        @define-color gray #8f9e8a;
      '';
      kitty = ''
        allow_remote_control yes
        listen_on unix:/tmp/kitty
        background #2b2d25
        foreground #f0f4e8
        selection_background #4a5d4a
        selection_foreground #f0f4e8
        color0 #363930
        color8 #5c635a
        color1 #8b7355
        color9 #8b7355
        color2 #8fbc8f
        color10 #8fbc8f
        color3 #fdfbf7
        color11 #fdfbf7
        color4 #6b8e6b
        color12 #6b8e6b
        color5 #9c8470
        color13 #9c8470
        color6 #8fbc8f
        color14 #8fbc8f
        color7 #8f9e8a
        color15 #f0f4e8
      '';
      fastfetch = ''
        {
          "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/master/doc/json_schema.json",
          "logo": { "source": "/home/nyxie/wallpapers/fastfetch-earth.png", "height": 18 },
          "display": { "separator": " : " },
          "modules": [
            { "type": "custom", "format": "{##4a5d4a}      ˚  ⋆｡˚  {##8fbc8f}❀ {##4a5d4a} ˚｡⋆  ˚{#}" },
            { "type": "custom", "format": "{##4a5d4a}  ╭───────  ⋆⋅☆⋅⋆ ────── {##8fbc8f}◌{##4a5d4a} ────── ⋅☆⋅⋆ ──────╮{#}" },
            { "type": "os", "key": " {##8fbc8f}♡{##f0f4e8} OS", "keyColor": "38;2;143;188;143" },
            { "type": "kernel", "key": " {##8fbc8f}♡{##f0f4e8} Kernel", "keyColor": "38;2;143;188;143" },
            { "type": "packages", "key": " {##8fbc8f}♡{##f0f4e8} Packages", "keyColor": "38;2;143;188;143" },
            { "type": "wm", "key": " {##8fbc8f}♡{##f0f4e8} WM", "keyColor": "38;2;143;188;143" },
            { "type": "terminal", "key": " {##8fbc8f}♡{##f0f4e8} Terminal", "keyColor": "38;2;143;188;143" },
            { "type": "custom", "format": "{##4a5d4a}  ─⊹⊱──────⋅☆⋅⋆─────── {##8b7355}{##4a5d4a} ──────⋆⋅☆⋅⋆─────⊰⊹─╯{#}" },
            "break",
            { "type": "cpu", "key": " {##8fbc8f}♡{##f0f4e8} CPU", "keyColor": "38;2;143;188;143" },
            { "type": "gpu", "key": " {##8fbc8f}♡{##f0f4e8} GPU", "keyColor": "38;2;143;188;143" },
            { "type": "memory", "key": " {##8fbc8f}♡{##f0f4e8} Memory", "keyColor": "38;2;143;188;143" },
            { "type": "disk", "key": " {##8fbc8f}♡{##f0f4e8} Disk", "keyColor": "38;2;143;188;143" },
            { "type": "custom", "format": "{##4a5d4a}  ╰──────────────────── {##8fbc8f}𑁍{##4a5d4a} ────────────────────╯{#}" },
            "break",
            { "type": "colors", "symbol": "circle", "paddingLeft": 8 }
          ]
        }
      '';
      wallpaper = "/home/nyxie/wallpapers/flower.png";
    };

    pastel = {
      hyprland = ''
        $GAPS_IN = 12
        $GAPS_OUT = 10
        $COLOR_ACTIVE_BORDER = 0xec4899ee
        $COLOR_INACTIVE_BORDER = 0xe9d5ffaa
        $ROUNDING = 20
        $COLOR_SHADOW = 0x00000022
        $BLUR_VIBRANCY = 0.1
        $COLOR_BG = 0xfce7f3
      '';
      waybar-css = ''
        @define-color bg #fce7f3;
        @define-color text #4a4e69;
        @define-color text-dim #9ca3af;
        @define-color accent #ec4899;
        @define-color selected #a855f7;
        @define-color cream #fdf2f8;
        @define-color line #fbcfe8;
      '';
      css = ''
        @define-color bg #fce7f3;
        @define-color fg #4a4e69;
        @define-color border #fbcfe8;
        @define-color accent #ec4899;
        @define-color module-bg #fdf2f8;
        @define-color selected #a855f7;
        @define-color entry-bg #fdf2f8;
        @define-color gray #9ca3af;
      '';
      kitty = ''
        allow_remote_control yes
        listen_on unix:/tmp/kitty
        background #fce7f3
        foreground #4a4e69
        selection_background #fbcfe8
        selection_foreground #4a4e69
        color0 #fdf2f8
        color8 #e9d5ff
        color1 #ec4899
        color9 #db2777
        color2 #a855f7
        color10 #9333ea
        color3 #f472b6
        color11 #f472b6
        color4 #8b5cf6
        color12 #7c3aed
        color5 #d8b4fe
        color13 #c084fc
        color6 #f9a8d4
        color14 #f472b6
        color7 #9ca3af
        color15 #4a4e69
      '';
      fastfetch = ''
        {
          "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/master/doc/json_schema.json",
          "logo": { "source": "/home/nyxie/wallpapers/fastfetch-pastel.png", "height": 18 },
          "display": { "separator": " : " },
          "modules": [
            { "type": "custom", "format": "{##fbcfe8}      ˚  ⋆｡˚  {##ec4899}❀ {##fbcfe8} ˚｡⋆  ˚{#}" },
            { "type": "custom", "format": "{##fbcfe8}  ╭───────  ⋆⋅☆⋅⋆ ────── {##ec4899}◌{##fbcfe8} ────── ⋆☆⋅⋆ ───────╮{#}" },
            { "type": "os", "key": " {##ec4899}♡{##4a4e69} OS", "keyColor": "38;2;236;72;153" },
            { "type": "kernel", "key": " {##ec4899}♡{##4a4e69} Kernel", "keyColor": "38;2;236;72;153" },
            { "type": "packages", "key": " {##ec4899}♡{##4a4e69} Packages", "keyColor": "38;2;236;72;153" },
            { "type": "wm", "key": " {##ec4899}♡{##4a4e69} WM", "keyColor": "38;2;236;72;153" },
            { "type": "terminal", "key": " {##ec4899}♡{##4a4e69} Terminal", "keyColor": "38;2;236;72;153" },
            { "type": "custom", "format": "{##fbcfe8}  ╰─⊹⊱──────⋆⋅☆⋅─────── {##a855f7}✧{##fbcfe8} ─────⋆⋅☆⋆─────⊰⊹─╯{#}" },
            "break",
            { "type": "cpu", "key": " {##ec4899}♡{##4a4e69} CPU", "keyColor": "38;2;236;72;153" },
            { "type": "gpu", "key": " {##ec4899}♡{##4a4e69} GPU", "keyColor": "38;2;236;72;153" },
            { "type": "memory", "key": " {##ec4899}♡{##4a4e69} Memory", "keyColor": "38;2;236;72;153" },
            { "type": "disk", "key": " {##ec4899}♡{##4a4e69} Disk", "keyColor": "38;2;236;72;153" },
            { "type": "custom", "format": "{##fbcfe8}  ╰──────────────────── {##ec4899}𑁍{##fbcfe8} ────────────────────╯{#}" },
            "break",
            { "type": "colors", "symbol": "circle", "paddingLeft": 8 }
          ]
        }
      '';
      wallpaper = "/home/nyxie/wallpapers/pastel-cat.png";
    };

    monochrome = {
      hyprland = ''
        $GAPS_IN = 6
        $GAPS_OUT = 4
        $COLOR_ACTIVE_BORDER = 0xffffffff
        $COLOR_INACTIVE_BORDER = 0x404040aa
        $ROUNDING = 0
        $COLOR_SHADOW = 0x00000000
        $BLUR_VIBRANCY = 0.0
        $COLOR_BG = 0x0a0a0a
      '';
      waybar-css = ''
        @define-color bg #0a0a0a;
        @define-color text #f5f5f5;
        @define-color text-dim #737373;
        @define-color accent #ffffff;
        @define-color selected #333333;
        @define-color cream #e5e5e5;
        @define-color line #262626;
      '';
      css = ''
        @define-color bg #0a0a0a;
        @define-color fg #f5f5f5;
        @define-color border #262626;
        @define-color accent #ffffff;
        @define-color module-bg #171717;
        @define-color selected #333333;
        @define-color entry-bg #171717;
        @define-color gray #737373;
      '';
      kitty = ''
        allow_remote_control yes
        listen_on unix:/tmp/kitty
        background #0a0a0a
        foreground #f5f5f5
        selection_background #333333
        selection_foreground #f5f5f5
        color0 #171717
        color8 #404040
        color1 #ffffff
        color9 #ffffff
        color2 #a3a3a3
        color10 #a3a3a3
        color3 #d4d4d4
        color11 #d4d4d4
        color4 #737373
        color12 #737373
        color5 #525252
        color13 #525252
        color6 #e5e5e5
        color14 #e5e5e5
        color7 #737373
        color15 #f5f5f5
      '';
      fastfetch = ''
        {
          "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/master/doc/json_schema.json",
          "logo": { "source": "/home/nyxie/wallpapers/fastfetch-mono.png", "height": 18 },
          "display": { "separator": " : " },
          "modules": [
            { "type": "custom", "format": "{##262626}      ˚  ⋆｡˚  {##ffffff}❀ {##262626} ˚｡  ˚{#}" },
            { "type": "custom", "format": "{##262626}  ╭───────  ⋆⋅☆⋅ ────── {##ffffff}◌{##262626} ────── ⋆⋅☆⋅⋆ ───────╮{#}" },
            { "type": "os", "key": " {##ffffff}♡{##f5f5f5} OS", "keyColor": "38;2;255;255;255" },
            { "type": "kernel", "key": " {##ffffff}♡{##f5f5f5} Kernel", "keyColor": "38;2;255;255;255" },
            { "type": "packages", "key": " {##ffffff}♡{##f5f5f5} Packages", "keyColor": "38;2;255;255;255" },
            { "type": "wm", "key": " {##ffffff}♡{##f5f5f5} WM", "keyColor": "38;2;255;255;255" },
            { "type": "terminal", "key": " {##ffffff}♡{##f5f5f5} Terminal", "keyColor": "38;2;255;255;255" },
            { "type": "custom", "format": "{##262626}  ╰─⊹⊱──────⋆☆⋅⋆─────── {##e5e5e5}✧{##262626} ──────⋆⋅☆⋅⋆─────⊰⊹─╯{#}" },
            "break",
            { "type": "cpu", "key": " {##ffffff}♡{##f5f5f5} CPU", "keyColor": "38;2;255;255;255" },
            { "type": "gpu", "key": " {##ffffff}♡{##f5f5f5} GPU", "keyColor": "38;2;255;255;255" },
            { "type": "memory", "key": " {##ffffff}♡{##f5f5f5} Memory", "keyColor": "38;2;255;255;255" },
            { "type": "disk", "key": " {##ffffff}♡{##f5f5f5} Disk", "keyColor": "38;2;255;255;255" },
            { "type": "custom", "format": "{##262626}  ╰──────────────────── {##ffffff}{##262626} ───────────────────╯{#}" },
            "break",
            { "type": "colors", "symbol": "circle", "paddingLeft": 8 }
          ]
        }
      '';
      wallpaper = "/home/nyxie/wallpapers/monochrome-manga.png";
    };
  };

  themeDirs = lib.mapAttrs (name: theme: 
    pkgs.runCommand "hypr-theme-${name}" {} ''
      mkdir -p $out
      ln -s ${pkgs.writeText "hypr.conf" theme.hyprland} $out/theme.conf
      ln -s ${pkgs.writeText "gtk-theme.css" theme.css} $out/gtk-theme.css
      ln -s ${pkgs.writeText "waybar-theme.css" theme.waybar-css} $out/waybar-theme.css
      ln -s ${pkgs.writeText "kitty.conf" theme.kitty} $out/kitty-theme.conf
      ln -s ${pkgs.writeText "wallpaper.txt" theme.wallpaper} $out/wallpaper.txt
      ln -s ${pkgs.writeText "fastfetch.jsonc" theme.fastfetch} $out/fastfetch.jsonc
    ''
  ) themes;

  allThemesDir = pkgs.runCommand "hypr-themes-all" {} ''
    mkdir -p $out
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (name: dir: ''
      ln -s ${dir} $out/${name}
    '') themeDirs)}
  '';

  switchScript = pkgs.writeShellScriptBin "switch-theme" ''
    set -e
    THEME_DIR="/etc/hypr-themes"
    CURRENT_FILE="$HOME/.config/hypr/current-theme.txt"
    
    if [ "$1" == "--menu" ]; then
      THEMES=$(ls "$THEME_DIR" | tr '\n' '\n')
      NEXT=$(echo "$THEMES" | wofi --dmenu --prompt "🎨 Select Theme" --width 300 --height 250)
      if [ -z "$NEXT" ]; then exit 0; fi
    elif [ "$1" == "--toggle" ]; then
      CURRENT=$(cat "$CURRENT_FILE" 2>/dev/null || echo "void")
      THEMES=($(ls "$THEME_DIR"))
      NEXT=""
      FOUND=false
      for t in "''${THEMES[@]}"; do
        if [ "$FOUND" = true ]; then NEXT="$t"; break; fi
        if [ "$t" = "$CURRENT" ]; then FOUND=true; fi
      done
      [ -z "$NEXT" ] && NEXT="''${THEMES[0]}"
    elif [ -n "$1" ]; then
      NEXT="$1"
    else
      echo "Usage: switch-theme [--toggle | --menu | <theme_name>]"
      exit 1
    fi
    
    if [ ! -d "$THEME_DIR/$NEXT" ]; then
      echo "Theme '$NEXT' not found."
      exit 1
    fi
    
    echo "Switching to: $NEXT"
    
    cp -L "$THEME_DIR/$NEXT/theme.conf" "$HOME/.config/hypr/theme.conf"
    cp -L "$THEME_DIR/$NEXT/gtk-theme.css" "$HOME/.config/wofi/theme.css"
    cp -L "$THEME_DIR/$NEXT/waybar-theme.css" "$HOME/.config/waybar/theme.css"
    cp -L "$THEME_DIR/$NEXT/kitty-theme.conf" "$HOME/.config/kitty/theme.conf"
    cp -L "$THEME_DIR/$NEXT/fastfetch.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    
    chmod u+w "$HOME/.config/hypr/theme.conf" "$HOME/.config/wofi/theme.css" "$HOME/.config/waybar/theme.css" "$HOME/.config/kitty/theme.conf" "$HOME/.config/fastfetch/config.jsonc" 2>/dev/null || true
    
    if pgrep -x kitty > /dev/null; then
      kitty @ set-colors --all --configured "$HOME/.config/kitty/theme.conf" 2>/dev/null || true
    fi

    WALLPAPER=$(cat "$THEME_DIR/$NEXT/wallpaper.txt")
    if [ -f "$WALLPAPER" ]; then
      awww img "$WALLPAPER" --transition-type grow --transition-duration 1.5 --transition-fps 60 || true
    fi
    
    hyprctl reload
    pkill -SIGUSR2 waybar || true
    
    echo "$NEXT" > "$CURRENT_FILE"
    echo "✨ Successfully switched to $NEXT!"
  '';
in
{
  environment.etc."hypr-themes".source = allThemesDir;
  environment.systemPackages = [ switchScript pkgs.awww pkgs.fastfetch ];
}
