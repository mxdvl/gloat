import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> deduce
  |> show
  |> count
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  input
  |> parse

  "-1"
}

fn count(board: Dict(Point, Trace)) -> Int {
  use count, point, trace <- dict.fold(board, 0)

  let base = case trace {
    NorthSouth -> 2
    EastWest -> 3
    SouthEast -> 5
    SouthWest -> 7
    NorthEast -> 11
    NorthWest -> 13
    Unknown -> 0
    Obstruction -> 0
  }

  let factor = 1 + point.y + point.x * 1000

  count + base * factor
}

fn deduce(board: Dict(Point, Trace)) {
  let knowns =
    board
    |> dict.fold(dict.new(), fn(knowns, point, trace) {
      let Point(x, y) = point
      let north = board |> dict.get(Point(x, y - 1)) |> result.unwrap(Unknown)
      let east = board |> dict.get(Point(x + 1, y)) |> result.unwrap(Unknown)
      let south = board |> dict.get(Point(x, y + 1)) |> result.unwrap(Unknown)
      let west = board |> dict.get(Point(x - 1, y)) |> result.unwrap(Unknown)

      let north = case north {
        SouthEast -> Yes
        SouthWest -> Yes
        NorthSouth -> Yes
        Unknown -> Maybe
        _ -> No
      }
      let east = case east {
        NorthWest -> Yes
        SouthWest -> Yes
        EastWest -> Yes
        Unknown -> Maybe
        _ -> No
      }
      let south = case south {
        NorthWest -> Yes
        NorthEast -> Yes
        NorthSouth -> Yes
        Unknown -> Maybe
        _ -> No
      }
      let west = case west {
        SouthEast -> Yes
        NorthEast -> Yes
        EastWest -> Yes
        Unknown -> Maybe
        _ -> No
      }

      let known = case trace, north, east, south, west {
        Unknown, Yes, Yes, _, _ -> NorthEast
        Unknown, _, _, No, No -> NorthEast

        Unknown, Yes, _, Yes, _ -> NorthSouth
        Unknown, _, No, _, No -> NorthSouth

        Unknown, Yes, _, _, Yes -> NorthWest
        Unknown, _, No, No, _ -> NorthWest

        Unknown, _, Yes, _, Yes -> EastWest
        Unknown, No, _, No, _ -> EastWest

        Unknown, _, _, Yes, Yes -> SouthWest
        Unknown, No, No, _, _ -> SouthWest

        Unknown, _, Yes, Yes, _ -> SouthEast
        Unknown, No, _, _, No -> SouthEast

        _, _, _, _, _ -> Unknown
      }
      case known {
        Unknown -> knowns
        known -> knowns |> dict.insert(point, known)
      }
    })

  case knowns |> dict.size {
    0 -> board
    _ -> deduce(board |> dict.merge(knowns))
  }
}

pub type Point {
  Point(x: Int, y: Int)
}

pub type Trace {
  Unknown
  Obstruction
  NorthSouth
  NorthEast
  SouthEast
  SouthWest
  NorthWest
  EastWest
}

type Connection {
  Yes
  No
  Maybe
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
    list.range(-1, width + 1)
    |> list.map(fn(x) { #(Point(x, -1), Obstruction) })
    |> dict.from_list
  let south =
    list.range(-1, width + 1)
    |> list.map(fn(x) { #(Point(x, height + 1), Obstruction) })
    |> dict.from_list
  let east =
    list.range(0, height)
    |> list.map(fn(y) { #(Point(width + 1, y), Obstruction) })
    |> dict.from_list
  let west =
    list.range(0, height)
    |> list.map(fn(y) { #(Point(-1, y), Obstruction) })
    |> dict.from_list

  board
  |> dict.merge(north)
  |> dict.merge(south)
  |> dict.merge(east)
  |> dict.merge(west)
}

/// Print the board and hand it back, so it can sit in the middle of a pipeline.
pub fn show(board: Dict(Point, Trace)) -> Dict(Point, Trace) {
  io.println("\n" <> draw(board))
  board
}

/// Draw the board as text, one line per `y` and one character per `x`, from
/// the top left of its bounding box. Points that are not on the board are blank.
pub fn draw(board: Dict(Point, Trace)) -> String {
  let points = board |> dict.keys
  let #(min_x, max_x) = points |> list.map(fn(point) { point.x }) |> bounds
  let #(min_y, max_y) = points |> list.map(fn(point) { point.y }) |> bounds

  list.range(min_y, max_y)
  |> list.map(fn(y) {
    list.range(min_x, max_x)
    |> list.map(fn(x) {
      case board |> dict.get(Point(x, y)) {
        Ok(Obstruction) -> {
          // obstructions on the edge are the border, so draw it as a frame
          case x == min_x, x == max_x, y == min_y, y == max_y {
            True, _, True, _ -> "╔"
            _, True, True, _ -> "╗"
            True, _, _, True -> "╚"
            _, True, _, True -> "╝"
            _, _, True, _ | _, _, _, True -> "═"
            True, _, _, _ | _, True, _, _ -> "║"
            _, _, _, _ -> "█"
          }
        }
        Ok(trace) -> glyph(trace)
        Error(_) -> " "
      }
    })
    |> string.concat
  })
  |> string.join("\n")
}

fn glyph(trace: Trace) -> String {
  case trace {
    Unknown -> " "
    Obstruction -> "█"
    NorthSouth -> "│"
    EastWest -> "─"
    NorthEast -> "└"
    SouthEast -> "┌"
    SouthWest -> "┐"
    NorthWest -> "┘"
  }
}

fn bounds(values: List(Int)) -> #(Int, Int) {
  let min = values |> list.reduce(int.min) |> result.unwrap(0)
  let max = values |> list.reduce(int.max) |> result.unwrap(0)
  #(min, max)
}
