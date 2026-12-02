import gleam/int
import gleam/list
import gleam/order
import gleam/pair
import gleam/string

pub fn part_one(input: String) -> Int {
  input
  |> parse
  |> walk
  |> pair.first
}

fn walk(positions: List(Colour)) {
  use #(travelled, from), to <- list.fold(positions, #(0, Red))
  let distance = distance(0, from, to)
  #(travelled + distance, to)
}

pub fn part_two(input: String) -> Int {
  input
  |> parse
  |> list.sort(fn(a, b) {
    let distance = fn(to) { distance(0, Red, to) }
    int.compare(distance(a), distance(b)) |> order.negate
  })
  |> walk
  |> pair.first
}

type Colour {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

fn distance(travelled: Int, from: Colour, to: Colour) -> Int {
  let next = next(from)
  let travelled = travelled + 1
  case next {
    _ if next == to -> travelled
    _ -> distance(travelled, next, to)
  }
}

fn next(colour: Colour) {
  case colour {
    Red -> Orange
    Orange -> Yellow
    Yellow -> Green
    Green -> Blue
    Blue -> Violet
    Violet -> Red
  }
}

fn parse(input: String) -> List(Colour) {
  let characters =
    input
    |> string.trim
    |> string.split("")
  use character <- list.flat_map(characters)
  case character {
    "r" -> [Red]
    "o" -> [Orange]
    "y" -> [Yellow]
    "g" -> [Green]
    "b" -> [Blue]
    "v" -> [Violet]
    _ -> []
  }
}
