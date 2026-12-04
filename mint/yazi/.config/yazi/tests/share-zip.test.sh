#!/usr/bin/env bash
# Tests for ~/.local/bin/share-zip. Run: bash ~/.config/yazi/tests/share-zip.test.sh
set -u

SZ="$HOME/.local/bin/share-zip"
ROOT=$(mktemp -d)
trap 'chmod -R u+rwx "$ROOT" 2>/dev/null; rm -rf "$ROOT"' EXIT
FAILS=0

check() { # check NAME CONDITION...
	local name=$1; shift
	if "$@"; then echo "PASS $name"; else echo "FAIL $name"; FAILS=$((FAILS + 1)); fi
}
field() { printf '%s\n' "$OUT" | sed -n "s/^$1=//p"; }
entries() { unzip -Z1 "$1" 2>/dev/null; }
has() { entries "$1" | grep -Fxq -- "$2"; }
lacks_match() { ! entries "$1" | grep -q -- "$2"; }
run() { OUT=$("$SZ" "$@" 2>"$ROOT/err"); RC=$?; }

# single_folder
d=$ROOT/single; mkdir -p "$d/Tugas/sub"; echo a >"$d/Tugas/a.txt"; echo b >"$d/Tugas/sub/b.txt"
run "$d" "$d/Tugas"
check single_folder_rc test "$RC" -eq 0
check single_folder_name test "$(field archive)" = "$d/Tugas.zip"
check single_folder_a has "$d/Tugas.zip" "Tugas/a.txt"
check single_folder_b has "$d/Tugas.zip" "Tugas/sub/b.txt"
check single_folder_size test "$(field size)" = "$(stat -c %s "$d/Tugas.zip" 2>/dev/null)"

# junk_skipped
d=$ROOT/junk; p=$d/proj
mkdir -p "$p/node_modules/x" "$p/.git" "$p/src/__pycache__" "$p/.venv/bin" "$p/.expo" "$p/dist" "$p/build"
echo m >"$p/main.js"; echo y >"$p/node_modules/x/y.js"; echo h >"$p/.git/HEAD"
echo c >"$p/src/__pycache__/m.pyc"; echo p >"$p/.venv/bin/p"; echo s >"$p/.expo/s"
echo d >"$p/.DS_Store"; echo a >"$p/dist/app.apk"; echo o >"$p/build/out.pdf"
run "$d" "$p"
z=$d/proj.zip
check junk_main has "$z" "proj/main.js"
for j in node_modules '\.git/' __pycache__ '\.venv' '\.expo' '\.DS_Store'; do
	check "junk_excluded_$j" lacks_match "$z" "$j"
done
check junk_keeps_dist has "$z" "proj/dist/app.apk"
check junk_keeps_build has "$z" "proj/build/out.pdf"
for j in node_modules .git __pycache__ .venv .expo .DS_Store; do
	check "junk_reported_$j" grep -Fxq -- "$j" <(field skipped | tr ',' '\n')
done

# single_file
d=$ROOT/file; mkdir -p "$d"; echo r >"$d/report.pdf"
run "$d" "$d/report.pdf"
check single_file_name test "$(field archive)" = "$d/report.pdf.zip"
check single_file_entry has "$d/report.pdf.zip" "report.pdf"
check single_file_no_skipped test -z "$(field skipped)"

# multi_selection
d=$ROOT/out; mkdir -p "$d/y"; echo x >"$d/x.txt"; echo z >"$d/y/z.txt"
run "$d" "$d/x.txt" "$d/y"
check multi_name test "$(field archive)" = "$d/out.zip"
check multi_x has "$d/out.zip" "x.txt"
check multi_y has "$d/out.zip" "y/z.txt"

# two_parents
d=$ROOT/two; mkdir -p "$d/p1" "$d/p2/b"; echo a >"$d/p1/a.txt"; echo b >"$d/p2/b/c.txt"
run "$d/p1" "$d/p1/a.txt" "$d/p2/b"
check two_parents_a has "$d/p1/p1.zip" "a.txt"
check two_parents_b has "$d/p1/p1.zip" "b/c.txt"

# collision
d=$ROOT/coll; mkdir -p "$d/Tugas"; echo a >"$d/Tugas/a.txt"; echo old >"$d/Tugas.zip"
sum=$(md5sum <"$d/Tugas.zip")
run "$d" "$d/Tugas"; check collision_1 test "$(field archive)" = "$d/Tugas_1.zip"
run "$d" "$d/Tugas"; check collision_2 test "$(field archive)" = "$d/Tugas_2.zip"
check collision_original_untouched test "$(md5sum <"$d/Tugas.zip")" = "$sum"

