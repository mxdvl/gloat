import gleam/int
import gleam/list
import gleam/pair
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> list.fold(0, fn(count, barcode) {
    barcode
    |> minimum_instructions(1)
    |> int.add(count)
  })
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  input
  |> parse
  |> list.flatten
  |> minimum_instructions(1)
  |> int.to_string
}

fn minimum_instructions(barcode: List(Instruction), length: Int) {
  let instructions = barcode |> list.take(length)
  // echo #(instructions, barcode)
  case prints(instructions, barcode) {
    True -> length
    False -> minimum_instructions(barcode, length + 1)
  }
}

/// checks if a set of instructions will print a barcode
pub fn prints(
  instructions: List(Instruction),
  barcode: List(Instruction),
) -> Bool {
  let #(head, rest) = list.split(barcode, list.length(instructions))
  let pairs =
    list.zip(instructions, head)
    |> list.map(fn(pair) {
      let #(a, b) = pair
      case a, b {
        Unknown, Unknown -> pair
        // we need to set unkown colour to specific one
        Unknown, colour -> #(colour, colour)
        _, _ -> pair
      }
    })
  let matches = {
    use _, #(instruction, code) <- list.fold_until(pairs, True)
    case instruction == code || code == Unknown {
      True -> list.Continue(True)
      False -> list.Stop(False)
    }
  }
  let instructions = pairs |> list.map(pair.first)
  // echo #(pairs, matches, rest)
  case matches, rest {
    True, [] -> True
    True, rest -> prints(instructions, rest)
    False, _ -> False
  }
}

pub type Instruction {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
  Unknown
}

fn parse(input: String) -> List(List(Instruction)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(fn(line) {
    let characters = line |> string.split("")
    use character <- list.filter_map(characters)
    case character {
      "r" -> Ok(Red)
      "o" -> Ok(Orange)
      "y" -> Ok(Yellow)
      "g" -> Ok(Green)
      "b" -> Ok(Blue)
      "v" -> Ok(Violet)
      "?" -> Ok(Unknown)
      _ -> Error(Nil)
    }
  })
}
