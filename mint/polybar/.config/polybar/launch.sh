#!/bin/sh
# Start the bars defined in ./config.ini (installed at
# ~/.config/polybar/config.ini), replacing anything already running, and
# keep them up.
#
# There are two bar windows, both fully transparent; what you see is painted
# by the modules (see modules/caps.ini and scripts/dock.py).
#
# Each component runs under a small supervisor, because a bar dying is not
# hypothetical: when picom aborts, polybar's tray code faults with it and
# the topbar disappears for the rest of the session. A crash now costs about
# a second instead.
#
# Meant to be run as the XFCE session client that used to be xfce4-panel.
set -u

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

# Under i3, bar/main has to place itself (see config.ini). `polybar-msg cmd
# restart` re-execs in place, so the bars keep this environment.
IN_I3=false
if pgrep -u "$(id -u)" -x i3 >/dev/null 2>&1; then
    IN_I3=true
    export POLYBAR_OVERRIDE_REDIRECT=true POLYBAR_WM_RESTACK=i3
fi
WATCHER="$SCRIPT_DIR/scripts/fullscreen-watch"
# Anchored to the interpreter so it cannot match a shell that merely
# mentions the path.
WATCHER_PATTERN="^python3 .*polybar/scripts/fullscreen-watch$"
PIDFILE="/tmp/polybar-launch-$(id -u).pid"
SUPERVISORS=""

# An older supervisor has to go first, or it would just restart the bars
# this run is about to replace.
if [ -f "$PIDFILE" ]; then
    old=$(cat "$PIDFILE" 2>/dev/null || echo)
    if [ -n "$old" ] && [ "$old" != "$$" ] && kill -0 "$old" 2>/dev/null; then
        kill "$old" 2>/dev/null || true
        i=0
        while kill -0 "$old" 2>/dev/null && [ "$i" -lt 30 ]; do
            sleep 0.1
            i=$((i + 1))
        done
    fi
fi
echo "$$" >"$PIDFILE"

# Ask a running polybar to quit over IPC, falling back to a signal.
polybar-msg cmd quit >/dev/null 2>&1 || pkill -u "$(id -u)" -x polybar

# The fullscreen watcher is not a polybar process, so it has to be stopped
# separately. SIGTERM so it unhides the bars on its way out.
pkill -u "$(id -u)" -f "$WATCHER_PATTERN" 2>/dev/null || true

# Wait for the old bars to actually let go of their windows.
i=0
while pgrep -u "$(id -u)" -x polybar >/dev/null 2>&1 && [ "$i" -lt 20 ]; do
    sleep 0.2
    i=$((i + 1))
done

cleanup() {
    trap - TERM INT HUP
    # Supervisors first: otherwise they would restart what is killed next.
    # Each kills its own child, so nothing is left behind.
    for pid in $SUPERVISORS; do
        kill "$pid" 2>/dev/null || true
    done
    if [ "$(cat "$PIDFILE" 2>/dev/null || echo)" = "$$" ]; then
        rm -f "$PIDFILE"
    fi
    exit 0
}
trap cleanup TERM INT HUP

# Run a command, restarting it if it dies unexpectedly.
#
# Exit codes 0, 130 (SIGINT) and 143 (SIGTERM) all mean "was asked to stop" --
# that covers `polybar-msg cmd quit`, this script's own cleanup, and logout --
# so supervision ends there rather than fighting the shutdown. Anything else
# is a crash and gets restarted, capped at 5 times a minute so a config error
# cannot spin forever.
supervise() {
    # Each supervisor cleans up after itself. Without this, a SIGTERM here
    # would run the parent's cleanup a second time from inside the subshell.
    child=""
    trap 'trap - TERM INT HUP; [ -n "$child" ] && kill "$child" 2>/dev/null; exit 0' TERM INT HUP

    fails=0
    window=$(date +%s)
    while :; do
        # Backgrounded and waited on, not run in the foreground: a POSIX
        # shell defers traps until a foreground child exits, so a supervisor
        # would ignore SIGTERM until its bar happened to die on its own.
        "$@" &
        child=$!
        wait "$child"
        status=$?
        child=""
        case $status in
        0 | 130 | 143) return 0 ;;
        esac

        now=$(date +%s)
        if [ $((now - window)) -gt 60 ]; then
            fails=0
            window=$now
        fi
        fails=$((fails + 1))
        if [ "$fails" -gt 5 ]; then
            echo "launch.sh: '$*' keeps dying (last status $status), giving up" >&2
            return 1
        fi
        echo "launch.sh: '$*' exited with $status, restarting" >&2
        sleep 1
    done
}

supervise polybar main &
SUPERVISORS="$SUPERVISORS $!"
# The bottom app dock is for XFCE only; under i3 it stays off.
if [ "$IN_I3" = false ]; then
    supervise polybar dock &
    SUPERVISORS="$SUPERVISORS $!"
fi
supervise "$WATCHER" &
SUPERVISORS="$SUPERVISORS $!"

# Stay alive as the session client for as long as the bars are up. polybar
# re-execs in place on `polybar-msg cmd restart`, so those PIDs survive it.
wait
