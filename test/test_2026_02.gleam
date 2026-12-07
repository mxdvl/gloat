import gleam/int
import solve_2026_02

pub fn part_one_test() {
  assert solve_2026_02.part_one("roygbv") == { 11 |> int.to_string }
  assert solve_2026_02.part_one("vbgyor") == { 30 |> int.to_string }
  assert solve_2026_02.part_one("vvvvvv") == { 35 |> int.to_string }
}

pub fn part_two_test() {
  assert solve_2026_02.part_two("rybryb") == { 32 |> int.to_string }
  assert solve_2026_02.part_two("vrvbvg") == { 33 |> int.to_string }
  assert solve_2026_02.part_two("groovyyoyo") == { 55 |> int.to_string }
  assert solve_2026_02.part_two("roygbvroygbvroygbv")
    == { 103 |> int.to_string }
}
