type
  Direction = enum north, east, south, west
  Trace = enum obstruction, vertical, horizontal, downRight, downLeft,
    upRight, upLeft
  Point = tuple[x, y: int]
  Board = seq[seq[set[Trace]]]
  Components = object
    labels: seq[seq[int]]
    sizes: seq[int]
    total: int

const
  offsets: array[Direction, Point] = [(0, -1), (1, 0), (0, 1), (-1, 0)]
  connections: array[Direction, set[Trace]] = [
    {vertical, upRight, upLeft},
    {horizontal, downRight, upRight},
    {vertical, downRight, downLeft},
    {horizontal, downLeft, upLeft}
  ]
  printTimes: array[Trace, int64] = [0'i64, 2, 3, 5, 7, 11, 13]

proc readBoard(input: File): Board =
  for line in input.lines:
    if result.len > 0 and line.len != result[0].len:
      raise newException(ValueError, "Board rows must have the same width")
    var row: seq[set[Trace]]
    for cell in line:
      let options = case cell
        of '#': {obstruction}
        of '.': {vertical..upLeft}
        of '|': {vertical}
        of '-': {horizontal}
        of 'F': {downRight}
        of '7': {downLeft}
        of 'L': {upRight}
        of 'J': {upLeft}
        else: raise newException(ValueError, "Unknown board tile: " & $cell)
      row.add(options)
    result.add(row)

proc contains(board: Board, point: Point): bool =
  point.y >= 0 and point.y < board.len and
    point.x >= 0 and point.x < board[point.y].len

proc opposite(direction: Direction): Direction =
  Direction((ord(direction) + 2) mod 4)

proc repair(board: var Board) =
  var queue: seq[Point]
  for y, row in board:
    for x in 0 ..< row.len:
      queue.add((x, y))

  var head = 0
  while head < queue.len:
    let (x, y) = queue[head]
    inc head
    var options = board[y][x]

    for direction in Direction:
      let offset = offsets[direction]
      let neighbor = (x: x + offset.x, y: y + offset.y)
      let adjacent = if neighbor in board: board[neighbor.y][neighbor.x]
        else: {obstruction}
      let incoming = connections[opposite(direction)]

      if (adjacent * incoming) == {}:
        options = options - connections[direction]
      elif (adjacent - incoming) == {}:
        options = options * connections[direction]

    if options == {}:
      raise newException(ValueError, "Inconsistent traces at " & $(x, y))
    if options == board[y][x]:
      continue

    board[y][x] = options
    for offset in offsets:
      let neighbor = (x: x + offset.x, y: y + offset.y)
      if neighbor in board:
        queue.add(neighbor)

proc forcedComponents(board: Board): Components =
  result.sizes = @[0]
  for row in board:
    result.labels.add(newSeq[int](row.len))

  var queue: seq[Point]
  for y, row in board:
    for x, options in row:
      if obstruction in options or result.labels[y][x] != 0:
        continue

      let label = result.sizes.len
      queue.setLen(0)
      queue.add((x, y))
      result.labels[y][x] = label
      var head = 0
      while head < queue.len:
        let point = queue[head]
        inc head
        for direction in Direction:
          if (board[point.y][point.x] - connections[direction]) != {}:
            continue
          let offset = offsets[direction]
          let neighbor = (x: point.x + offset.x, y: point.y + offset.y)
          if result.labels[neighbor.y][neighbor.x] == 0:
            result.labels[neighbor.y][neighbor.x] = label
            queue.add(neighbor)

      result.sizes.add(queue.len)
      result.total += queue.len

proc preventSmallLoops(board: var Board, components: Components): bool =
  for y, row in board:
    for x, options in row:
      if options.card == 1:
        continue
      let label = components.labels[y][x]
      if components.sizes[label] == components.total:
        continue

      var remaining = options
      for direction in Direction:
        let connecting = options * connections[direction]
        if connecting == {} or connecting == options:
          continue
        let offset = offsets[direction]
        let neighbor = (x: x + offset.x, y: y + offset.y)
        # An extra edge within an existing path would close that path.
        if components.labels[neighbor.y][neighbor.x] == label:
          remaining = remaining - connecting

      if remaining == {}:
        raise newException(ValueError, "No valid trace at " & $(x, y))
      if remaining != options:
        board[y][x] = remaining
        result = true

proc finishCircuit(board: var Board) =
  while true:
    let components = forcedComponents(board)
    if not preventSmallLoops(board, components):
      for row in board:
        for options in row:
          if options.card != 1:
            raise newException(ValueError, "Unable to deduce every trace")
      if components.sizes.len != 2:
        raise newException(ValueError, "The traces do not form a single circuit")
      return
    repair(board)

proc printTime(board: Board): int64 =
  for y, row in board:
    for x, options in row:
      if options.card == 1:
        let factor = 1 + int64(y) + 1000 * int64(x)
        for trace in options:
          result += printTimes[trace] * factor

when isMainModule:
  var board = readBoard(stdin)
  repair(board)
  echo "Part 1: ", printTime(board)
  finishCircuit(board)
  echo "Part 2: ", printTime(board)
