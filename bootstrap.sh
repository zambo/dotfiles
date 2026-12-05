#!/usr/bin/env bash
# Link packages into ~ with stow and install the git hooks.
# Usage: ./bootstrap.sh [package ...]   (default: every package dir)
set -euo pipefail
cd "$(dirname "$0")"

# Not stow packages (installed differently or kept for reference)
skip="nvim-opener root_configs"

if [ $# -gt 0 ]; then
  pkgs=("$@")
else
  pkgs=()
  for d in */; do
    d=${d%/}
    case " $skip " in *" $d "*) continue ;; esac
    pkgs+=("$d")
  done
fi

for p in "${pkgs[@]}"; do
  if stow --restow --target="$HOME" --ignore='\.DS_Store' "$p"; then
    echo "linked  $p"
  else
    echo "FAILED  $p (fix the conflict above, then rerun)" >&2
  fi
done

lefthook install
