import std/strutils

const waypoints = "roygbv"

proc part2(counts: array[waypoints.len, int64]): int64 =
  var remaining = counts
  var current = 0

  for _ in 0 ..< waypoints.len:
    for distance in countdown(waypoints.len, 1):
      let target = (current + distance) mod waypoints.len
      if remaining[target] == 0:
        continue

      result += int64(distance) + (remaining[target] - 1) * int64(waypoints.len)
      remaining[target] = 0
      current = target
      break

proc solve(input: File): tuple[part1, part2: int64] =
  var current = 0
  var counts: array[waypoints.len, int64]

  while not input.endOfFile:
    let instruction = input.readChar()
    if instruction in Whitespace:
      continue

    let target = waypoints.find(instruction)
    if target < 0:
      raise newException(ValueError, "Unknown waypoint: " & $instruction)

    var distance = (target - current + waypoints.len) mod waypoints.len
    if distance == 0:
      distance = waypoints.len

    result.part1 += int64(distance)
    inc counts[target]
    current = target

  result.part2 = part2(counts)

when isMainModule:
  let answers = solve(stdin)
  echo "Part 1: ", answers.part1
  echo "Part 2: ", answers.part2
