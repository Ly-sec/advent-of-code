proc minimumInstructions(barcode: string): int =
  for color in barcode:
    if color notin {'r', 'o', 'y', 'g', 'b', 'v', '?'}:
      raise newException(ValueError, "Unknown barcode color: " & $color)

  for period in 1 .. barcode.len:
    var pattern = newString(period)
    var valid = true
    for i, color in barcode:
      if color == '?':
        continue

      let slot = i mod period
      if pattern[slot] != '\0' and pattern[slot] != color:
        valid = false
        break
      pattern[slot] = color

    if valid:
      return period

proc solve(input: File): tuple[part1, part2: int64] =
  var joined = ""
  for barcode in input.lines:
    result.part1 += int64(minimumInstructions(barcode))
    joined.add(barcode)

  result.part2 = int64(minimumInstructions(joined))

when isMainModule:
  let answers = solve(stdin)
  echo "Part 1: ", answers.part1
  echo "Part 2: ", answers.part2
