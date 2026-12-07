import std/[sets, strutils, tables]

type
  Wires = Table[int, HashSet[int]]
  Point = tuple[x, y: int]

proc readWires(input: File): Wires =
  for line in input.lines:
    let parts = line.split('-')
    let light = parseInt(parts[0])
    for token in parts[1].split(','):
      let neighbor = parseInt(token)
      result.mgetOrPut(light, initHashSet[int]()).incl(neighbor)
      result.mgetOrPut(neighbor, initHashSet[int]()).incl(light)

proc centerLight(wires: Wires): int =
  var seen: HashSet[int]
  var layer: seq[int]
  for light, neighbors in wires:
    if neighbors.len < 4:
      seen.incl(light)
      layer.add(light)

  while layer.len > 1:
    var next: seq[int]
    for light in layer:
      for neighbor in wires[light]:
        if not seen.containsOrIncl(neighbor):
          next.add(neighbor)
    layer = next

  if layer.len == 0:
    raise newException(ValueError, "The grid has no single center light")
  result = layer[0]

proc distancesFrom(wires: Wires, start: int): Table[int, int] =
  var queue = @[start]
  result[start] = 0
  var head = 0
  while head < queue.len:
    let light = queue[head]
    inc head
    for neighbor in wires[light]:
      if neighbor notin result:
        result[neighbor] = result[light] + 1
        queue.add(neighbor)

proc coordinates(wires: Wires, anchors: array[1..3, Point], target: int): Point =
  var diagonals: Table[int, int]
  for corner, neighbors in wires:
    if neighbors.len != 2:
      continue
    let distance = distancesFrom(wires, corner)
    # From a left-hand corner, distance equals x + y or x - y plus a constant.
    for sign in [1, -1]:
      let offset = anchors[1].x + sign * anchors[1].y - distance[1]
      var matches = true
      for id in 2..3:
        if distance[id] + offset != anchors[id].x + sign * anchors[id].y:
          matches = false
          break
      if matches:
        diagonals[sign] = distance[target] + offset

  if diagonals.len != 2:
    raise newException(ValueError, "The anchor coordinates do not match the grid")
  let sum = diagonals[1]
  let difference = diagonals[-1]
  result = ((sum + difference) div 2, (sum - difference) div 2)

when isMainModule:
  const anchors: array[1..3, Point] = [(47, 30), (29, 59), (56, 35)]
  let wires = readWires(stdin)
  echo "Part 1: ", centerLight(wires)
  let target = coordinates(wires, anchors, 2026)
  echo "Part 2: ", target.x, ",", target.y
