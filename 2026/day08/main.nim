import std/strutils

proc lengthAfter(seedLength, step: int64): int64 =
  seedLength + step * (step + 1) div 2

proc stepAt(seedLength, position: int64): int64 =
  var low = 1'i64
  var high = 1'i64
  while lengthAfter(seedLength, high) < position:
    low = high + 1
    high *= 2

  while low < high:
    let mid = low + (high - low) div 2
    if lengthAfter(seedLength, mid) < position:
      low = mid + 1
    else:
      high = mid
  result = low

proc letterAt(seed: string, position: int64): char =
  let seedLength = int64(seed.len)
  var index = position
  while index > seedLength:
    let step = stepAt(seedLength, index)
    let offset = index - lengthAfter(seedLength, step - 1)
    # The appended block contains positions 2 * step - 1 down to step.
    index = 2 * step - offset
  result = seed[int(index - 1)]

proc password(seed: string, start: int64, length: int): string =
  for i in 0 ..< length:
    result.add(letterAt(seed, start + int64(i)))

proc readValue(input: File): string =
  input.readLine().split(':', 1)[1].strip()

when isMainModule:
  let seed = readValue(stdin)
  let start = parseBiggestInt(readValue(stdin))
  let length = parseInt(readValue(stdin))
  echo "Part 1: ", password(seed, start, length)
  echo "Part 2: ", password(seed, start + 100_000_000_000_000'i64, length)
