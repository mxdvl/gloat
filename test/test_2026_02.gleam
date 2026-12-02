import solve_2026_02

pub fn part_one_test() {
  assert solve_2026_02.part_one("roygbv") == 11
  assert solve_2026_02.part_one("vbgyor") == 30
  assert solve_2026_02.part_one("vvvvvv") == 35
}

pub fn part_two_test() {
  assert solve_2026_02.part_two("rybryb") == 32
  assert solve_2026_02.part_two("vrvbvg") == 33
  assert solve_2026_02.part_two("groovyyoyo") == 55
  assert solve_2026_02.part_two("roygbvroygbvroygbv") == 103
}
