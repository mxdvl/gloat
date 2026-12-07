import gleam/int
import gleam/string
import solve_2025_02

const input =
  "
11-22,95-115,998-1012,1188511880-1188511890,222220-222224,1698522-1698528,446443-446449,38593856-38593862,565653-565659,824824821-824824827,2121212118-2121212124
"

pub fn part_one_test() {
  let result =
    input
    |> string.trim
    |> solve_2025_02.part_one
  assert result == { 1_227_775_554 |> int.to_string }
}

pub fn part_two_test() {
  let result =
    input
    |> string.trim
    |> solve_2025_02.part_two
  assert result == { 4_174_379_265 |> int.to_string }
}
