import gleam/int
import gleam/list
import gleam/option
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
  list.fold(positions, #(0, Red), fn(accumulator, colour) {
    let #(distance, position) = accumulator
    let step = case position {
      Red ->
        [Orange, Yellow, Green, Blue, Violet, Red]
        |> index_of(colour)
        |> option.unwrap(0)
        |> int.add(1)
      Orange ->
        [Yellow, Green, Blue, Violet, Red, Orange]
        |> index_of(colour)
        |> option.unwrap(0)
        |> int.add(1)
      Yellow ->
        [Green, Blue, Violet, Red, Orange, Yellow]
        |> index_of(colour)
        |> option.unwrap(0)
        |> int.add(1)
      Green ->
        [Blue, Violet, Red, Orange, Yellow, Green]
        |> index_of(colour)
        |> option.unwrap(0)
        |> int.add(1)
      Blue ->
        [Violet, Red, Orange, Yellow, Green, Blue]
        |> index_of(colour)
        |> option.unwrap(0)
        |> int.add(1)
      Violet ->
        [Red, Orange, Yellow, Green, Blue, Violet]
        |> index_of(colour)
        |> option.unwrap(0)
        |> int.add(1)
    }
    #(distance + step, colour)
  })
}

fn index_of(items: List(a), search: a) -> option.Option(Int) {
  use accumulator, item, index <- list.index_fold(items, option.None)
  case accumulator {
    option.None if item == search -> option.Some(index)
    _ -> accumulator
  }
}

pub fn part_two(input: String) -> Int {
  let distances = [Orange, Yellow, Green, Blue, Violet, Red]
  input
  |> parse
  |> list.sort(fn(a, b) {
    let a = index_of(distances, a) |> option.unwrap(0)
    let b = index_of(distances, b) |> option.unwrap(0)
    int.compare(a, b) |> order.negate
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

// "roygbv"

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
