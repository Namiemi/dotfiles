#!/usr/bin/env bash
# Exercises install.sh against throwaway HOME directories.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
fail=0
tmp_homes=()
newhome() { h=$(mktemp -d); tmp_homes+=("$h"); }
check() { if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; fail=1; fi; }

newhome; mkdir -p "$h/.config"
HOME=$h "$ROOT/install.sh" all >/dev/null 2>&1; rc=$?
check fresh_install_exits_0 '[ $rc -eq 0 ]'
check fresh_nvim_linked '[ -L "$h/.config/nvim" ]'
check fresh_bashrc_linked '[ -L "$h/.bashrc" ]'

newhome; mkdir -p "$h/.config"
HOME=$h "$ROOT/install.sh" shared >/dev/null 2>&1
check shared_only_skips_mint '[ ! -e "$h/.config/i3" ] && [ -L "$h/.config/kitty" ]'

newhome; mkdir -p "$h/.config/kitty"; touch "$h/.config/kitty/kitty.conf"
HOME=$h "$ROOT/install.sh" shared >/dev/null 2>&1; rc=$?
check conflict_exits_1 '[ $rc -eq 1 ]'
check conflict_stows_nothing '[ -z "$(find "$h" -type l)" ]'

HOME=$h "$ROOT/install.sh" bogus >/dev/null 2>&1; rc=$?
check bad_arg_exits_nonzero '[ $rc -ne 0 ]'

newhome; mkdir -p "$h/.config"
HOME=$h "$ROOT/install.sh" all >/dev/null 2>&1
HOME=$h "$ROOT/install.sh" all >/dev/null 2>&1; rc=$?
check rerun_is_idempotent '[ $rc -eq 0 ] && [ -L "$h/.config/nvim" ]'

rm -rf "${tmp_homes[@]}"
exit $fail
