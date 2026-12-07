import gleam/int
import solve_2026_02

pub fn part_one_test() {
  assert solve_2026_02.part_one("roygbv") == int.to_string(11)
  assert solve_2026_02.part_one("vbgyor") == int.to_string(30)
  assert solve_2026_02.part_one("vvvvvv") == int.to_string(35)
}

pub fn part_two_test() {
  assert solve_2026_02.part_two("rybryb") == int.to_string(32)
  assert solve_2026_02.part_two("vrvbvg") == int.to_string(33)
  assert solve_2026_02.part_two("groovyyoyo") == int.to_string(55)
  assert solve_2026_02.part_two("roygbvroygbvroygbv") == int.to_string(103)
}
