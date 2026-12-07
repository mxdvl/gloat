import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> combinations
  |> list.fold(set.new(), fn(seen, buttons) {
    seen |> set.insert(buttons |> list.fold(0, press))
  })
  |> set.fold(0, int.add)
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  input
  |> parse
  |> presses(set.new(), 0)
  |> set.fold(0, int.add)
  |> int.to_string
}

fn presses(buttons: List(Button), displayed: set.Set(Int), display: Int) {
  use displayed, button <- list.fold(buttons, displayed)
  let result = display |> press(button)

  case result > 9999 || displayed |> set.contains(result) {
    True -> displayed
    False -> presses(buttons, displayed |> set.insert(result), result)
  }
}

// take all the 1, 2, and 3 press possibles from a list
fn combinations(list: List(a)) -> List(List(a)) {
  use first <- list.flat_map(list)
  use second <- list.flat_map(list)
  use third <- list.flat_map(list)
  [[first], [first, second], [first, second, third]]
}

fn press(display: Int, button: Button) {
  case button, display {
    Single(set), 0 -> set
    Single(append), display -> display * 10 + append
    Multiply(factor), display -> display * factor
    Divide(factor), display -> display / factor
    Transform(from, to), display ->
      display
      |> int.to_string
      |> string.replace(int.to_string(from), int.to_string(to))
      |> int.parse
      |> result.unwrap(0)
    Backspace, display -> display / 10
    Octal, display -> display |> int.to_base8 |> int.parse |> result.unwrap(0)
  }
}

type Button {
  Single(Int)
  Multiply(Int)
  Divide(Int)
  Transform(Int, Int)
  Backspace
  Octal
}

fn parse(input: String) -> List(Button) {
  input
  |> string.trim
  |> string.split(" ")
  |> list.filter_map(fn(button) {
    let clean = button |> string.drop_start(1) |> string.drop_end(1)
    case clean |> string.split("") {
      ["/", number] -> number |> int.parse |> result.map(Divide)
      ["*", number] -> number |> int.parse |> result.map(Multiply)
      ["b", "k", "s", "p"] -> Ok(Backspace)
      [number] -> number |> int.parse |> result.map(Single)
      [left, "-", ">", right] -> {
        case int.parse(left), int.parse(right) {
          Ok(left), Ok(right) -> Ok(Transform(left, right))
          _, _ -> Error(Nil)
        }
      }
      ["o", "c", "t"] -> Ok(Octal)
      _ -> Error(Nil)
    }
  })
}
