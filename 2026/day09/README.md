# Soft Serve Machine

[Read the puzzle](https://adventofcode.com/2026/day/9)

## Approach

### Part 1

Keep a set of possible shapes for each tile. A damaged trace starts with
all six shapes, while intact traces and obstructions have only one option.
Adjacent tiles must agree on whether a trace crosses their shared edge.
Treat the area outside the board like an obstruction.

Check each tile against its four neighbors. If none of a neighbor's possible
shapes connect to this tile, eliminate shapes that connect in that direction.
If every possible neighbor shape connects to this tile, keep only the
shapes that connect in that direction.

Start with every tile in a queue. Whenever a tile loses a possible shape,
put its neighbors back in the queue so they can use the new information.
Stop when no further shapes can be eliminated. Only count tiles with a
single remaining shape, multiplying its base print time by `1 + y + 1000x`.
Obstructions have zero print time.

### Part 2

Every trace has two connections, but now all traces must belong to a
single closed loop. Group the tiles by following connections that appear
in every remaining shape. Each group is a path (possibly a single tile)
or a closed loop.

If two tiles in the same group could gain a new connection, that edge
would close the path into a loop. Unless the group already contains all
the trace tiles, eliminate the shapes that would make that connection.
An already forced connection is not a new edge and stays in place.

Run the local repair from Part 1 again after these eliminations, then
rebuild the groups and repeat. This is enough to resolve every trace on
the puzzle input. Check that exactly one connected group remains and
calculate the print time of the completed board.

## Complexity

For `n` tiles on the board:

- Part 1 time: O(n). Each tile has at most six possible shapes and four
  neighbors, so it can cause only a constant number of extra queue entries.
- Part 2 time: O(nr) for `r` rounds of loop elimination and local repair.
  Each round takes O(n) time and removes at least one possible shape,
  giving O(n²) worst-case time.
- Space: O(n). Store the board's possible shapes and the queue of tiles to check.
  Part 2 also stores the component labels and sizes.

## Running

From `2026/`, with your input in `day09/input.txt`, run

```sh
nim r day09/main.nim < day09/input.txt
```
