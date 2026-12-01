# Dusty Shed

[Read the puzzle](https://adventofcode.com/2026/day/1)

## Approach

### Part 1

Count how often each ID appears using a `CountTable`. Find the most common
ID, multiply it into the answer, and remove it from the table. Repeat three
times to select three different IDs without sorting the whole table.

### Part 2

Use the same counts, but select the least common ID each time. Both parts
work on a copy of the table so their selections stay independent.

## Complexity

Let `n` be the number of input IDs and `k` the number of distinct IDs.
Since `k` cannot exceed `n`, both parts together use:

- Time: O(n) expected. Count the IDs once, then scan the table six times.
- Space: O(k). Store the counts and a working copy, reading one line at a time.

## Running

From `2026/`, with the development shell active and your input in
`day01/input.txt`:

```sh
nim r day01/main.nim < day01/input.txt
```

The program prints both answers, labelled `Part 1` and `Part 2`.
