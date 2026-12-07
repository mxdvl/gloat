import gleam/int
import gleam/string
import solve_2026_01

const input =
  "
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
"

pub fn part_one_test() {
  let result =
    input
    |> string.trim
    |> solve_2026_01.part_one
  assert result == { 186_276 |> int.to_string }
}

pub fn part_two_test() {
  let result =
    input
    |> string.trim
    |> solve_2026_01.part_two
  assert result == { 193_050 |> int.to_string }
}
