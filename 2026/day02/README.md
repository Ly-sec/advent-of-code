# Fulminating Farmland

[Read the puzzle](https://adventofcode.com/2026/day/2)

## Approach

### Part 1

Track the robot's current color as an index in `roygbv`, starting at red.
For each instruction, subtract the current index from the target index and
wrap around the six colors to get the distance.

A distance of zero means the next matching waypoint is a full cycle ahead,
so move six steps instead. Add each move to the total and update the color.

### Part 2

Count how many instructions remain for each color. Starting at red, check
moves from six steps down to one and pick the first color still available.

Once that color is reached, every remaining copy gives a six-step move,
so use them all together. A batch of `c` instructions adds the initial
distance plus `6 * (c - 1)`. Remove that color and repeat.

## Complexity

For a program of length `n`, both parts together use:

- Time: O(n). Read the program once, then process at most six color batches.
- Space: O(1). Keep six counters and read the program one character at a time.

## Running

From `2026/`, with the development shell active and your input in
`day02/input.txt`:

```sh
nim r day02/main.nim < day02/input.txt
```

The program prints both answers, labelled `Part 1` and `Part 2`.
