import gleam/int
import gleam/list
import gleam/order
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> travel(Red, 0)
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  let by_distance = fn(a, b) {
    let distance = fn(to) { distance(0, Red, to) }
    int.compare(distance(a), distance(b)) |> order.negate
  }

  input
  |> parse
  |> list.sort(by_distance)
  |> travel(Red, 0)
  |> int.to_string
}

fn travel(positions: List(Waypoint), position: Waypoint, travelled: Int) {
  case positions {
    [] -> travelled
    [waypoint, ..rest] ->
      travel(rest, waypoint, travelled + distance(0, position, waypoint))
  }
}

type Waypoint {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

fn distance(travelled: Int, from: Waypoint, to: Waypoint) -> Int {
  let next = next(from)
  let travelled = travelled + 1
  case next {
    _ if next == to -> travelled
    _ -> distance(travelled, next, to)
  }
}

fn next(colour: Waypoint) {
  case colour {
    Red -> Orange
    Orange -> Yellow
    Yellow -> Green
    Green -> Blue
    Blue -> Violet
    Violet -> Red
  }
}

fn parse(input: String) -> List(Waypoint) {
  let characters =
    input
    |> string.trim
    |> string.split("")
  use character <- list.filter_map(characters)
  case character {
    "r" -> Ok(Red)
    "o" -> Ok(Orange)
    "y" -> Ok(Yellow)
    "g" -> Ok(Green)
    "b" -> Ok(Blue)
    "v" -> Ok(Violet)
    _ -> Error(Nil)
  }
}
