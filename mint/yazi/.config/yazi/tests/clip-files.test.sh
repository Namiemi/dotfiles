#!/usr/bin/env bash
# Tests for ~/.local/bin/clip-files. Run: bash ~/.config/yazi/tests/clip-files.test.sh
# Overwrites the clipboard; restores its text content at the end.
set -u

CF="$HOME/.local/bin/clip-files"
ROOT=$(mktemp -d)
SAVED=$(xclip -o -selection clipboard 2>/dev/null)
trap 'rm -rf "$ROOT"; printf "%s" "$SAVED" | xclip -selection clipboard >/dev/null 2>&1' EXIT
FAILS=0
check() { local n=$1; shift; if "$@"; then echo "PASS $n"; else echo "FAIL $n"; FAILS=$((FAILS + 1)); fi; }
clip() { xclip -o -selection clipboard -t "$1" 2>/dev/null; }
targets() { xclip -o -selection clipboard -t TARGETS 2>/dev/null; }

mkdir -p "$ROOT/Tugas dir"
echo a >"$ROOT/my report.pdf"; echo b >"$ROOT/it's Ölçü 日本.txt"; echo c >"$ROOT/a#b%c.txt"

# single file with a space
"$CF" "$ROOT/my report.pdf"; sleep 0.5
check single_target_urilist grep -Fxq text/uri-list <(targets)
check single_target_gnome grep -Fxq x-special/gnome-copied-files <(targets)
check single_urilist test "$(clip text/uri-list | tr -d '\r')" = "file://$ROOT/my%20report.pdf"
check single_gnome test "$(clip x-special/gnome-copied-files)" = "$(printf 'copy\nfile://%s' "$ROOT/my%20report.pdf")"
check single_plain test "$(clip text/plain)" = "$ROOT/my report.pdf"
check single_urilist_crlf grep -q $'\r' <(clip text/uri-list)

# several items: one URI per line, in order
"$CF" "$ROOT/it's Ölçü 日本.txt" "$ROOT/a#b%c.txt" "$ROOT/Tugas dir"; sleep 0.5
mapfile -t L < <(clip text/uri-list | tr -d '\r')
check multi_count test "${#L[@]}" -eq 3
check multi_unicode test "${L[0]:-}" = "file://$ROOT/it%27s%20%C3%96l%C3%A7%C3%BC%20%E6%97%A5%E6%9C%AC.txt"
check multi_specialchars test "${L[1]:-}" = "file://$ROOT/a%23b%25c.txt"
check multi_folder test "${L[2]:-}" = "file://$ROOT/Tugas%20dir"
check multi_plain_lines test "$(clip text/plain | grep -c '')" -eq 3

# relative path is resolved
(cd "$ROOT" && "$CF" "my report.pdf"); sleep 0.5
check relative test "$(clip text/uri-list | tr -d '\r')" = "file://$ROOT/my%20report.pdf"

# missing file / no args: fail, clipboard untouched
before=$(clip text/plain)
"$CF" "$ROOT/nope.txt" 2>/dev/null; rc=$?
check missing_rc test $rc -ne 0
check missing_untouched test "$(clip text/plain)" = "$before"
"$CF" 2>/dev/null; check noargs_rc test $? -ne 0

# snap PATH first (as when run from yazi) still works
PATH="/snap/yazi/current/usr/bin:/snap/yazi/current/bin:$PATH" "$CF" "$ROOT/a#b%c.txt"; sleep 0.5
check snap_path test "$(clip text/plain)" = "$ROOT/a#b%c.txt"

echo "---"; [ "$FAILS" -eq 0 ] && echo "ALL PASS" || echo "$FAILS FAILED"
exit $((FAILS > 0))
