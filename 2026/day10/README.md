# Icy Expanse

[Read the puzzle](https://adventofcode.com/2026/day/10)

## Approach

### Part 1

In the puzzle input, each robot lives in its own isolated maze with one
shelter. The robots cannot reach each other's paths, so there is no need
to coordinate their moves or choose between competing shelters.

Run a breadth-first search from each robot, visiting non-crystal tiles
in increasing distance from its starting position. The first shelter
reached gives the shortest possible route. Continue exploring the maze
to check that it contains no other robot. Since the mazes are disjoint,
a region's minimum instruction count is the sum of these distances.

### Part 2

During the same breadth-first search, assign each tile a local ID and
record where each of the four instructions takes the robot. A blocked
move leaves its ID unchanged. Record the reverse transitions too, including
blocked moves, because several positions may lead to the same destination.

A joint state is the list of all robot positions. Each broadcast applies
the same direction to every robot, including those already in shelters.
Searching every possible joint state would be too expensive, especially
for the region with twelve robots.

For every pair of robots, run a reverse breadth-first search from the
pair of shelters. In each reverse step, combine the predecessors of the
two positions for the same broadcast direction. This gives the exact
minimum number of instructions needed to finish that pair from any
pair of positions.

Use A* to search the full joint state space. The largest of the pairwise
distances is a lower bound on the number of remaining instructions:
any successful broadcast must finish every pair. Discard states from
which even one pair cannot reach its shelters. Prioritize states by
instructions used plus the lower bound, and remember the cheapest way
to reach each state. The first state extracted with all robots in their
shelters gives the minimum broadcast length.

For both parts, multiply the instruction counts for the individual
regions together using 64-bit integers.

## Complexity

For `n` tiles across all regions and `m` tiles in the largest region:

- Part 1 time: O(n). Every robot searches its own disjoint maze, visiting each
  reachable tile once.
- Part 1 space: O(m). Store one region, its visited tiles, and the search queue.

For Part 2, consider a region of size `m` with `k` robots, where robot
`i` has `v_i` accessible tiles. Let `P` be the sum of `v_i * v_j` over
all robot pairs, and `R` the number of joint states explored by A*.

- Time: O(m + P + R(k² + log R)), assuming expected constant-time hash
  table operations apart from hashing the position lists. The pairwise
  bounds are consistent, so A* expands a state at most once.
- Space: O(m + P + Rk). Store the maze transitions, pair distance tables,
  and the joint states in the priority queue and visited-state table.

In the worst case `R` can approach the product of the individual maze
sizes, but the pairwise bounds greatly reduce the search on this input.

## Running

From `2026/`, with your input in `day10/input.txt`, run

```sh
nim r day10/main.nim < day10/input.txt
```
