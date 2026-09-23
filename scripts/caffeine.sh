#!/usr/bin/env bash
# caffeine.sh — Caelestia Caffeine toggle (Keep Awake / idle inhibitor).
#
# Part of caelestia-caffeine: https://github.com/geo2x/caelestia-caffeine
# MIT License — Copyright (c) 2026 geo2x
#
# Toggles Caelestia's built-in IdleInhibitor service. When enabled, the system
# never idles to the lock screen, DPMS, or idle-triggered sleep. A coffee toast
# (☕) confirms each toggle via Caelestia's toaster IPC.
#
# USAGE:
#   caffeine.sh [toggle|on|off|lid-off]
#
# ACTIONS:
#   toggle   (default) flip the current state
#   on       force enable
#   off      force disable
#   lid-off  disable only if currently on (used by the suspend hook)
#
# EDGE CASES:
#   - Robust against the shell not running (shows critical notification).
#   - Rapid double-presses read the real current state before acting.
#   - Never fails or blocks; all errors are swallowed gracefully.

set -u

ACTION="${1:-toggle}"

# ── Helpers ─────────────────────────────────────────────────────────────────

# Run a Caelestia IPC call, swallowing stderr noise. Returns exit code.
ipc() {
    caelestia shell "$@" 2>/dev/null
}

# Is the Caelestia shell reachable at all?
shell_up() {
    caelestia shell idleInhibitor isEnabled >/dev/null 2>&1
}

# Current inhibitor state → echoes "1" or "0".
current_state() {
    case "$(ipc idleInhibitor isEnabled)" in
        true|1) echo 1 ;;
        *)      echo 0 ;;
    esac
}

# Coffee toast via Caelestia; falls back to notify-send if shell is down.
toast() {
    local title="$1" msg="$2" kind="${3:-info}"
    if ipc toaster "$kind" "$title" "$msg" "local_cafe" >/dev/null 2>&1; then
        return 0
    fi
    command -v notify-send >/dev/null 2>&1 && \
        notify-send -a "Caffeine" -i "preferences-desktop-screensaver" "$title" "$msg"
}

# ── Guard: shell not running ────────────────────────────────────────────────

if ! shell_up; then
    # Nothing to toggle; tell the user rather than silently failing.
    command -v notify-send >/dev/null 2>&1 && \
        notify-send -u critical -a "Caffeine" \
            "Caffeine unavailable" "Caelestia shell is not running."
    exit 1
fi

# ── Resolve desired state ───────────────────────────────────────────────────

state="$(current_state)"

case "$ACTION" in
    toggle)
        if [ "$state" = "1" ]; then want=0; else want=1; fi
        ;;
    on)      want=1 ;;
    off)     want=0 ;;
    lid-off)
        # Lid closed: only act/toast if it was actually on, so a normal lid
        # close doesn't spam a toast every time.
        if [ "$state" = "1" ]; then
            ipc idleInhibitor disable >/dev/null 2>&1
            toast "Caffeine off" "Lid closed — normal power management" "info"
        fi
        exit 0
        ;;
    *)
        echo "usage: caffeine.sh [toggle|on|off|lid-off]" >&2
        exit 2
        ;;
esac

# Already in the desired state (e.g. double-press race): just re-toast so the
# user sees the current state, but don't churn the service.
if [ "$state" = "$want" ]; then
    if [ "$want" = "1" ]; then
        toast "Caffeine on" "Preventing sleep & lock" "success"
    else
        toast "Caffeine off" "Normal power management" "info"
    fi
    exit 0
fi

# ── Apply ───────────────────────────────────────────────────────────────────

if [ "$want" = "1" ]; then
    ipc idleInhibitor enable >/dev/null 2>&1
    # Verify it stuck before claiming success.
    if [ "$(current_state)" = "1" ]; then
        toast "Caffeine on" "Preventing sleep & lock" "success"
    else
        toast "Caffeine failed" "Could not enable idle inhibit" "error"
        exit 1
    fi
else
    ipc idleInhibitor disable >/dev/null 2>&1
    toast "Caffeine off" "Normal power management" "info"
fi

exit 0
