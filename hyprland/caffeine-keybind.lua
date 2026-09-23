-- caffeine-keybind.lua — Hyprland Lua keybind for caelestia-caffeine.
--
-- Part of caelestia-caffeine: https://github.com/geo2x/caelestia-caffeine
-- MIT License — Copyright (c) 2026 geo2x
--
-- Add this to your Caelestia hypr-user.lua:
--
--   -- Caffeine (keep awake / idle inhibitor) — Super+Y toggles.
--   hl.bind("SUPER + Y", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/caffeine.sh toggle"))
--
-- Or copy this entire file and require() it from your hypr-user.lua:
--
--   require("path/to/caffeine-keybind")
--
-- Choose any free Super+<key> you prefer (Y is just a suggestion).
-- See `hyprctl binds` to find free keys, or override an existing one.

-- ══════════════════════════════════════════════════════════════════════════
-- Keybind: Super+Y → toggle Caffeine (keep awake / idle inhibitor)
-- ══════════════════════════════════════════════════════════════════════════

hl.bind("SUPER + Y", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/caffeine.sh toggle"))
