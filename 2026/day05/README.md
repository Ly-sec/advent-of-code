# Rhythmic Factory

[Read the puzzle](https://adventofcode.com/2026/day/5)

## Approach

### Part 1

Start at zero and explore the display values one button press at a time.
Apply every button to each new value, stopping after three levels.

Keep a set of every value reached, including zero. The first visit uses
the fewest presses, so revisiting a value cannot add anything new within
the limit. Sum the set to count each number once.

Appending and replacing digits produce a number again, removing any
leading zeros. For `oct`, format the current value in base eight and
read those digits as the new decimal display.

### Part 2

Use the same search without the three-press limit. Skip moves that would
produce a value above `9999`: the microwave keeps its current value,
which is already in the visited set.

There are only 10,000 possible displays. Once no new values are found,
the set contains every reachable number, so sum it as before.

## Complexity

With `b` buttons and fixed-width integer values:

### Part 1

- Time: O(b³) expected. At most `b + b² + b³` button applications.
- Space: O(b³). Store the distinct display values and the current search layer.

Repeated values reduce the actual amount of work.

### Part 2

Let `s` be the number of reachable displays, at most 10,000.

- Time: O(b × s) expected. Apply each button once per reachable display.
- Space: O(s). Keep the visited values and the current search layer.

## Running

From `2026/`, with the development shell active and your input in
`day05/input.txt`:

```sh
nim r day05/main.nim < day05/input.txt
```

The program prints both answers, labelled `Part 1` and `Part 2`.
