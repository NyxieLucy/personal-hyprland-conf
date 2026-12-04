# 🌸 Nyxie's NixOS & Hyprland

> *"Beauty will save the world."*

A fully synchronized, dynamic, and aesthetic NixOS + Hyprland setup.
Featuring a custom-built theme-switching engine that seamlessly transitions your entire desktop environment — Waybar, Kitty, Yazi, Fastfetch, Hyprlock, cursors, and wallpapers — with a single command.

---

## (˶>⩊<˶) Gallery

| Theme | Preview |
| :--- | :--- |
| **Void** | ![Void](./assets/void-theme.png) |
| **CityPop** | ![CityPop](./assets/citypop-theme.png) |
| **Earth** | ![Earth](./assets/earth-theme.png) |
| **Pastel** | ![Pastel](./assets/pastel-theme.png) |
| **Monochrome** | ![Monochrome](./assets/mono-theme.png) |

*Archon, Akumu, and Estrogen are newer additions — screenshots coming soon.*

---

## (˵◝ ⩊ ◜˵マ Features

- **Dynamic Theme Switching:** One command changes your Waybar, Kitty, Yazi, Fastfetch, Hyprlock, cursor, and wallpaper simultaneously.
- **8 built-in themes:** Void, Archon, CityPop, Earth, Pastel, Monochrome, Akumu, Estrogen.
- **NixOS Native:** Built as a clean NixOS module (`hyprland-themes.nix`). No messy bash scripts cluttering your home directory.
- **Single Source of Truth:** Every generated file (theme.conf, palette, hyprlock, GTK/X cursor defaults, Waybar/Wofi CSS) is derived from one palette per theme.
- **Smooth Transitions:** Uses `awww` (swww) for buttery smooth, animated wallpaper transitions.
- **Terminal Hot-Reload:** Kitty colors update instantly without needing to restart the terminal.
- **Orbital HUD Waybar:** Floating, minimalist islands that dynamically recolor to match the active theme, plus a themed calendar popup.
- **Custom Starship Prompt:** A beautiful, two-line prompt with Nerd Font icons.
- **Little extras:** toggleable night light (`hyprsunset`), a Hyprland-native power menu, and an idle-timeout TUI.

---

## ᜊ( ' ⩊ '𖦹)ᜊ Tech Stack

| Component | Tool |
| :--- | :--- |
| **OS** | NixOS |
| **Window Manager** | Hyprland |
| **Bar** | Waybar |
| **Terminal** | Kitty |
| **File Manager** | Yazi |
| **App Launcher** | Wofi |
| **Prompt** | Starship |
| **System Fetch** | Fastfetch |
| **Wallpaper Daemon** | Awww (swww) |
| **Notifications** | SwayNC |
| **Lock Screen** | Hyprlock |
| **Idle Daemon** | Hypridle |

---

## (╥ ᴗ ╥) The Themes

| Theme | Vibe | Background | Accent | Selected |
| :--- | :--- | :--- | :--- | :--- |
| **Void** | Black hole / space | `#13141c` | `#a8e6cf` (Mint) | `#ff8b94` (Pink) |
| **Archon** | Ink-wash / regal purple | `#232428` | `#9f7aea` (Purple) | `#805ad5` (Violet) |
| **CityPop** | Vocaloid / cyber | `#1a1b26` | `#39c5bb` (Teal) | `#f7768e` (Red) |
| **Earth** | Nature / flora | `#2b2d25` | `#8fbc8f` (Sage) | `#8b7355` (Brown) |
| **Pastel** | Kawaii / soft | `#fce7f3` | `#ec4899` (Pink) | `#a855f7` (Purple) |
| **Monochrome** | Manga / stark | `#0a0a0a` | `#ffffff` (White) | `#333333` (Grey) |
| **Akumu** | Glitch / nightmare | `#3f4a54` | `#a8d84a` (Lime) | `#e0aee0` (Pink) |
| **Estrogen** | Soft blue / trans pride | `#f4f7fb` | `#3ba9de` (Blue) | `#e56a8c` (Rose) |

Each theme also ships its own matching cursor theme (Arlecchino, Columbina, Miku, Agnes-Tachyon, Furina, Bibata, Manhattan-Cafe…).

---

## (˶ˆ꒳ˆ˵) Usage

### Theme Switcher

```bash
# Switch to a specific theme
switch-theme void
switch-theme archon
switch-theme citypop
switch-theme earth
switch-theme pastel
switch-theme monochrome
switch-theme akumu
switch-theme estrogen

# Cycle to the next theme
switch-theme --toggle

# Open a visual menu to pick a theme (via Wofi)
switch-theme --menu
```

### Keybinds

- `Super + O` : Toggle to the next theme.
- `Super + Shift + O` : Open the theme selection menu.

---

## (˶ᵔ ᵕ ᵔ˶) ‹𝟹 Installation

1. **Clone the repository:**

   ```bash
   git clone https://github.com/NyxieLucy/personal-hyprland-conf.git
   cd personal-hyprland-conf
   ```

2. **Integrate with NixOS:**
   Move `hyprland-themes.nix` into your `/etc/nixos/` directory and add it to the `imports` list in your main `configuration.nix`:

   ```nix
   imports = [
     ./hardware-configuration.nix
     ./hyprland-themes.nix # <-- Add this line
   ];
   ```

3. **Rebuild your system:**

   ```bash
   sudo nixos-rebuild switch
   ```

4. **Copy user configs:**
   Copy the contents of `.config/` into your `~/.config/` directory. Wallpapers referenced by the themes live in `~/wallpapers/`, and cursor themes are expected under `~/.icons/` (the switcher updates the GTK/X defaults for you).

---

## (๑•᎑•๑) Compatibility notes

- **Hyprland syntax:** The config uses the current `windowrule = match:class …` form (not the old `windowrulev2`) and `permission = …, screencopy, allow` rules for `grim`/`slurp` capture.
- **Hypridle:** `hypridle` runs as a systemd user unit; `hyprland.conf` deliberately does **not** source `hypridle.conf` because its schema belongs to the daemon, not the compositor.
- **Generated files:** `theme.conf`, `hyprlock.conf`, `theme.css`, `kitty/theme.conf`, `wofi/theme.css`, `fastfetch/config.jsonc`, and `theme-calendar.jsonc` are emitted by the theme engine. Edit the palettes in `hyprland-themes.nix`, not the generated files.

---

## (๑•᎑•๑) Repository Structure

```text
.
├── hyprland-themes.nix     # Theme engine: palettes + generated configs + switch-theme
├── README.md
├── starship.toml
├── assets/                 # Theme screenshots
└── .config/
    ├── hypr/               # Hyprland, Hyprlock, Hypridle, power menu, idle TUI
    ├── waybar/             # Waybar config, dynamic CSS, calendar popup
    ├── kitty/              # Kitty config + generated theme
    ├── wofi/               # Wofi launcher + generated theme
    ├── yazi/               # Yazi file manager theme
    ├── fastfetch/          # Fastfetch config
    └── swaync/             # Notification center (if present)
```

---

## ദ്ദി ˉ͈̀꒳ˉ͈́ )✧ Credits & Inspiration

- **Hyprland** for the best Wayland compositor.
- **NixOS** for making reproducible, declarative setups possible.
- **r/unixporn** for endless aesthetic inspiration.
- Cursor themes by their respective artists.

*Made with LOVE and way too much caffeine and tea and tears by Nyxie.*
