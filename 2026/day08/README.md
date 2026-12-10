# Word Pass

[Read the puzzle](https://adventofcode.com/2026/day/8)

## Approach

### Part 1

For the small start position, we could extend the seed one step at a
time. On step `n`, copy the letters at one-based positions `n` through
`2n - 1` in reverse order and append them to the string. Once the string
is long enough, take the requested slice.

### Part 2

Adding `100000000000000` to the start makes storing the extended
string impractical. Instead, follow each requested position back to
a letter in the seed.

After step `n`, the string has length `L(n) = s + n(n + 1)/2`, where
`s` is the seed length. Double an upper bound until the position fits,
then binary search for the first step `n` with `L(n) >= position`.

The letter was added at offset `position - L(n - 1)` within that step's
reversed block. The first appended letter came from position `2n - 1`
and the last from position `n`, so the previous position is
`2n - offset`.

Repeat with that smaller position until it lies inside the seed.
Look up the letter there and do the same for the rest of the password.
This approach works for both parts, so neither needs the extended string.

## Complexity

For a password of length `p`, largest requested position `N`, and seed
length `s`, both parts use:

- Time: O(p log N) to extract the password. Each search takes logarithmic
  time, and each backwards step reduces the position to O(sqrt(N)) or
  smaller, so the search costs shrink to a geometric series in log N.
- Space: O(s + p). Store the seed and password, with constant extra
  space for the position searches.

## Running

From `2026/`, with your input in `day08/input.txt`, run

```sh
nim r day08/main.nim < day08/input.txt
```
