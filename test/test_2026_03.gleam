import gleam/int
import gleam/list
import gleam/set
import solve_2026_03

pub fn part_one_test() {
  let ones =
    [
      "
#...#
.....
.....
.....
#...#",
      "
.#..#
.....
.....
.#..#
.....",
      "
.....
.....
.##..
.##..
.....",
      "
#.###
.##.#
##.##
.#.#.
.##.#",
    ]
    |> list.map(solve_2026_03.part_one)
    |> set.from_list

  assert ones == set.from_list([1 |> int.to_string])
}

pub fn part_two_test() {
  let ones =
    [
      "
#...#
.....
.....
.....
#...#",
      "
.#...
....#
.....
#....
...#.",
      "
..#..
.....
#...#
.....
..#..",
      "
....#..
.......
#......
.......
......#
.......
..#....",
    ]
    |> list.map(solve_2026_03.part_two)
    |> set.from_list

  assert ones == set.from_list([1 |> int.to_string])
}
