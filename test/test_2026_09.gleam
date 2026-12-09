import gleam/dict
import solve_2026_09.{
  EastWest, NorthEast, NorthSouth, NorthWest, Obstruction, Point, SouthEast,
  SouthWest,
}

const input = ""

pub fn part_one_test() {
  assert solve_2026_09.part_one(
      "
F-7
|#|
L-J
",
    )
    == "50104"
  assert solve_2026_09.part_one(
      "
...#..
......
F...F.
L..7..
......
...#..
",
    )
    == "290521"
  assert solve_2026_09.part_one(
      "
..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
",
    )
    == "1853455"
}

pub fn part_two_test() {
  assert solve_2026_09.part_two(input) == "-1"
}

pub fn draw_test() {
  let board =
    dict.from_list([
      #(Point(0, 0), SouthEast),
      #(Point(1, 0), EastWest),
      #(Point(2, 0), SouthWest),
      #(Point(0, 1), NorthSouth),
      #(Point(1, 1), Obstruction),
      #(Point(2, 1), NorthSouth),
      #(Point(0, 2), NorthEast),
      #(Point(1, 2), EastWest),
      #(Point(2, 2), NorthWest),
    ])

  assert solve_2026_09.draw(board) == "┌─┐\n│█│\n└─┘"
}

pub fn draw_border_test() {
  let board =
    dict.from_list([
      #(Point(0, 0), Obstruction),
      #(Point(1, 0), Obstruction),
      #(Point(2, 0), Obstruction),
      #(Point(0, 1), Obstruction),
      #(Point(1, 1), Obstruction),
      #(Point(2, 1), Obstruction),
      #(Point(0, 2), Obstruction),
      #(Point(1, 2), Obstruction),
      #(Point(2, 2), Obstruction),
    ])

  assert solve_2026_09.draw(board) == "╔═╗\n║█║\n╚═╝"
}
