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
src2=(h e l l o '' ' ' m y ' ' n a m e ' ' i s ' ' p '' r i n t a)
src3=(
  '[48;2;48;48;48;38;2;48;48;48m▄'
  '[48;2;48;48;48;38;2;48;48;48m▄'
  '[48;2;48;48;48;38;2;48;48;48m▄[0m'
  '▄'
  '▄'
  '▄[0m'
  '[48;2;158;158;158;38;2;48;48;48m▄[0m'
  '[48;2;168;168;168;38;2;46;52;54mQ'
  'Q'
  'Q[0m'
  'Q'
  'Q'
  'Q'
  '[48;2;168;168;168;38;2;46;52;54mt[0m'
)

declare -n src_ref=src
declare -n nested_ref=src_ref
declare -n missing_ref=nonexistent
declare -n element_ref='src[0]'

printa src | cat -A
echo
[[ "$(printa src)" == helloworld ]] || exit 1

printa src_ref | cat -A
echo
[[ "$(printa src_ref)" == helloworld ]] || exit 1

printa nested_ref | cat -A
echo
[[ "$(printa nested_ref)" == helloworld ]] || exit 1

printa missing_ref && exit 1
printa element_ref && exit 1

echo Testing printa space and empty element handling...

printa src2 | cat -A
echo
[[ "$(printa src2)" == "hello my name is printa" ]] || exit 1

echo Testing printa ANSI handling...

printa src3 | cat -A
echo
[[ "$(printa src3)" == '[48;2;48;48;48;38;2;48;48;48m▄▄▄[0m▄▄▄[0m[48;2;158;158;158;38;2;48;48;48m▄[48;2;168;168;168;38;2;46;52;54mQQQ[0mQQQ[48;2;168;168;168;38;2;46;52;54mt[0m' ]] || exit 1

echo Testing printa output handling...

printa src >/dev/full && exit 1

wait

echo Success!
exit 0