# zip_of_zip
d=$ROOT/zz; mkdir -p "$d"; (cd "$d" && echo q >q && zip -q a.zip q && rm q)
run "$d" "$d/a.zip"
check zip_of_zip test "$(field archive)" = "$d/a.zip.zip"

# awkward_names
d=$ROOT/awk; mkdir -p "$d"
for n in "it's a dir" "Tugas Ölçü 日本" "-dash"; do
	mkdir -p "$d/$n"; echo f >"$d/$n/f.txt"
	run "$d" "$d/$n"
	check "awkward_rc[$n]" test "$RC" -eq 0
	check "awkward_entry[$n]" has "$d/$n.zip" "$n/f.txt"
done

# unreadable
d=$ROOT/unr; mkdir -p "$d/f"; echo ok >"$d/f/ok.txt"; echo no >"$d/f/no.txt"; chmod 000 "$d/f/no.txt"
run "$d" "$d/f"
check unreadable_rc test "$RC" -eq 0
check unreadable_flag test "$(field unreadable)" = 1
check unreadable_kept has "$d/f.zip" "f/ok.txt"

# readable flag is 0 normally
run "$ROOT/single" "$ROOT/single/Tugas"
check readable_flag test "$(field unreadable)" = 0

# no_partial: output folder not writable
d=$ROOT/ro; mkdir -p "$d/out" "$d/src"; echo a >"$d/src/a.txt"; chmod 555 "$d/out"
run "$d/out" "$d/src"
check no_partial_rc test "$RC" -ne 0
check no_partial_stderr test -s "$ROOT/err"
check no_partial_clean test -z "$(ls -A "$d/out")"
chmod 755 "$d/out"

# snap_path: run with the yazi snap's dirs first on PATH
d=$ROOT/snap; mkdir -p "$d/s"; echo a >"$d/s/a.txt"
OUT=$(PATH="/snap/yazi/current/usr/bin:/snap/yazi/current/bin:$PATH" "$SZ" "$d" "$d/s" 2>"$ROOT/err"); RC=$?
check snap_path_rc test "$RC" -eq 0
check snap_path_valid unzip -tqq "$d/s.zip"

# --- final-review fixes ---

# same_basename: src from two parents must not merge silently
d=$ROOT/samebase; mkdir -p "$d/p1/src" "$d/p2/src"
echo 1 >"$d/p1/src/same.txt"; echo 2 >"$d/p2/src/same.txt"
run "$d" "$d/p1/src" "$d/p2/src"
check same_basename_rc test "$RC" -ne 0
check same_basename_msg grep -q "src" "$ROOT/err"
check same_basename_no_zip test -z "$(ls "$d" | grep '\.zip$')"

# unreadable_folder: a locked subfolder must be reported
d=$ROOT/unrdir; mkdir -p "$d/f/locked"; echo s >"$d/f/locked/s.txt"; echo ok >"$d/f/ok.txt"; chmod 000 "$d/f/locked"
run "$d" "$d/f"
check unreadable_folder_rc test "$RC" -eq 0
check unreadable_folder_flag test "$(field unreadable)" = 1
chmod 755 "$d/f/locked"

# symlink_loop: must stop, not run forever
d=$ROOT/loop; mkdir -p "$d/proj/a" "$d/proj/b"; ln -s .. "$d/proj/a/up"; ln -s .. "$d/proj/b/up"
OUT=$(timeout 20 "$SZ" "$d" "$d/proj" 2>"$ROOT/err"); RC=$?
check symlink_loop_not_hung test "$RC" -ne 124
check symlink_loop_fails test "$RC" -ne 0
check symlink_loop_msg grep -qi "loop" "$ROOT/err"
check symlink_loop_clean test -z "$(ls -A "$d" | grep -v '^proj$')"

# interrupted: TERM/HUP mid-zip leaves nothing behind, and no visible temp file while running
for sig in TERM HUP; do
	d=$ROOT/int$sig; mkdir -p "$d/big"
	for i in 1 2 3; do head -c 60M /dev/urandom >"$d/big/f$i.bin"; done
	"$SZ" "$d" "$d/big" >/dev/null 2>&1 &
	pid=$!; sleep 0.7
	visible=$(ls "$d" | grep -v '^big$')
	kill -"$sig" "$pid"; wait "$pid" 2>/dev/null; sleep 1
	check "interrupted_${sig}_no_visible_temp" test -z "$visible"
	check "interrupted_${sig}_clean" test -z "$(ls -A "$d" | grep -v '^big$')"
done

# no_args
run "$ROOT"
check no_args_rc test "$RC" -ne 0

echo "---"; [ "$FAILS" -eq 0 ] && echo "ALL PASS" || echo "$FAILS FAILED"
exit $((FAILS > 0))
