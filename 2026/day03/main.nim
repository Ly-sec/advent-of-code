proc readMap(input: File): seq[string] =
  for line in input.lines:
    if result.len > 0 and line.len != result[0].len:
      raise newException(ValueError, "Map rows must have the same width")
    for cell in line:
      if cell notin {'.', '#'}:
        raise newException(ValueError, "Unknown map cell: " & $cell)
    result.add(line)

proc hasTree(grid: seq[string], x, y: int): bool =
  y >= 0 and y < grid.len and x >= 0 and x < grid[y].len and grid[y][x] == '#'

proc solve(grid: seq[string]): tuple[part1, part2: int64] =
  var trees: seq[tuple[x, y: int]]
  for y, row in grid:
    for x, cell in row:
      if cell == '#':
        trees.add((x: x, y: y))

  for i, first in trees:
    for j in i + 1 ..< trees.len:
      let second = trees[j]
      let dx = second.x - first.x
      let dy = second.y - first.y
      if dx <= 0:
        continue

      if grid.hasTree(first.x - dy, first.y + dx) and
          grid.hasTree(second.x - dy, second.y + dx):
        inc result.part2
        if dy == 0:
          inc result.part1

when isMainModule:
  let answers = solve(readMap(stdin))
  echo "Part 1: ", answers.part1
  echo "Part 2: ", answers.part2
