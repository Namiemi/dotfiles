#!/usr/bin/env bash
# Exercises install.sh against throwaway HOME directories.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd)
fail=0
check() { if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; fail=1; fi; }

h=$(mktemp -d); mkdir -p "$h/.config"
HOME=$h "$ROOT/install.sh" all >/dev/null 2>&1; rc=$?
check fresh_install_exits_0 '[ $rc -eq 0 ]'
check fresh_nvim_linked '[ -L "$h/.config/nvim" ]'
check fresh_bashrc_linked '[ -L "$h/.bashrc" ]'

h=$(mktemp -d); mkdir -p "$h/.config"
HOME=$h "$ROOT/install.sh" shared >/dev/null 2>&1
check shared_only_skips_mint '[ ! -e "$h/.config/i3" ] && [ -L "$h/.config/kitty" ]'

h=$(mktemp -d); mkdir -p "$h/.config/kitty"; touch "$h/.config/kitty/kitty.conf"
HOME=$h "$ROOT/install.sh" shared >/dev/null 2>&1; rc=$?
check conflict_exits_1 '[ $rc -eq 1 ]'
check conflict_stows_nothing '[ -z "$(find "$h" -type l)" ]'

HOME=$h "$ROOT/install.sh" bogus >/dev/null 2>&1; rc=$?
check bad_arg_exits_nonzero '[ $rc -ne 0 ]'

"$ROOT/install.sh" all >/dev/null 2>&1; rc=$?
check idempotent_on_real_home '[ $rc -eq 0 ] && [ -z "$(git -C "$ROOT" status --porcelain)" ]'

exit $fail
