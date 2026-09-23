#!/usr/bin/env bash
# uninstall.sh — Uninstaller for caelestia-caffeine.
#
# Part of caelestia-caffeine: https://github.com/geo2x/caelestia-caffeine
# MIT License — Copyright (c) 2026 geo2x

set -e

SCRIPT_TARGET="$HOME/.config/hypr/scripts/caffeine.sh"
HOOK_TARGET="/usr/lib/systemd/system-sleep/caffeine-suspend-hook"
HYPR_USER_LUA="$HOME/.config/caelestia/hypr-user.lua"

echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║        ☕ Caelestia Caffeine Uninstaller v1.0.0              ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo

# ── Confirm ─────────────────────────────────────────────────────────────────

read -p "Remove Caelestia Caffeine? This will delete scripts and keybinds. [y/N] " -n 1 -r
echo
[[ ! $REPLY =~ ^[Yy]$ ]] && { echo "Aborted."; exit 0; }

# ── Turn off Caffeine if running ────────────────────────────────────────────

echo "[1/4] Disabling Caffeine (if running)..."

if [ -x "$SCRIPT_TARGET" ] && pgrep -f 'qs -c caelestia' >/dev/null 2>&1; then
    "$SCRIPT_TARGET" off >/dev/null 2>&1 || true
    echo "✅ Turned off."
else
    echo "⚠️  Caelestia not running or script already removed — skipping."
fi
echo

# ── Remove script ───────────────────────────────────────────────────────────

echo "[2/4] Removing toggle script..."

if [ -f "$SCRIPT_TARGET" ]; then
    rm -v "$SCRIPT_TARGET"
    echo "✅ Removed: $SCRIPT_TARGET"
else
    echo "⚠️  Script not found — skipping."
fi
echo

# ── Remove suspend hook (requires sudo) ─────────────────────────────────────

echo "[3/4] Removing suspend hook (requires sudo)..."

if [ -f "$HOOK_TARGET" ]; then
    if ! sudo -n true 2>/dev/null; then
        echo "   This step requires root. You'll be prompted for your password."
    fi
    sudo rm -v "$HOOK_TARGET"
    echo "✅ Removed: $HOOK_TARGET"
else
    echo "⚠️  Suspend hook not found — skipping."
fi
echo

# ── Remove keybind from hypr-user.lua ───────────────────────────────────────

echo "[4/4] Removing keybind from hypr-user.lua..."

if [ -f "$HYPR_USER_LUA" ] && grep -qiF 'caffeine' "$HYPR_USER_LUA" 2>/dev/null; then
    # Remove all lines containing 'caffeine' (case-insensitive) or box-drawing fences.
    # Also collapse consecutive blank lines into single blanks.
    grep -viE '(caffeine|═)' "$HYPR_USER_LUA" | cat -s > "$HYPR_USER_LUA.tmp"
    mv "$HYPR_USER_LUA.tmp" "$HYPR_USER_LUA"
    echo "✅ Removed keybind from $HYPR_USER_LUA"
    
    echo "   Reloading Hyprland..."
    if command -v hyprctl >/dev/null 2>&1 && hyprctl reload >/dev/null 2>&1; then
        echo "✅ Hyprland reloaded."
    else
        echo "⚠️  hyprctl reload failed. Reload manually: hyprctl reload"
    fi
else
    echo "⚠️  Keybind not found in $HYPR_USER_LUA — skipping."
fi
echo

# ── Done ────────────────────────────────────────────────────────────────────

echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║                  ✅ Uninstall Complete!                       ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo
echo "Caelestia Caffeine has been removed from your system."
echo "Thanks for trying it out! ☕"
echo
