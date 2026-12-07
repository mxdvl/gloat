import gleam/int
import solve_2026_06

const input =
  "
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"

pub fn part_one_test() {
  assert solve_2026_06.part_one(input) == int.to_string(6)
}

pub fn part_two_test() {
  assert solve_2026_06.part_two(input) == int.to_string(-1)
}
