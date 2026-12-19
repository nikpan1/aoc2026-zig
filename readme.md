# Advent of Code 2026 - Zig

Requires Zig 0.17.1. Run commands from the repository root.

```sh
zig build
zig build test
zig build run -- 1 1
zig build run -- 1 2 src/day1/input.local.txt
```

The arguments are day, part and an optional input path. Day and part both
default to 1. Each part prints `not implemented` until its `solve` function
returns an answer.

## Project structure

```text
src/
├── main.zig
├── lib.zig
├── day1/
│   ├── input.txt
│   ├── mod.zig
│   ├── part1.zig
│   └── part2.zig
...
└── day12/
```

Each day has the same layout. The default `input.txt` files are tracked
and empty. Keep personal puzzle inputs in the ignored `input.local.txt`
files and pass the path as the third argument.

Add Zig tests alongside each solution in the corresponding part file.
Run `zig build test` to check the runner and the puzzle modules.

---

**My previous Advent of Code attempts** · [2025](https://github.com/nikpan1/aoc2025-rust) · [2024](https://github.com/nikpan1/advent-of-code-2024) · [2023](https://github.com/nikpan1/advent-of-code-2023)
