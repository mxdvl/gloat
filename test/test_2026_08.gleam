import solve_2026_08

const input =
  "
Seed: abcde
Password start: 60
Password length: 8
"

pub fn part_one_test() {
  assert solve_2026_08.part_one(input) == "dceacbed"
}

pub fn part_two_test() {
  assert solve_2026_08.part_two(input) == "-1,-1"
}
