import std/[heapqueue, sequtils, tables]

type
  Point = tuple[x, y: int]
  Region = seq[string]
  Maze = object
    moves: seq[array[4, int]]
    previous: seq[array[4, seq[int]]]
    shelter, distance: int
  PairDistances = object
    first, second, width: int
    distances: seq[int]
  SearchNode = object
    positions: seq[int]
    steps, estimate: int

const offsets: array[4, Point] = [(0, -1), (0, 1), (-1, 0), (1, 0)]

proc contains(region: Region, point: Point): bool =
  point.y >= 0 and point.y < region.len and
    point.x >= 0 and point.x < region[point.y].len

proc readMaze(region: Region, start: Point, ids: var seq[seq[int]]): Maze =
  var queue = @[(point: start, distance: 0)]
  ids[start.y][start.x] = 0
  result.shelter = -1
  var head = 0

  while head < queue.len:
    let (point, distance) = queue[head]
    let id = head
    inc head
    case region[point.y][point.x]
    of '@':
      if point != start:
        raise newException(ValueError, "Robots share a maze")
    of 'S':
      if result.shelter >= 0:
        raise newException(ValueError, "Multiple shelters in one maze")
      result.shelter = id
      result.distance = distance
    else: discard

    var moves: array[4, int]
    for direction, offset in offsets:
      let next = (x: point.x + offset.x, y: point.y + offset.y)
      if next notin region or region[next.y][next.x] == '#':
        moves[direction] = id
      else:
        if ids[next.y][next.x] < 0:
          ids[next.y][next.x] = queue.len
          queue.add((point: next, distance: distance + 1))
        moves[direction] = ids[next.y][next.x]
    result.moves.add(moves)

  if result.shelter < 0:
    raise newException(ValueError, "Robot has no reachable shelter")

  result.previous = newSeq[array[4, seq[int]]](result.moves.len)
  for id, moves in result.moves:
    for direction, target in moves:
      result.previous[target][direction].add(id)

proc readMazes(region: Region): seq[Maze] =
  var ids: seq[seq[int]]
  for row in region:
    ids.add(newSeqWith(row.len, -1))

  for y, row in region:
    for x, cell in row:
      if cell == '@':
        result.add(readMaze(region, (x, y), ids))

proc pairDistances(a, b: Maze): seq[int] =
  let width = b.moves.len
  result = newSeqWith(a.moves.len * width, -1)
  let goal = a.shelter * width + b.shelter
  var queue = @[goal]
  result[goal] = 0
  var head = 0

  # A broadcast predecessor must lead both robots here in the same direction.
  while head < queue.len:
    let state = queue[head]
    inc head
    let first = state div width
    let second = state mod width
    for direction in 0 ..< offsets.len:
      for x in a.previous[first][direction]:
        for y in b.previous[second][direction]:
          let previous = x * width + y
          if result[previous] < 0:
            result[previous] = result[state] + 1
            queue.add(previous)

proc lowerBound(pairs: seq[PairDistances], positions: seq[int]): int =
  for pair in pairs:
    let state = positions[pair.first] * pair.width + positions[pair.second]
    let distance = pair.distances[state]
    if distance < 0:
      return -1
    result = max(result, distance)

proc `<`(a, b: SearchNode): bool =
  if a.estimate == b.estimate: a.steps > b.steps
  else: a.estimate < b.estimate

proc minimumBroadcast(mazes: seq[Maze]): int =
  if mazes.len == 0:
    return 0
  if mazes.len == 1:
    return mazes[0].distance

  var pairs: seq[PairDistances]
  for i, a in mazes:
    for j in i + 1 ..< mazes.len:
      let b = mazes[j]
      pairs.add(PairDistances(first: i, second: j, width: b.moves.len,
        distances: pairDistances(a, b)))

  let start = newSeq[int](mazes.len)
  let goal = mazes.mapIt(it.shelter)
  let initialBound = lowerBound(pairs, start)
  if initialBound < 0:
    raise newException(ValueError, "No broadcast can reach all shelters")

  var best: Table[seq[int], int]
  var queue: HeapQueue[SearchNode]
  best[start] = 0
  queue.push(SearchNode(positions: start, estimate: initialBound))

  while queue.len > 0:
    let current = queue.pop()
    if best[current.positions] != current.steps:
      continue
    if current.positions == goal:
      return current.steps

    let steps = current.steps + 1
    for direction in 0 ..< offsets.len:
      var next = newSeq[int](mazes.len)
      for i, maze in mazes:
        next[i] = maze.moves[current.positions[i]][direction]
      if best.getOrDefault(next, high(int)) <= steps:
        continue

      let bound = lowerBound(pairs, next)
      if bound < 0:
        continue
      best[next] = steps
      queue.push(SearchNode(positions: next, steps: steps, estimate: steps + bound))

  raise newException(ValueError, "No broadcast can reach all shelters")

iterator readRegions(input: File): Region =
  var region: Region
  for line in input.lines:
    if line.len == 0:
      if region.len > 0:
        yield region
        region.setLen(0)
    else:
      region.add(line)

  if region.len > 0:
    yield region

proc solve(input: File): tuple[part1, part2: int64] =
  result = (1'i64, 1'i64)
  for region in readRegions(input):
    let mazes = readMazes(region)
    var total = 0'i64
    for maze in mazes:
      total += int64(maze.distance)
    result.part1 *= total
    result.part2 *= int64(minimumBroadcast(mazes))

when isMainModule:
  let answers = solve(stdin)
  echo "Part 1: ", answers.part1
  echo "Part 2: ", answers.part2
