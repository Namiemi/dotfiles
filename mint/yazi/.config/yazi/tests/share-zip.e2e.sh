#!/usr/bin/env bash
# End-to-end test: drives the real yazi config in an isolated tmux server.
# Run: bash ~/.config/yazi/tests/share-zip.e2e.sh
# Never touches the default tmux server (only `tmux -L sharezip-e2e`).
set -u

SOCK=sharezip-e2e
ROOT=$(mktemp -d)
E=$ROOT/e2e
FAILS=0
t() { tmux -L "$SOCK" "$@"; }
cleanup() { t kill-server 2>/dev/null; rm -rf "$ROOT"; }
trap cleanup EXIT

check() {
	local name=$1; shift
	if "$@"; then echo "PASS $name"; else echo "FAIL $name"; FAILS=$((FAILS + 1)); fi
}
keys() { for k in "$@"; do t send-keys -t y "$k"; sleep 0.4; done; }
screen() { t capture-pane -pt y; }
wait_for() { # wait_for FILE: up to 8 s
	for _ in $(seq 1 40); do [ -e "$1" ] && return 0; sleep 0.2; done
	return 1
}
has() { unzip -Z1 "$1" 2>/dev/null | grep -Fxq -- "$2"; }
lacks_match() { [ -e "$1" ] && ! unzip -Z1 "$1" 2>/dev/null | grep -q -- "$2"; }

# Fixture. yazi sorts dirs first, case-insensitive: proj, Tugas, x.txt, y.txt
mkdir -p "$E/Tugas/sub" "$E/proj/node_modules/m" "$E/state" "$E/data"
echo a >"$E/Tugas/a.txt"; echo b >"$E/Tugas/sub/b.txt"
echo m >"$E/proj/main.js"; echo n >"$E/proj/node_modules/m/i.js"
echo x >"$E/x.txt"; echo y >"$E/y.txt"
# keep state/data out of the listing
mv "$E/state" "$E/data" "$ROOT/"

t -f /dev/null new-session -d -s y -x 160 -y 40 \
	"cd '$E' && XDG_STATE_HOME='$ROOT/state' XDG_DATA_HOME='$ROOT/data' yazi"
sleep 3

# c a on a folder (Tugas = 2nd row)
keys g g j c a
check ca_folder_created wait_for "$E/Tugas.zip"
check ca_folder_entry has "$E/Tugas.zip" "Tugas/sub/b.txt"
sleep 0.5
check ca_folder_notified grep -q "Tugas.zip · " <(screen)

# c a on a folder with node_modules (proj = 1st row)
keys g g c a
check ca_junk_created wait_for "$E/proj.zip"
check ca_junk_excluded lacks_match "$E/proj.zip" node_modules
sleep 0.5
check ca_junk_notified grep -q "skipped node_modules" <(screen)

# select x.txt and y.txt, c a -> e2e.zip with both
keys G " " k " " c a
check ca_multi_created wait_for "$E/e2e.zip"
check ca_multi_x has "$E/e2e.zip" "x.txt"
check ca_multi_y has "$E/e2e.zip" "y.txt"

# --- c A: compress.yazi (zdocs = 3rd dir row: proj, Tugas, zdocs)
mkdir -p "$E/zdocs"; echo f >"$E/zdocs/f.txt"; sleep 1
keys Escape   # clear the x.txt/y.txt selection left by the multi case

keys g g j j c A
t send-keys -t y -l "zdocs.7z"; sleep 0.3; keys Enter
check cA_7z_created wait_for "$E/zdocs.7z"
sleep 0.5
check cA_7z_entry grep -Fxq "Path = zdocs/f.txt" <(7z l -slt "$E/zdocs.7z" 2>/dev/null)

keys g g j j c A Enter
check cA_default_created wait_for "$E/zdocs.zip"
check cA_default_entry has "$E/zdocs.zip" "zdocs/f.txt"

# compress.yazi tries 7z before 7zz; with yazi's real PATH, 7z must be the system one
ypid=$(pgrep -f "^yazi$|/snap/yazi/.*/yazi$" -P "$(t list-panes -t y -F '#{pane_pid}')" | head -1)
[ -z "$ypid" ] && ypid=$(pgrep -n -f "/snap/yazi/[^ ]*/yazi")
ypath=$(tr '\0' '\n' <"/proc/$ypid/environ" | sed -n 's/^PATH=//p')
check cA_path_is_yazis grep -q "^/snap/yazi/" <<<"$ypath"
check cA_uses_system_7z test "$(PATH=$ypath command -v 7z)" = /usr/bin/7z

echo "---"; [ "$FAILS" -eq 0 ] && echo "ALL PASS" || echo "$FAILS FAILED"
exit $((FAILS > 0))
