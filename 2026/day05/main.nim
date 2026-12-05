import std/[sets, strformat, strutils]

proc readButtons(input: File): seq[string] =
  for token in input.readAll().splitWhitespace():
    if token.len < 3 or token[0] != '[' or token[^1] != ']':
      raise newException(ValueError, "Invalid button: " & token)
    result.add(token[1 .. ^2])

proc press(value: int64, button: string): int64 =
  case button
  of "oct":
    result = parseBiggestInt(fmt"{value:o}")
  of "bksp":
    result = value div 10
  else:
    if button[0] == '*':
      result = value * parseBiggestInt(button[1 .. ^1])
    elif button[0] == '/':
      result = value div parseBiggestInt(button[1 .. ^1])
    elif "->" in button:
      let parts = button.split("->")
      result = parseBiggestInt(($value).replace(parts[0], parts[1]))
    else:
      result = parseBiggestInt($value & button)

proc sumReachable(
    buttons: seq[string], maxPresses: int = int.high, maxValue: int64 = int64.high
): int64 =
  var seen = [0'i64].toHashSet()
  var frontier = @[0'i64]
  var presses = 0

  while frontier.len > 0 and presses < maxPresses:
    var next: seq[int64]
    for value in frontier:
      for button in buttons:
        let updated = press(value, button)
        if updated > maxValue:
          continue
        if not seen.containsOrIncl(updated):
          next.add(updated)
    frontier = next
    inc presses

  for value in seen:
    result += value

when isMainModule:
  let buttons = readButtons(stdin)
  echo "Part 1: ", sumReachable(buttons, maxPresses = 3)
  echo "Part 2: ", sumReachable(buttons, maxValue = 9999)
