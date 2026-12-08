import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> expand(1)
}

fn expand(password: Password, step: Int) {
  case string.length(password.seed) >= password.start + password.length {
    True -> password.seed |> string.slice(password.start - 1, password.length)
    False -> {
      let slice =
        password.seed |> string.slice(step - 1, step) |> string.reverse
      let seed = password.seed <> slice
      expand(Password(..password, seed:), step + 1)
    }
  }
}

pub fn part_two(input: String) -> String {
  let extra = 100_000_000_000_000
  input
  |> parse

  "-1,-1"
}

type Password {
  Password(seed: String, start: Int, length: Int)
}

fn parse(input: String) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.fold(Password("", -1, -1), fn(password, line) {
    case line |> string.split_once(": ") {
      Ok(#("Seed", seed)) -> Password(..password, seed:)
      Ok(#("Password start", start)) ->
        Password(
          ..password,
          start: start |> int.parse |> result.unwrap(password.start),
        )
      Ok(#("Password length", length)) ->
        Password(
          ..password,
          length: length |> int.parse |> result.unwrap(password.length),
        )
      _ -> password
    }
  })
}
