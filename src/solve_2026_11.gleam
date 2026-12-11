import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> list.fold(2026, fn(accumulator, instruction) {
    use <- bool.guard(!applies(accumulator, instruction.condition), accumulator)
    case instruction {
      Add(value, _) -> accumulator + value
      Subtract(value, _) -> value - accumulator
    }
  })
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  input
  |> parse

  "-1"
}

fn applies(value: Int, condition: Condition) {
  case condition {
    None -> True
    Above(comparison) -> value > comparison
    Below(comparison) -> value < comparison
  }
}

type Condition {
  None
  Above(value: Int)
  Below(value: Int)
}

type Instruction {
  Add(value: Int, condition: Condition)
  Subtract(value: Int, condition: Condition)
}

fn parse(input: String) -> List(Instruction) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.filter_map(fn(line) {
    case string.split(line, " ") {
      ["acc", "=", "acc", "+", value, ..rest] -> {
        case int.parse(value), condition(rest) {
          Ok(value), Ok(condition) -> Ok(Add(value, condition))
          _, _ -> Error(Nil)
        }
      }
      ["acc", "=", value, "-", "acc", ..rest] -> {
        case int.parse(value), condition(rest) {
          Ok(value), Ok(condition) -> Ok(Subtract(value, condition))
          _, _ -> Error(Nil)
        }
      }
      _ -> Error(Nil)
    }
  })
}

fn condition(parts: List(String)) -> Result(Condition, Nil) {
  case parts {
    [] -> Ok(None)
    ["if", "acc", ">", value] -> int.parse(value) |> result.map(Above)
    ["if", "acc", "<", value] -> int.parse(value) |> result.map(Below)
    _ -> Error(Nil)
  }
}
