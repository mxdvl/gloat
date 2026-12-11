import solve_2026_11

const input =
  "
acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359
"

pub fn part_one_test() {
  assert solve_2026_11.part_one(input) == "3545"
}

pub fn part_two_test() {
  assert solve_2026_11.part_two(input) == "-1"
}
