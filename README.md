<!-- Do not use AI tools to generate or edit this file. Human-written only. -->

# ☕ Caelestia Caffeine

[![Last Commit](https://img.shields.io/github/last-commit/geo2x/caelestia-caffeine?style=for-the-badge&labelColor=101418&color=9ccbfb)](https://github.com/geo2x/caelestia-caffeine/commits/main)
[![Stars](https://img.shields.io/github/stars/geo2x/caelestia-caffeine?style=for-the-badge&labelColor=101418&color=b9c8da)](https://github.com/geo2x/caelestia-caffeine/stargazers)
[![Repo Size](https://img.shields.io/github/repo-size/geo2x/caelestia-caffeine?style=for-the-badge&labelColor=101418&color=d3bfe6)](https://github.com/geo2x/caelestia-caffeine)
[![License](https://img.shields.io/github/license/geo2x/caelestia-caffeine?style=for-the-badge&labelColor=101418&color=96f1f1)](LICENSE)

**Keep your system awake with a single keypress.** A lightweight idle-inhibitor toggle for [Caelestia](https://github.com/caelestia-dots/caelestia) that prevents screen blanking, idle-triggered lock, and DPMS while you're watching videos, reading, or presenting.

---

## ✨ Features

- **Super+Y toggle** — One keypress to enable/disable "caffeine mode"
- **Coffee toast notifications** — Visual feedback via Caelestia's native toaster (☕ icon)
- **Automatic lid-close safety** — Turns off when you close the lid, so your laptop doesn't cook in your bag
- **Robust edge case handling** — Double-press protection, shell restart resilience, graceful fallbacks
- **Zero dependencies** — Uses Caelestia's built-in `IdleInhibitor` service (no extra packages)
- **Suspend-safe** — Integrates with systemd to clean up state before every sleep

---

## 📋 Requirements

- **[Caelestia shell](https://github.com/caelestia-dots/shell)** (with `IdleInhibitor` and `toaster` IPC)
- **Hyprland** (using the Lua config path: `hyprland.lua` / `hypr-user.lua`)
- **systemd** (for the suspend hook)
- **Arch Linux** (or a distro with compatible Quickshell/Caelestia packages)

---

## 📦 Installation

### Option 1: Automated Install (Recommended)

```bash
git clone https://github.com/geo2x/caelestia-caffeine.git
cd caelestia-caffeine
./install.sh
```

The installer will:
1. Copy `caffeine.sh` to `~/.config/hypr/scripts/`
2. Install the suspend hook to `/usr/lib/systemd/system-sleep/` (requires sudo)
3. Add the keybind snippet to your `~/.config/caelestia/hypr-user.lua` (if not already present)
4. Reload Hyprland to activate the keybind

### Option 2: Manual Install

1. **Copy the toggle script:**
   ```bash
   cp scripts/caffeine.sh ~/.config/hypr/scripts/
   chmod +x ~/.config/hypr/scripts/caffeine.sh
   ```

2. **Install the suspend hook (requires sudo):**
   ```bash
   sudo install -m 0755 -o root -g root \
       systemd/caffeine-suspend-hook \
       /usr/lib/systemd/system-sleep/caffeine-suspend-hook
   ```

3. **Add the keybind to your Caelestia config:**
   Open `~/.config/caelestia/hypr-user.lua` and add:
   ```lua
   -- Caffeine (keep awake / idle inhibitor) — Super+Y toggles.
   hl.bind("SUPER + Y", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/caffeine.sh toggle"))
   ```

4. **Reload Hyprland:**
   ```bash
   hyprctl reload
   ```

---

## 🚀 Usage

### Activate Caffeine
Press **`Super + Y`** to toggle keep-awake mode on/off. You'll see a coffee toast (☕) confirming the state:

- **"Caffeine on — Preventing sleep & lock"** (green success toast)
- **"Caffeine off — Normal power management"** (info toast)

### What It Does
When **ON**, Caffeine:
- ✅ Prevents the screen from blanking (no DPMS)
- ✅ Prevents idle-triggered lock screen
- ✅ Keeps the system awake during video playback, presentations, etc.

When you **close the lid** or **manually suspend** (Super+Shift+L, power button, `systemctl suspend`), Caffeine automatically turns **OFF** before the system sleeps. You'll get a toast on resume: *"Caffeine off — Lid closed — normal power management"*.

### Check Current State
```bash
caelestia shell idleInhibitor isEnabled
# Output: true (on) or false (off)
```

### Manual Control (CLI)
```bash
~/.config/hypr/scripts/caffeine.sh on     # Force enable
~/.config/hypr/scripts/caffeine.sh off    # Force disable
~/.config/hypr/scripts/caffeine.sh toggle # Toggle
```

---

## 🗑️ Uninstall

Run the uninstaller:
```bash
./uninstall.sh
```

Or manually remove:
```bash
# Remove the script
rm ~/.config/hypr/scripts/caffeine.sh

# Remove the suspend hook (requires sudo)
sudo rm /usr/lib/systemd/system-sleep/caffeine-suspend-hook

# Remove the keybind from ~/.config/caelestia/hypr-user.lua
# (delete the `hl.bind("SUPER + Y", ...)` line)

# Reload Hyprland
hyprctl reload
```

---

## 🔧 How It Works

1. **Toggle script** (`caffeine.sh`) talks to Caelestia's `IdleInhibitor` service via IPC (`caelestia shell idleInhibitor enable/disable`).
2. **Caelestia's IdleInhibitor** is a Wayland idle inhibitor that prevents the compositor (Hyprland) from triggering idle actions (DPMS, lock screen).
3. **Suspend hook** (`caffeine-suspend-hook`) is a `systemd-sleep` hook that runs **before every suspend/hibernate** (lid close, power button, gestures, manual suspend). It disables Caffeine so you never resume with a stale "on" state.
4. **Keybind** is a Hyprland Lua bind (`SUPER + Y`) that runs the toggle script.

**Why doesn't Caffeine block lid-close suspend?**  
Caelestia's `IdleInhibitor` is a *Wayland idle inhibitor*, which only blocks **idle-triggered** sleep (e.g., after 10 minutes of inactivity). It does **not** block `logind`'s `HandleLidSwitch=suspend`. This is by design — lid-close is a deliberate user action, not idle. The suspend hook ensures Caffeine turns off gracefully when you close the lid.

---

## 🛠️ Customization

### Change the Keybind
Edit `~/.config/caelestia/hypr-user.lua` and replace `SUPER + Y` with any free key:
```lua
hl.bind("SUPER + C", hl.dsp.exec_cmd(...))  -- Use Super+C instead
```

Check `hyprctl binds` to see which keys are already bound.

### Change the Toast Icon
Edit `scripts/caffeine.sh` and replace `"local_cafe"` (☕) with another Material Design icon:
```bash
toast "Caffeine on" "..." "success" "coffee"  # or "lightbulb", "nightlight", etc.
```

See [Material Design Icons](https://fonts.google.com/icons) for options.

---

## 🐛 Troubleshooting

**Keybind doesn't work after install:**
- Run `hyprctl reload` to reload Hyprland.
- Check `hyprctl binds | grep -B8 "arg: 225"` to confirm the bind is registered (`modmask: 64` = SUPER).

**No toast appears:**
- Ensure Caelestia shell is running: `pgrep -af 'qs -c caelestia'`
- Test the IPC: `caelestia shell idleInhibitor isEnabled` (should return `true` or `false`)

**Caffeine doesn't turn off on lid close:**
- Verify the suspend hook is installed: `ls -la /usr/lib/systemd/system-sleep/caffeine-suspend-hook`
- Test it: `sudo /usr/lib/systemd/system-sleep/caffeine-suspend-hook pre suspend` (should turn Caffeine off)

**Script says "Caelestia shell is not running":**
- The Caelestia shell (Quickshell) isn't running. Restart your session or run `caelestia` manually.

---

## 🤝 Contributing

Contributions are welcome! Please:
- Follow the existing code style (see `.editorconfig`)
- Test thoroughly before submitting a PR
- Write clear, human-readable commit messages (`module: change` format)
- **No AI-generated code or documentation** (human-written only, per Caelestia project standards)

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

Copyright (c) 2026 [geo2x](https://github.com/geo2x)

---

## 🔗 See Also

- [Caelestia Dotfiles](https://github.com/caelestia-dots/caelestia) — The full Caelestia rice
- [Caelestia Shell](https://github.com/caelestia-dots/shell) — The Quickshell-based shell powering this
- [Hyprland](https://hyprland.org) — The Wayland compositor
- [Quickshell](https://quickshell.outfoxxed.me) — The shell framework

---

Made with ☕ for the Caelestia community.
