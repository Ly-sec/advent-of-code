import std/[options, rationals, sequtils, strutils, tables]

type
  Point = tuple[x, y: Rational[int]]
  # Each instruction gives an expression equal to zero.
  Expression = object
    terms: Table[string, Rational[int]]
    constant: Point
  Basis = Table[string, Expression]

const origin: Point = (0 // 1, 0 // 1)

proc parsePoint(text: string): Point =
  let parts = text.split(',')
  result = (parseInt(parts[0]).toRational, parseInt(parts[1]).toRational)

proc addTerm(expr: var Expression, name: string, amount: Rational[int]) =
  let coefficient = expr.terms.getOrDefault(name, 0 // 1) + amount
  if coefficient.num == 0:
    expr.terms.del(name)
  else:
    expr.terms[name] = coefficient

proc reduce(basis: Basis, expr: var Expression): string =
  while expr.terms.len > 0:
    let pivot = min(toSeq(expr.terms.keys))
    if pivot notin basis:
      return pivot
    let row = basis[pivot]
    let factor = expr.terms[pivot] / row.terms[pivot]
    for name, coefficient in row.terms:
      expr.addTerm(name, -(factor * coefficient))
    expr.constant.x -= factor * row.constant.x
    expr.constant.y -= factor * row.constant.y

proc readBasis(input: File): Basis =
  for line in input.lines:
    let words = line.splitWhitespace()
    if words.len == 0:
      continue
    let target = words[0]
    var row = Expression(constant: origin)
    row.terms[target] = -1 // 1
    case words[2]
    of "at":
      row.constant = parsePoint(words[3])
    of "between":
      row.terms[target] = -2 // 1
      row.addTerm(words[3], 1 // 1)
      row.addTerm(words[5], 1 // 1)
    else:
      row.addTerm(words[4], 1 // 1)
      row.constant = parsePoint(words[2])

    let pivot = result.reduce(row)
    if pivot.len > 0:
      result[pivot] = row
    elif row.constant != origin:
      raise newException(ValueError, "Conflicting instruction: " & line)

proc location(basis: Basis, name: string): Option[Point] =
  var expr = Expression(constant: origin)
  expr.terms[name] = 1 // 1
  if basis.reduce(expr).len == 0:
    return some(expr.constant)

proc formatCoordinate(value: Rational[int]): string =
  if value.den == 1: $value.num else: $value

when isMainModule:
  let basis = readBasis(stdin)
  for i, name in ["SHOVEL", "X"]:
    let position = basis.location(name)
    if position.isSome:
      let point = position.get()
      echo "Part ", i + 1, ": ", formatCoordinate(point.x), ",", formatCoordinate(point.y)
