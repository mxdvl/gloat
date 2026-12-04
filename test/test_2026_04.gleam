import solve_2026_04.{Orange, Unknown, Violet, Yellow}

pub fn part_one_test() {
  assert solve_2026_04.prints([Orange, Unknown, Unknown, Violet, Unknown], [
    Orange,
    Unknown,
    Unknown,
    Violet,
    Unknown,
    Unknown,
    Unknown,
    Yellow,
  ])

  assert solve_2026_04.part_one(
      "
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???",
    )
    == 0
}

pub fn part_two_test() {
  assert solve_2026_04.part_two("") == -1
}
