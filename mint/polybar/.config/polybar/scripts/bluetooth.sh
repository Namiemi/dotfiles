#!/bin/sh
# Polybar bluetooth status and toggle script

COLORS_FILE="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)/colors.ini"

# Read a key's hex value out of colors.ini, falling back if it's missing.
get_color() {
    sed -n "s/^${1}[[:space:]]*=[[:space:]]*\(#[0-9a-fA-F]*\).*/\1/p" "$COLORS_FILE" 2>/dev/null | head -n1
}
PRIMARY=$(get_color primary)
PRIMARY=${PRIMARY:-#f0a35e}
DISABLED=$(get_color disabled)
DISABLED=${DISABLED:-#888888}

toggle() {
    if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
        bluetoothctl power off >/dev/null 2>&1
    else
        rfkill unblock bluetooth >/dev/null 2>&1
        bluetoothctl power on >/dev/null 2>&1
    fi
}

if [ "${1:-}" = "--toggle" ]; then
    toggle
    exit 0
fi

# Check if bluetooth is powered on
if ! bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    echo "%{F${DISABLED}}󰂲%{F-}"
    exit 0
fi

# Check connected device
device=$(bluetoothctl devices Connected 2>/dev/null | head -n 1 | cut -d ' ' -f 3-)

if [ -n "$device" ]; then
    if [ "${#device}" -gt 12 ]; then
        device="$(echo "$device" | cut -c 1-10)…"
    fi
    echo "%{F${PRIMARY}}󰂱%{F-} $device"
else
    echo "%{F${PRIMARY}}󰂯%{F-} on"
fi
