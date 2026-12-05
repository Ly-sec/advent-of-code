# Perilous Pier

[Read the puzzle](https://adventofcode.com/2026/day/4)

## Approach

### Part 1

Try instruction lengths from one up to the barcode's length. For a length
`p`, every position with the same index modulo `p` uses the same printer
instruction, so its known colors must agree.

Keep one known color per instruction slot and ignore question marks.
Reject a length if two different colors land in the same slot. The first
valid length is the cheapest way to print that barcode.

The final repeat can be cut short, so the instruction length does not
need to divide the barcode's length. Add the minimum lengths for all barcodes.

### Part 2

Append all the lines to one barcode and run the same search on the result.
The colors stay in their original order; only the line breaks disappear.
Question marks still match any color.

## Complexity

For `N` barcode characters across all lines, both parts together use:

- Time: O(N²) in the worst case. Search the individual lines and the joined barcode.
- Space: O(N). Store the joined barcode and a candidate instruction pattern.

## Running

From `2026/`, with the development shell active and your input in
`day04/input.txt`:

```sh
nim r day04/main.nim < day04/input.txt
```

The program prints both answers, labelled `Part 1` and `Part 2`.
