import gleam/dict
import gleam/int
import gleam/list
import gleam/string

pub fn part_one(input: String) -> String {
  let #(x, y) =
    input
    |> parse
    |> reify

  x |> int.to_string <> "," <> y |> int.to_string
}

pub fn part_two(input: String) -> String {
  input
  |> parse

  "-1,-1"
}

fn reify(map: dict.Dict(String, Position)) {
  case map |> dict.get("SHOVEL") {
    Error(_) -> panic as "Shoveless"
    Ok(Point(x, y)) -> #(x, y)
    Ok(_) -> map |> resolve |> echo |> reify
  }
}

fn resolve(map: dict.Dict(String, Position)) {
  use map, name, position <- dict.fold(map, map)
  case position {
    Point(_, _) -> map
    Delta(from:, dx:, dy:) -> {
      case map |> dict.get(from) {
        Ok(Point(x, y)) -> map |> dict.insert(name, Point(x + dx, y + dy))
        _ -> map
      }
    }
    Between(this:, that:) -> {
      case map |> dict.get(this), map |> dict.get(that) {
        Ok(Point(x1, y1)), Ok(Point(x2, y2)) -> {
          let midpoint = Point({ x1 + x2 } / 2, { y1 + y2 } / 2)
          map |> dict.insert(name, midpoint)
        }
        _, _ -> map
      }
    }
  }
}

type Position {
  Point(x: Int, y: Int)
  Delta(from: String, dx: Int, dy: Int)
  Between(this: String, that: String)
}

fn parse(input: String) {
  let to_point = fn(coordinates: String) {
    case coordinates |> string.split(",") |> list.map(int.parse) {
      [Ok(x), Ok(y)] -> Ok(#(x, y))
      _ -> Error(Nil)
    }
  }

  input
  |> string.trim
  |> string.split("\n")
  |> list.filter_map(fn(line) {
    case line |> string.split(" ") {
      [name, "is", "at", point] -> {
        case to_point(point) {
          Ok(#(x, y)) -> Ok(#(name, Point(x, y)))
          Error(_) -> Error(Nil)
        }
      }
      [name, "is", delta, "from", this] -> {
        case to_point(delta) {
          Ok(#(x, y)) -> Ok(#(name, Delta(this, x, y)))
          Error(_) -> Error(Nil)
        }
      }
      [name, "is", "between", this, "and", that] ->
        Ok(#(name, Between(this, that)))
      _ -> Error(Nil)
    }
  })
  |> dict.from_list
  // |> list.sort(fn(left, right) {
  //   let left = left |> pair.second() |> order
  //   let right = right |> pair.second() |> order
  //   echo #(left, right, int.compare(left, right))
  //   int.compare(left, right)
  // })
}

fn order(position: Position) {
  case position {
    Point(_, _) -> 0
    Delta(_, _, _) -> 1
    Between(_, _) -> 2
  }
}
