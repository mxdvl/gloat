import argv
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile
import solve_2024_01
import solve_2024_02
import solve_2025_01
import solve_2025_02
import solve_2025_03
import solve_2025_04
import solve_2025_05
import solve_2025_06
import solve_2025_07
import solve_2025_08
import solve_2025_09
import solve_2025_10
import solve_2025_11
import solve_2025_12
import solve_2026_01
import solve_2026_02
import solve_2026_03
import solve_2026_04
import solve_2026_05
import solve_2026_06
import solve_2026_07

pub fn main() -> Nil {
  case argv.load().arguments |> list.try_map(int.parse) {
    Ok([year, day]) ->
      case solution(year, day) {
        Ok(solution) -> run(year, day, solution)
        Error(Nil) ->
          io.print(
            "No solution for "
            <> int.to_string(year)
            <> " day "
            <> int.to_string(day),
          )
      }
    _ -> io.print("Please provide the following arguments: <year> <day>")
  }
}

/// Both parts of a puzzle, with their answers rendered as text.
type Solution {
  Solution(one: fn(String) -> String, two: fn(String) -> String)
}

/// For puzzles that answer with a number.
fn ints(one: fn(String) -> Int, two: fn(String) -> Int) -> Solution {
  Solution(fn(input) { one(input) |> int.to_string }, fn(input) {
    two(input) |> int.to_string
  })
}

/// For puzzles that answer with text.
fn strings(one: fn(String) -> String, two: fn(String) -> String) -> Solution {
  Solution(one, two)
}

/// Every puzzle solved so far: add a line here for each new day.
fn solution(year: Int, day: Int) -> Result(Solution, Nil) {
  case #(year, day) {
    #(2024, 1) -> Ok(ints(solve_2024_01.part_one, solve_2024_01.part_two))
    #(2024, 2) -> Ok(ints(solve_2024_02.part_one, solve_2024_02.part_two))
    #(2025, 1) -> Ok(ints(solve_2025_01.part_one, solve_2025_01.part_two))
    #(2025, 2) -> Ok(ints(solve_2025_02.part_one, solve_2025_02.part_two))
    #(2025, 3) -> Ok(ints(solve_2025_03.part_one, solve_2025_03.part_two))
    #(2025, 4) -> Ok(ints(solve_2025_04.part_one, solve_2025_04.part_two))
    #(2025, 5) -> Ok(ints(solve_2025_05.part_one, solve_2025_05.part_two))
    #(2025, 6) -> Ok(ints(solve_2025_06.part_one, solve_2025_06.part_two))
    #(2025, 7) -> Ok(ints(solve_2025_07.part_one, solve_2025_07.part_two))
    #(2025, 8) -> Ok(ints(solve_2025_08.part_one, solve_2025_08.part_two))
    #(2025, 9) -> Ok(ints(solve_2025_09.part_one, solve_2025_09.part_two))
    #(2025, 10) -> Ok(ints(solve_2025_10.part_one, solve_2025_10.part_two))
    #(2025, 11) -> Ok(ints(solve_2025_11.part_one, solve_2025_11.part_two))
    #(2025, 12) -> Ok(ints(solve_2025_12.part_one, solve_2025_12.part_two))
    #(2026, 1) -> Ok(ints(solve_2026_01.part_one, solve_2026_01.part_two))
    #(2026, 2) -> Ok(ints(solve_2026_02.part_one, solve_2026_02.part_two))
    #(2026, 3) -> Ok(ints(solve_2026_03.part_one, solve_2026_03.part_two))
    #(2026, 4) -> Ok(ints(solve_2026_04.part_one, solve_2026_04.part_two))
    #(2026, 5) -> Ok(ints(solve_2026_05.part_one, solve_2026_05.part_two))
    #(2026, 6) -> Ok(ints(solve_2026_06.part_one, solve_2026_06.part_two))
    // puzzles whose answers are text rather than numbers
    #(2026, 7) -> Ok(strings(solve_2026_07.part_one, solve_2026_07.part_two))
    _ -> Error(Nil)
  }
}

fn run(year: Int, day: Int, solution: Solution) -> Nil {
  case
    simplifile.read(
      "src/solve_"
      <> int.to_string(year)
      <> "_"
      <> day |> int.to_string |> string.pad_start(2, "0")
      <> ".txt",
    )
  {
    Ok(content) -> {
      io.println(
        "\nResults for "
        <> int.to_string(year)
        <> ", day "
        <> int.to_string(day)
        <> ":",
      )
      io.println("- part one " <> solution.one(content))
      io.println("- part two " <> solution.two(content))
    }
    Error(_) -> io.print("Failed to read input file")
  }
}
