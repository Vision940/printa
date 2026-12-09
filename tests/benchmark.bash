#!/usr/bin/env bash

[[ ! -f dev/select-library ]] && {
  echo Please run from repo top level
  exit 1
}

library="$(bash dev/select-library zig-out printa)" || exit 1
enable -f "$library" printa || {
  echo "Have you run \`zig build\`?"
  exit 1
}

_test=({1..1000000})
echo bash:
time printf '%s' "${_test[@]}" 1>/dev/null
echo

wait

echo printa:
time printa _test 1>/dev/null
echo

