import gleam/int
import solve_2026_05

const input = "[9] [*9] [/2] [1->9] [oct] [bksp]"

pub fn part_one_test() {
  assert solve_2026_05.part_one(input) == int.to_string(4268)
}

pub fn part_two_test() {
  assert solve_2026_05.part_two(input) == int.to_string(35_332_647)
}
