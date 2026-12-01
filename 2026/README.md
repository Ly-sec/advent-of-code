# Advent of Code 2026

My solutions to [Advent of Code 2026](https://adventofcode.com/2026).
This year I'm using Nim.

Each day has its own folder, with a `main.nim` solution and a `README.md`.
The README links to the puzzle and explains the approach and complexity for
both parts.
Puzzle inputs stay local and aren't included in the repo.

## Running a solution

Save your Day 1 input as `2026/day01/input.txt`, then run these commands from
the repository root:

```sh
cd 2026
nix develop
nim r day01/main.nim < day01/input.txt
```

The Nix shell includes Nim and the development tools. If you use direnv,
run `direnv allow` inside `2026/` to load the shell automatically.
