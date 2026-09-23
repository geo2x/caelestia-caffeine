#!/usr/bin/env bash
# install.sh — Installer for caelestia-caffeine.
#
# Part of caelestia-caffeine: https://github.com/geo2x/caelestia-caffeine
# MIT License — Copyright (c) 2026 geo2x

set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
SCRIPT_TARGET="$HOME/.config/hypr/scripts/caffeine.sh"
HOOK_TARGET="/usr/lib/systemd/system-sleep/caffeine-suspend-hook"
HYPR_USER_LUA="$HOME/.config/caelestia/hypr-user.lua"

echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║         ☕ Caelestia Caffeine Installer v1.0.0               ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo

# ── Pre-flight checks ───────────────────────────────────────────────────────

echo "[1/5] Pre-flight checks..."

if ! command -v caelestia >/dev/null 2>&1; then
    echo "❌ ERROR: 'caelestia' command not found."
    echo "   Please install Caelestia shell first:"
    echo "   https://github.com/caelestia-dots/shell"
    exit 1
fi

if ! pgrep -f 'qs -c caelestia' >/dev/null 2>&1; then
    echo "⚠️  WARNING: Caelestia shell is not currently running."
    echo "   The installer will proceed, but you won't be able to test the toggle"
    echo "   until you start Caelestia."
    read -p "   Continue anyway? [y/N] " -n 1 -r
    echo
    [[ ! $REPLY =~ ^[Yy]$ ]] && { echo "Aborted."; exit 1; }
fi

if [ ! -f "$HYPR_USER_LUA" ]; then
    echo "❌ ERROR: $HYPR_USER_LUA not found."
    echo "   Are you using the Caelestia Lua config? This installer expects:"
    echo "     ~/.config/caelestia/hypr-user.lua"
    exit 1
fi

echo "✅ Caelestia detected."
echo

# ── Install script ──────────────────────────────────────────────────────────

echo "[2/5] Installing toggle script..."

mkdir -p "$(dirname "$SCRIPT_TARGET")"
cp -v "$REPO_DIR/scripts/caffeine.sh" "$SCRIPT_TARGET"
chmod +x "$SCRIPT_TARGET"

echo "✅ Installed: $SCRIPT_TARGET"
echo

# ── Install suspend hook (requires sudo) ────────────────────────────────────

echo "[3/5] Installing suspend hook (requires sudo)..."

if ! sudo -n true 2>/dev/null; then
    echo "   This step requires root to install to /usr/lib/systemd/system-sleep/."
    echo "   You'll be prompted for your password."
fi

sudo install -m 0755 -o root -g root \
    "$REPO_DIR/systemd/caffeine-suspend-hook" \
    "$HOOK_TARGET"

echo "✅ Installed: $HOOK_TARGET"
echo

# ── Add keybind to hypr-user.lua ────────────────────────────────────────────

echo "[4/5] Adding keybind to hypr-user.lua..."

BIND_LINE='hl.bind("SUPER + Y", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/caffeine.sh toggle"))'

if grep -qF 'caffeine.sh' "$HYPR_USER_LUA" 2>/dev/null; then
    echo "⚠️  Keybind already present in $HYPR_USER_LUA — skipping."
else
    echo "" >> "$HYPR_USER_LUA"
    echo "-- ══════════════════════════════════════════════════════════════════════════" >> "$HYPR_USER_LUA"
    echo "-- Caffeine (keep awake / idle inhibitor) — Super+Y toggles." >> "$HYPR_USER_LUA"
    echo "-- Part of caelestia-caffeine: https://github.com/geo2x/caelestia-caffeine" >> "$HYPR_USER_LUA"
    echo "-- ══════════════════════════════════════════════════════════════════════════" >> "$HYPR_USER_LUA"
    echo "$BIND_LINE" >> "$HYPR_USER_LUA"
    echo "✅ Added keybind: Super+Y → toggle caffeine"
fi
echo

# ── Reload Hyprland ─────────────────────────────────────────────────────────

echo "[5/5] Reloading Hyprland..."

if command -v hyprctl >/dev/null 2>&1; then
    if hyprctl reload >/dev/null 2>&1; then
        echo "✅ Hyprland reloaded."
    else
        echo "⚠️  hyprctl reload failed (not running Hyprland?). Reload manually later."
    fi
else
    echo "⚠️  hyprctl not found — skipping reload. Run 'hyprctl reload' manually."
fi
echo

# ── Done ────────────────────────────────────────────────────────────────────

echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║                    ✅ Installation Complete!                  ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo
echo "Usage:"
echo "  Press Super+Y to toggle Caffeine on/off."
echo "  You'll see a coffee toast (☕) confirming the state."
echo
echo "Test it now:"
echo "  $SCRIPT_TARGET toggle"
echo
echo "Check status:"
echo "  caelestia shell idleInhibitor isEnabled"
echo
echo "See README.md for customization, troubleshooting, and uninstall instructions."
echo
