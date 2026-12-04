<!-- Do not use AI tools to generate or edit this file. Human-written only. -->

# Caelestia Caffeine

[![Last Commit](https://img.shields.io/github/last-commit/geo2x/caelestia-caffeine?labelColor=101418&color=9ccbfb)](https://github.com/geo2x/caelestia-caffeine/commits/main)
[![Stars](https://img.shields.io/github/stars/geo2x/caelestia-caffeine?labelColor=101418&color=b9c8da)](https://github.com/geo2x/caelestia-caffeine/stargazers)
[![License](https://img.shields.io/github/license/geo2x/caelestia-caffeine?labelColor=101418&color=96f1f1)](LICENSE)

Caelestia Caffeine is an idle-inhibitor toggle for [Caelestia](https://github.com/caelestia-dots/caelestia). One keypress keeps the system awake: no screen blanking, no idle-triggered lock, no DPMS while you watch, read, or present. It turns itself off when you close the lid so the laptop does not run hot in a bag.

## Features

- Super+Y toggles caffeine mode on and off.
- Toast notification on each state change, through Caelestia's native toaster.
- Turns off automatically on lid close, so you never resume with a stale inhibitor.
- Handles the edge cases: double-press, shell restart, and missing shell all fall back cleanly.
- No extra packages. It drives Caelestia's built-in `IdleInhibitor` service.
- Cleans up its state before every suspend through a systemd sleep hook.

## Requirements

- [Caelestia shell](https://github.com/caelestia-dots/shell) with the `IdleInhibitor` and `toaster` IPC.
- Hyprland, using the Lua config path (`hyprland.lua` / `hypr-user.lua`).
- systemd, for the suspend hook.
- Arch Linux, or a distro with compatible Quickshell and Caelestia packages.

## Installation

### Automated

```bash
git clone https://github.com/geo2x/caelestia-caffeine.git
cd caelestia-caffeine
./install.sh
```

The installer copies `caffeine.sh` to `~/.config/hypr/scripts/`, installs the
suspend hook under `/usr/lib/systemd/system-sleep/` (needs sudo), adds the keybind
to `~/.config/caelestia/hypr-user.lua` if it is not already there, and reloads
Hyprland.

### Manual

1. Copy the toggle script:
   ```bash
   cp scripts/caffeine.sh ~/.config/hypr/scripts/
   chmod +x ~/.config/hypr/scripts/caffeine.sh
   ```
2. Install the suspend hook (needs sudo):
   ```bash
   sudo install -m 0755 -o root -g root \
       systemd/caffeine-suspend-hook \
       /usr/lib/systemd/system-sleep/caffeine-suspend-hook
   ```
3. Add the keybind to `~/.config/caelestia/hypr-user.lua`:
   ```lua
   hl.bind("SUPER + Y", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/caffeine.sh toggle"))
   ```
4. Reload Hyprland:
   ```bash
   hyprctl reload
   ```

## Usage

Press `Super + Y` to toggle keep-awake mode. A toast confirms the state. When on,
Caffeine prevents screen blanking (DPMS), blocks the idle lock screen, and keeps
the system awake during playback or a presentation.

Closing the lid or suspending (`Super+Shift+L`, the power button, `systemctl
suspend`) turns Caffeine off first, so you never resume with it stuck on.

Check or set the state directly:

```bash
caelestia shell idleInhibitor isEnabled      # true or false
~/.config/hypr/scripts/caffeine.sh on        # force on
~/.config/hypr/scripts/caffeine.sh off       # force off
~/.config/hypr/scripts/caffeine.sh toggle    # toggle
```

## Uninstall

Run `./uninstall.sh`, or remove the pieces by hand:

```bash
rm ~/.config/hypr/scripts/caffeine.sh
sudo rm /usr/lib/systemd/system-sleep/caffeine-suspend-hook
# delete the hl.bind("SUPER + Y", ...) line from ~/.config/caelestia/hypr-user.lua
hyprctl reload
```

## How it works

`caffeine.sh` talks to Caelestia's `IdleInhibitor` over IPC (`caelestia shell
idleInhibitor enable/disable`). That inhibitor is a Wayland idle inhibitor: it
blocks the compositor from firing idle actions like DPMS and the lock screen. The
suspend hook runs before every suspend or hibernate and disables Caffeine, so a
lid close or manual suspend never leaves it on.

Caffeine does not block lid-close suspend on purpose. A Wayland idle inhibitor only
stops idle-triggered sleep, not `logind`'s `HandleLidSwitch=suspend`. Lid close is
a deliberate action, not idle, so the hook turns Caffeine off cleanly instead.

## Customization

Change the keybind in `~/.config/caelestia/hypr-user.lua`:

```lua
hl.bind("SUPER + C", hl.dsp.exec_cmd(...))
```

Run `hyprctl binds` to see which keys are taken. The toast icon is set in
`scripts/caffeine.sh` (`local_cafe`); swap it for any Material Design icon name.

## Troubleshooting

- Keybind does nothing after install: run `hyprctl reload`, then confirm the bind
  with `hyprctl binds | grep -B8 "arg: 225"` (`modmask: 64` is SUPER).
- No toast: check the shell is running (`pgrep -af 'qs -c caelestia'`) and test the
  IPC with `caelestia shell idleInhibitor isEnabled`.
- Does not turn off on lid close: confirm the hook exists
  (`ls -la /usr/lib/systemd/system-sleep/caffeine-suspend-hook`) and test it with
  `sudo /usr/lib/systemd/system-sleep/caffeine-suspend-hook pre suspend`.
- "Caelestia shell is not running": start the shell (`caelestia`) or restart the session.

## Contributing

Contributions are welcome. Follow the existing code style (`.editorconfig`), test
before submitting, and write plain commit messages in `module: change` format.
Keep documentation human-written, per Caelestia project standards.

## License

MIT. See [LICENSE](LICENSE).

Copyright (c) 2026 [geo2x](https://github.com/geo2x)

## See also

- [Caelestia Dotfiles](https://github.com/caelestia-dots/caelestia)
- [Caelestia Shell](https://github.com/caelestia-dots/shell)
- [Hyprland](https://hyprland.org)
- [Quickshell](https://quickshell.outfoxxed.me)
