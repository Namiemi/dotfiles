#!/bin/sh
# Polybar indicator for the IdeaPad battery charge limit (conservation mode).
# A leaf in the primary colour means the 60% limit is on, a dimmed leaf means
# it is off. Clicking the module opens ~/.local/bin/battery-limit.

COLORS_FILE="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)/colors.ini"

# Read a key's hex value out of colors.ini, falling back if it's missing.
get_color() {
    sed -n "s/^${1}[[:space:]]*=[[:space:]]*\(#[0-9a-fA-F]*\).*/\1/p" "$COLORS_FILE" 2>/dev/null | head -n1
}
PRIMARY=$(get_color primary)
PRIMARY=${PRIMARY:-#f0a35e}
DISABLED=$(get_color disabled)
DISABLED=${DISABLED:-#888888}

mode=$(cat /sys/bus/platform/devices/VPC2004:*/conservation_mode 2>/dev/null | head -n1)

if [ "$mode" = 1 ]; then
    echo "%{F${PRIMARY}}󰌪%{F-}"
else
    echo "%{F${DISABLED}}󰌪%{F-}"
fi
