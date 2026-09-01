# 🌸 Nyxie's NixOS & Hyprland

> *"Beauty will save the world."*

A fully synchronized, dynamic, and aesthetic NixOS + Hyprland setup.
Featuring a custom-built theme-switching engine that seamlessly transitions your entire desktop environment—including Waybar, Kitty, Yazi, Fastfetch, and Wallpapers—with a single command.

---

## (˶>⩊<˶) Gallery

### Void

*Deep space aesthetics with pastel mint and soft pink accents.*
![Void Theme](https://via.placeholder.com/800x450/13141c/a8e6cf?text=Void+Theme+Screenshot)

### CityPop (Vocaloid)

*Inspired by Miku and Teto. Dark blue-grey with teal and hot pink.*
![CityPop Theme](https://via.placeholder.com/800x450/1a1b26/39c5bb?text=CityPop+Theme+Screenshot)

### Earth

*Nature-inspired. Sage greens, warm browns, and cream whites.*
![Earth Theme](https://via.placeholder.com/800x450/2b2d25/8fbc8f?text=Earth+Theme+Screenshot)

### Pastel (Kawaii)

*Soft, light, and cute. Pinks, lavenders, and high contrast text.*
![Pastel Theme](https://via.placeholder.com/800x450/fce7f3/ec4899?text=Pastel+Theme+Screenshot)

### Monochrome (Manga)

*Stark black and white. Sharp edges, zero rounding, pure contrast.*
![Monochrome Theme](https://via.placeholder.com/800x450/0a0a0a/ffffff?text=Monochrome+Theme+Screenshot)

---

## (˵◝ ⩊  ◜˵マ Features

- **Dynamic Theme Switching:** One command changes your Waybar, Kitty, Yazi, Fastfetch, and Wallpaper simultaneously.
- **NixOS Native:** Built as a clean NixOS module (`hyprland-themes.nix`). No messy bash scripts cluttering your home directory.
- **Smooth Transitions:** Uses `awww` (swww) for buttery smooth, animated wallpaper transitions.
- **Terminal Hot-Reload:** Kitty colors update instantly without needing to restart the terminal.
- **Orbital HUD Waybar:** Minimalist, clean, and dynamically colored to match the active theme.
- **Custom Starship Prompt:** A beautiful, two-line prompt with Nerd Font icons.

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

---

## (╥ ᴗ ╥) The Themes

| Theme Name | Vibe | Background | Accent | Selected |
| :--- | :--- | :--- | :--- | :--- |
| **Void** | Black Hole / Space | `#13141c` | `#a8e6cf` (Mint) | `#ff8b94` (Pink) |
| **CityPop** | Vocaloid / Cyber | `#1a1b26` | `#39c5bb` (Teal) | `#f7768e` (Red) |
| **Earth** | Nature / Flora | `#2b2d25` | `#8fbc8f` (Sage) | `#8b7355` (Brown) |
| **Pastel** | Kawaii / Soft | `#fce7f3` | `#ec4899` (Pink) | `#a855f7` (Purple) |
| **Monochrome** | Manga / Stark | `#0a0a0a` | `#ffffff` (White) | `#333333` (Grey) |

---

## (˶ˆ꒳ˆ˵) Usage

### Theme Switcher

```bash
# Switch to a specific theme
switch-theme void
switch-theme citypop
switch-theme earth
switch-theme pastel
switch-theme monochrome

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
   Move the `hyprland-themes.nix` file to your `/etc/nixos/` directory.
   Add it to your `imports` list in your main `configuration.nix`:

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
   Copy the contents of the `.config/` folder from this repo into your `~/.config/` directory.

---

## (๑•᎑•๑) Repository Structure

```text
.
├── hyprland-themes.nix     # The core theme switching engine
├── README.md
└── .config/
    ├── hypr/               # Hyprland & Hyprlock configs
    ├── waybar/             # Waybar config & dynamic CSS
    ├── kitty/              # Kitty terminal config
    ├── wofi/               # Wofi launcher config
    ├── yazi/               # Yazi file manager config
    ├── fastfetch/          # Fastfetch config
    ├── swaync/             # Notification center config
    └── starship.toml       # Starship prompt config
```

---

## ദ്ദി ˉ͈̀꒳ˉ͈́ )✧ Credits & Inspiration

- **Hyprland** for the best Wayland compositor.
- **NixOS** for making reproducible, declarative setups possible.
- **r/unixporn** for endless aesthetic inspiration.

*Made with LOVE and way too much caffeine and tea and tears by Nyxie.*
