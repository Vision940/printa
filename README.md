<p align="center">
  <a href="https://github.com/VisionEngine">
    <img src="https://raw.githubusercontent.com/VisionEngine/.github/main/assets/vision-engine.png"
         alt="Vision Engine" width="400">
  </a>
</p>

# printa

[![CI](https://github.com/Vision940/printa/actions/workflows/ci.yml/badge.svg)](https://github.com/Vision940/printa/actions/workflows/ci.yml)

Bash loadable builtin written in Zig to efficiently print indexed arrays with ANSI optimization.

`printa` exposes bash internals with the goal of supplying a fast method to print an array.

It uses bash internal function `array_walk()` to achieve this, running a printElement method on each element in the array.

Developed specifically to speed up frame render in [gameserver](https://github.com/Vision940/gameserver).

Written in Zig because it's cool and I'm learning.

Utilizes the same bash array handling as [cparr](https://github.com/Vision940/cparr).

Compatible with bash 4.4 and up.

## Help Text

```bash
> help printa
printa: printa [-hv] arr
    Print an indexed array with ANSI optimization.
        Prints all values of an indexed array in index order.
        Values are printed without separators or a trailing newline.
        Supports sparse arrays and namerefs.

        If the array elements contain ANSI bg/fg sequences, redundant
          sequences will be optimized out.

        Options:
          -h, --help       print help
          -v, --version    print printa version

        Exit Status:
        Returns success unless an invalid option is supplied or an error occurs.
```

## ANSI Optimization Details

This builtin is specifically tuned to optimize out redundant bg/fg ANSI sequences in the format `^[[48;2;r;g;b;38;2;r;g;bm`.

These ANSI sequences are used in almost every gameserver frame cell.

If an array doesn't have matching ANSI to optimize, `printa` simply prints it directly to the screen with no separator or newline.

If ANSI escapes are present in an array, `printa` will print a final reset sequence after the array.

ANSI optimization assumes output state has been reset (`^[[0m`) before printing.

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

