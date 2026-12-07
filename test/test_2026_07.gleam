import solve_2026_07

const input =
  "
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
"

pub fn part_one_test() {
  assert solve_2026_07.part_one(input) == "10185,13797"
}

pub fn part_two_test() {
  assert solve_2026_07.part_two(input) == "-1,-1"
}
