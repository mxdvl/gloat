import solve_2026_12

const input =
  "
Room \"T\":

92tt9
2929t
TTt2T
ttt29
99t9t

##.##
##..#
..#..
#...#
##.##


Room \"t\":

t9tt9
9t2tt
t9t9t
tt22t
9tt29

##.##
##..#
..#..
#..##
##.##


Room \"9\":

92229
ttt9t
t2ttt
t9t29
9tt9t

##.##
###.#
..#..
#.###
##.##


Room \"2\":

92299
222t2
222t2
9t222
29229

##.##
#..##
..#..
##..#
##.##
"

pub fn part_one_test() {
  assert solve_2026_12.part_one(input) == "19472200"
}

pub fn part_two_test() {
  assert solve_2026_12.part_two(input) == "-1"
}
