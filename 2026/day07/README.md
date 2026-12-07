# Lava Flows

[Read the puzzle](https://adventofcode.com/2026/day/7)

## Approach

### Part 1

Write each instruction as an equation between points. An absolute
position fixes a point, an offset fixes the difference between two
points, and a midpoint gives `2M = A + B`. The same coefficients
apply to both coordinates. For the shovel, its two endpoints can be
found directly from the instructions and averaged.

### Part 2

Finding `X` requires combining equations whose endpoints are still
unknown. For example, if `M` is halfway between `A` and `B`, and
`B = A + d`, substitution gives `M = A + d/2`. Knowing `M` now
fixes both endpoints.

Use sparse Gaussian elimination for both parts. In each equation, take
the alphabetically first remaining name. If a stored equation starts
with that name, subtract a multiple of it to cancel the name. Otherwise,
store the new equation under that name for later use.

Apply the same substitutions to the single name `SHOVEL` or `X`.
When every name cancels, the remaining constant is the requested
coordinate pair. Rational arithmetic keeps the substitutions exact,
and unrelated locations can stay unknown.

## Complexity

For `n` instructions and `v` location names, reducing one equation
can take up to `v` substitutions, each touching up to `v` terms.
This gives O(nv²) time and O(v²) space in the dense case, assuming
fixed-width arithmetic and expected constant-time table operations.
Sparse rows reduce the work on the puzzle input.

## Running

From `2026/`, with your input in `day07/input.txt`, run

```sh
nim r day07/main.nim < day07/input.txt
```
