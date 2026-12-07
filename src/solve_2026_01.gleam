import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/pair
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> counts
  |> dict.to_list
  |> list.sort(sort)
  |> list.reverse
  |> list.take(3)
  |> echo
  |> list.map(pair.first)
  |> int.product
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  input
  |> parse
  |> counts
  |> dict.to_list
  |> list.sort(sort)
  |> list.take(3)
  |> echo
  |> list.map(pair.first)
  |> int.product
  |> int.to_string
}

fn counts(ids: List(Int)) -> dict.Dict(Int, Int) {
  use counts, id <- list.fold(ids, dict.new())
  use count <- dict.upsert(counts, id)
  option.unwrap(count, 0) + 1
}

/// order pairs by their second member
fn sort(left: #(Int, Int), right: #(Int, Int)) {
  int.compare(pair.second(left), pair.second(right))
}

fn parse(input: String) -> List(Int) {
  use line <- list.flat_map(string.split(input, "\n"))
  case int.parse(line) {
    Ok(value) -> [value]
    Error(_) -> []
  }
}
