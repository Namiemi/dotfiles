#!/usr/bin/env bash
# Symlink configs into $HOME with GNU Stow.
# Usage: ./install.sh [shared|mint|all]   (default: all)
set -euo pipefail

cd "$(dirname "$0")"

case "${1:-all}" in
  shared) groups=(shared) ;;
  mint)   groups=(mint) ;;
  all)    groups=(shared mint) ;;
  *) echo "usage: $0 [shared|mint|all]" >&2; exit 2 ;;
esac

if ! command -v stow >/dev/null 2>&1; then
  echo "stow is not installed (sudo apt install stow)" >&2
  exit 1
fi

mkdir -p "$HOME/.config"

ok=1
for g in "${groups[@]}"; do
  for p in "$g"/*/; do
    p=$(basename "$p")
    if ! out=$(stow -n -d "$g" -t "$HOME" "$p" 2>&1); then
      echo "conflict in $g/$p:" >&2
      echo "$out" >&2
      ok=0
    fi
  done
done

if [ "$ok" -eq 0 ]; then
  echo "nothing was linked; move the files above out of the way and rerun" >&2
  exit 1
fi

for g in "${groups[@]}"; do
  for p in "$g"/*/; do
    stow -d "$g" -t "$HOME" "$(basename "$p")"
  done
done
echo "linked: ${groups[*]}"
