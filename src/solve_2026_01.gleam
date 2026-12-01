import gleam/order
import gleam/pair
import gleam/option
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

pub fn part_one(input: String) -> Int {
  input
  |> parse
  |> list.fold(dict.new(), fn(counts, id) {
    dict.upsert(counts, id, fn(count) {
      case count {
        option.Some(i) -> i + 1
        option.None -> 0
      }
    })
  })
  |> dict.to_list
  |> list.sort(fn(left, right) {
    int.compare(pair.second(right), pair.second(left))
  })
  |> list.take(3)
  |> echo
  |> list.map(pair.first)
  |> list.fold(1, fn(product, id) { product * id })
}

pub fn part_two(input: String) -> Int {
  input
  |> parse
  |> list.fold(dict.new(), fn(counts, id) {
    dict.upsert(counts, id, fn(count) {
      case count {
        option.Some(i) -> i + 1
        option.None -> 0
      }
    })
  })
  |> dict.to_list
  |> list.sort(fn(left, right) {
    int.compare(pair.second(left), pair.second(right))
  })
  |> list.take(3)
  |> echo
  |> list.map(pair.first)
  |> list.fold(1, fn(product, id) { product * id })
}

fn parse(input: String) -> List(Int) {
  use line <- list.flat_map(string.split(input, "\n"))
  case int.parse(line) {
    Ok(value) -> [value]
    Error(_) -> []
  }
}
