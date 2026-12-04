import solve_2026_04

pub fn part_one_test() {
  assert solve_2026_04.part_one("rgbrgbrgbr") == 3

  assert solve_2026_04.part_one(
      "
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???",
    )
    == 16
}

pub fn part_two_test() {
  assert solve_2026_04.part_two("") == -1
}
