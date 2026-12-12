import argv
import gleam/int
import gleam/io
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
import solve_2026_08
import solve_2026_09
import solve_2026_10
import solve_2026_11
import solve_2026_12

pub fn main() -> Nil {
  case argv.load().arguments {
    // 2024
    ["2024", "1"] ->
      display(#(2024, 1), solve_2024_01.part_one, solve_2024_01.part_two)
    ["2024", "2"] ->
      display(#(2024, 2), solve_2024_02.part_one, solve_2024_02.part_two)
    ["2024", day] -> io.print("No solution for 2024 day " <> day)

    // 2025
    ["2025", "1"] ->
      display(#(2025, 1), solve_2025_01.part_one, solve_2025_01.part_two)
    ["2025", "2"] ->
      display(#(2025, 2), solve_2025_02.part_one, solve_2025_02.part_two)
    ["2025", "3"] ->
      display(#(2025, 3), solve_2025_03.part_one, solve_2025_03.part_two)
    ["2025", "4"] ->
      display(#(2025, 4), solve_2025_04.part_one, solve_2025_04.part_two)
    ["2025", "5"] ->
      display(#(2025, 5), solve_2025_05.part_one, solve_2025_05.part_two)
    ["2025", "6"] ->
      display(#(2025, 6), solve_2025_06.part_one, solve_2025_06.part_two)
    ["2025", "7"] ->
      display(#(2025, 7), solve_2025_07.part_one, solve_2025_07.part_two)
    ["2025", "8"] ->
      display(#(2025, 8), solve_2025_08.part_one, solve_2025_08.part_two)
    ["2025", "9"] ->
      display(#(2025, 9), solve_2025_09.part_one, solve_2025_09.part_two)
    ["2025", "10"] ->
      display(#(2025, 10), solve_2025_10.part_one, solve_2025_10.part_two)
    ["2025", "11"] ->
      display(#(2025, 11), solve_2025_11.part_one, solve_2025_11.part_two)
    ["2025", "12"] ->
      display(#(2025, 12), solve_2025_12.part_one, solve_2025_12.part_two)
    ["2025", _] -> io.print("No solutions for 2025")

    // 2026
    ["2026", "1"] ->
      display(#(2026, 1), solve_2026_01.part_one, solve_2026_01.part_two)
    ["2026", "2"] ->
      display(#(2026, 2), solve_2026_02.part_one, solve_2026_02.part_two)
    ["2026", "3"] ->
      display(#(2026, 3), solve_2026_03.part_one, solve_2026_03.part_two)
    ["2026", "4"] ->
      display(#(2026, 4), solve_2026_04.part_one, solve_2026_04.part_two)
    ["2026", "5"] ->
      display(#(2026, 5), solve_2026_05.part_one, solve_2026_05.part_two)
    ["2026", "6"] ->
      display(#(2026, 6), solve_2026_06.part_one, solve_2026_06.part_two)
    ["2026", "7"] ->
      display(#(2026, 7), solve_2026_07.part_one, solve_2026_07.part_two)
    ["2026", "8"] ->
      display(#(2026, 8), solve_2026_08.part_one, solve_2026_08.part_two)
    ["2026", "9"] ->
      display(#(2026, 9), solve_2026_09.part_one, solve_2026_09.part_two)
    ["2026", "10"] ->
      display(#(2026, 10), solve_2026_10.part_one, solve_2026_10.part_two)
    ["2026", "11"] ->
      display(#(2026, 11), solve_2026_11.part_one, solve_2026_11.part_two)
    ["2026", "12"] ->
      display(#(2026, 12), solve_2026_12.part_one, solve_2026_12.part_two)
    ["2026", day] -> io.print("No solutions for 2026, day " <> day)

    // Other years
    _ -> io.print("Please provide the following arguments: <year> <day>")
  }
}

fn display(
  pair: #(Int, Int),
  one: fn(String) -> String,
  two: fn(String) -> String,
) -> Nil {
  let #(year, day) = pair
  case
    simplifile.read(
      "src/solve_"
      <> year |> int.to_string
      <> "_"
      <> day |> int.to_string |> string.pad_start(2, "0")
      <> ".txt",
    )
  {
    Ok(content) -> {
      io.println(
        "\nResults for "
        <> year |> int.to_string
        <> ", day "
        <> day |> int.to_string
        <> ":",
      )
      io.println("- part one " <> one(content))
      io.println("- part two " <> two(content))
    }
    Error(_) -> io.print("Failed to read input file")
  }
}
