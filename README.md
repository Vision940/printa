<p align="center">
  <a href="https://github.com/VisionEngine">
    <img src="https://raw.githubusercontent.com/VisionEngine/.github/main/assets/vision-engine.png"
         alt="Vision Engine" width="400">
  </a>
</p>

# printa

[![CI](https://github.com/Vision940/printa/actions/workflows/ci.yml/badge.svg)](https://github.com/Vision940/printa/actions/workflows/ci.yml)

Bash loadable builtin written in Zig to efficiently print indexed arrays.

`printa` exposes bash internals with the goal of supplying a fast method to print an array.

It uses bash internal function `array_walk()` to achieve this, running a printElement method on each element in the array.

Developed to speed up frame render in [gameserver](https://github.com/Vision940/gameserver).

Written in Zig because it's cool and I'm learning.

Originally, printa was meant to be "print ANSI." This is a first iteration on printa, and it currently just prints the array instead of doing anything fancy with ANSI.

Utilizes the same bash array handling as [cparr](https://github.com/Vision940/cparr).

Compatible with bash 4.4 and up.

## Help Text

```bash
> help printa
printa: printa [-hv] arr
    Print an indexed array.
        Prints all values of an indexed array in index order.
        Values are printed without separators or a trailing newline.
        Supports sparse arrays and namerefs.

        Options:
          -h, --help       print help
          -v, --version    print printa version

        Exit Status:
        Returns success unless an invalid option is supplied or an error occurs.
```

## Building

To build, just run `zig build` at project root.

Building with the `-Doptimize` flag set to `fast` (default) or `small` is recommended.

## Running

Once the library is built, follow these steps to use it:

```bash
enable -f "$(bash dev/select-library zig-out printa)" printa
help printa
type printa
```

The `tests/` directory has some scripts to run to test/compare `printa` to native bash array printing.

For more on enabling loadable builtins, check out the bash [manual](https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html#index-enable) or run `help enable` in a bash shell.

