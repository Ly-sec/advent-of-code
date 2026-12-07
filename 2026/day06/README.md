# Obscured Airfield

[Read the puzzle](https://adventofcode.com/2026/day/6)

## Approach

### Part 1

Record each wire at both ends. Interior lights have four neighbors, so
the lights with fewer than four neighbors form the outer ring.

Start a breadth-first search from the whole outer ring. Each new layer
is one wire farther from the nearest edge. In an odd square, the last
layer contains just the center light. Return its ID.

### Part 2

Find the four corners by looking for lights with two neighbors. Run a
breadth-first search from each corner to measure wire distances. From the
lower-left corner, each step right or up adds one to the distance, so
`x + y` equals that distance plus a constant. From the upper-left corner,
the same holds for `x - y`.

Try both formulas at each corner. Light 1 fixes the constant for each
formula, and the known coordinates of lights 2 and 3 identify which
corner fits. Apply the matching formulas to light 2026 to get its sum
`x + y` and difference `x - y`. Adding these gives `2x`, and subtracting
the difference from the sum gives `2y`.

## Complexity

With `n` lights, each light has at most four neighbors. Part 1 searches
the grid once and Part 2 searches it once per corner, so both parts take
O(n) expected time and O(n) space.

## Running

From `2026/`, with the development shell active and your input in
`day06/input.txt`, run

```sh
nim r day06/main.nim < day06/input.txt
```

The program prints the center light ID for Part 1 and the coordinates
of light 2026 as `x,y` for Part 2.
