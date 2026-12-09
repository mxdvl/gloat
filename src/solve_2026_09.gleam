import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> echo
  |> fill
  |> echo

  "-1"
}

fn fill(board: Dict(Point, Trace)) {
  let knowns =
    board
    |> dict.fold(dict.new(), fn(knowns, point, trace) {
      let Point(x, y) = point
      let north = board |> dict.get(Point(x, y - 1)) |> result.unwrap(Unknown)
      let east = board |> dict.get(Point(x + 1, y)) |> result.unwrap(Unknown)
      let south = board |> dict.get(Point(x, y + 1)) |> result.unwrap(Unknown)
      let west = board |> dict.get(Point(x - 1, y)) |> result.unwrap(Unknown)

      let known = case trace, north, east, south, west {
        Unknown, Obstruction, Obstruction, _, _ -> SouthWest
        Unknown, _, Obstruction, Obstruction, _ -> NorthWest
        Unknown, _, _, Obstruction, Obstruction -> NorthEast
        Unknown, Obstruction, _, _, Obstruction -> SouthEast
        Unknown, SouthWest, _, NorthEast, _ -> NorthSouth
        // todo more
        _, _, _, _, _ -> Unknown
      }
      case known {
        Unknown -> knowns
        known -> knowns |> dict.insert(point, known)
      }
    })

  case knowns |> dict.size {
    0 -> board
    _ -> fill(board |> dict.merge(knowns))
  }
}

pub fn part_two(input: String) -> String {
  input
  |> parse

  "-1"
}

type Point {
  Point(x: Int, y: Int)
}

type Trace {
  Unknown
  Obstruction
  NorthSouth
  NorthEast
  SouthEast
  SouthWest
  NorthWest
  EastWest
}

fn parse(input: String) -> Dict(Point, Trace) {
  let board =
    input
    |> string.trim
    |> string.split("\n")
    |> list.index_map(fn(line, y) {
      line
      |> string.split("")
      |> list.index_map(fn(character, x) {
        let trace = case character {
          "|" -> NorthSouth
          "L" -> NorthEast
          "F" -> SouthEast
          "J" -> NorthWest
          "7" -> SouthWest
          "-" -> EastWest
          "#" -> Obstruction
          _ -> Unknown
        }
        #(Point(x, y), trace)
      })
    })
    |> list.flatten
    |> dict.from_list

  let #(width, height) =
    board
    |> dict.fold(#(0, 0), fn(dimensions, point, _) {
      let #(width, height) = dimensions
      let width = int.max(width, point.x)
      let height = int.max(height, point.y)
      #(width, height)
    })

  let north =
    list.range(0, width)
    |> list.map(fn(x) { #(Point(x, -1), Obstruction) })
    |> dict.from_list
  let south =
    list.range(0, width)
    |> list.map(fn(x) { #(Point(x, height + 1), Obstruction) })
    |> dict.from_list
  let east =
    list.range(0, height)
    |> list.map(fn(y) { #(Point(width + 1, y), Obstruction) })
    |> dict.from_list
  let west =
    list.range(0, height)
    |> list.map(fn(y) { #(Point(0, y), Obstruction) })
    |> dict.from_list

  board
  |> dict.merge(north)
  |> dict.merge(south)
  |> dict.merge(east)
  |> dict.merge(west)
}
