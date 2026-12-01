import std/[strutils, tables]

proc readCounts(input: File): CountTable[int64] =
  result = initCountTable[int64]()
  for line in input.lines:
    let id = line.strip()
    if id.len > 0:
      result.inc(id.parseBiggestInt())

  if result.len < 3:
    raise newException(ValueError, "Expected at least three distinct IDs")

proc productOfThree(counts: CountTable[int64], mostCommon: bool): int64 =
  var remaining = counts
  result = 1
  for _ in 0 ..< 3:
    let id =
      if mostCommon:
        remaining.largest().key
      else:
        remaining.smallest().key
    result *= id
    remaining.del(id)

when isMainModule:
  let counts = readCounts(stdin)
  echo "Part 1: ", productOfThree(counts, mostCommon = true)
  echo "Part 2: ", productOfThree(counts, mostCommon = false)
