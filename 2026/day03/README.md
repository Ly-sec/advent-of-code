# Foggy Forest

[Read the puzzle](https://adventofcode.com/2026/day/3)

## Approach

### Part 1

Collect the tree coordinates in row order. For each horizontal pair of
trees, use their distance as the side length and check the two corners
directly below them.

Only the corners matter. Trees inside the square do not affect the count.

### Part 2

Include edges that slope down to the right as well. If the edge moves
`(dx, dy)`, rotating it 90 degrees gives `(-dy, dx)`. Add that offset to
both endpoints to find the other two corners, then check for trees.

Every square has exactly one clockwise edge pointing right and either
down or horizontally, so this counts each square once. Horizontal edges
also contribute to Part 1.

## Complexity

For a map with height `h`, width `w`, and `t` trees, both parts together use:

- Time: O(h \* w + t²). Read the map and check each pair of trees.
- Space: O(h \* w). Store the map and tree coordinates.

The pair checks only do integer arithmetic and two map lookups.

## Running

From `2026/`, with the development shell active and your input in
`day03/input.txt`:

```sh
nim r day03/main.nim < day03/input.txt
```

The program prints both answers, labelled `Part 1` and `Part 2`.
