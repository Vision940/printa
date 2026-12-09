#!/usr/bin/env bash

echo Testing printa nameref handling...

[[ ! -f dev/select-library ]] && {
  echo Please run from repo top level
  exit 1
}

library="$(bash dev/select-library zig-out printa)" || exit 1
enable -f "$library" printa || {
  echo "Have you run \`zig build\`?"
  exit 1
}

src=([0]=hello [5]=world)

declare -n src_ref=src
declare -n nested_ref=src_ref
declare -n missing_ref=nonexistent
declare -n element_ref='src[0]'

[[ "$(printa src)" == helloworld ]] || exit 1
[[ "$(printa src_ref)" == helloworld ]] || exit 1
[[ "$(printa nested_ref)" == helloworld ]] || exit 1

printa missing_ref && exit 1
printa element_ref && exit 1
printa src >/dev/full && exit 1

echo Success!
exit 0

