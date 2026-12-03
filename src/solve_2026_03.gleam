import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string

pub fn part_one(input: String) -> Int {
  let points =
    input
    |> parse
  let dimensions = dimensions(points)

  let rows =
    list.range(0, dimensions.y)
    |> list.map(row(points, _))

  use count, row <- list.fold(rows, 0)
  let pairs =
    row
    |> set.to_list
    |> list.combination_pairs

  use count, #(top_left, top_right) <- list.fold(pairs, count)
  let distance = top_left.x - top_right.x |> int.absolute_value
  let bottom_left = Point(..top_left, y: top_left.y + distance)
  let bottom_right = Point(..top_right, y: top_right.y + distance)
  // echo #(top_left, top_right, bottom_left, bottom_right)
  case set.contains(points, bottom_left), set.contains(points, bottom_right) {
    True, True -> count + 1
    _, _ -> count
  }
}

pub fn part_two(input: String) -> Int {
  let points =
    input
    |> parse

  points
  |> set.to_list
  |> list.combination_pairs
  |> list.filter_map(fn(pair) {
    let #(a, b) = pair
    let #(a, b) = case a.x < b.x {
      True -> #(a, b)
      False -> #(b, a)
    }

    case a.x < b.x, a.y <= b.y {
      True, True -> Ok(#(a, b))
      _, _ -> Error(Nil)
    }
  })
  |> squares(points)
  |> set.size
}

type Square {
  Square(a: Point, b: Point, c: Point, d: Point)
}

fn squares(pairs: List(#(Point, Point)), points: set.Set(Point)) {
  use squares, #(a, b) <- list.fold(pairs, set.new())

  let delta_x = b.x - a.x
  let delta_y = b.y - a.y

  // turning clockwise
  let c = Point(x: b.x - delta_y, y: b.y + delta_x)
  let d = Point(x: c.x - delta_x, y: c.y - delta_y)

  let contains = fn(point: Point) { points |> set.contains(point) }

  case contains(c), contains(d) {
    True, True -> squares |> set.insert(Square(a, b, c, d))
    _, _ -> squares
  }
}

fn row(points: set.Set(Point), y: Int) {
  use point <- set.filter(points)
  point.y == y
}

fn dimensions(points: set.Set(Point)) {
  use accumulator, point <- list.fold(set.to_list(points), Point(0, 0))
  Point(int.max(accumulator.x, point.x), int.max(accumulator.y, point.y))
}

type Point {
  Point(x: Int, y: Int)
}

fn parse(input: String) -> set.Set(Point) {
  let lines = input |> string.trim |> string.split("\n")
  {
    use line, y <- list.index_map(lines)
    let characters = line |> string.split("")
    use character, x <- list.index_map(characters)
    case character {
      "#" -> Ok(Point(x, y))
      _ -> Error(Nil)
    }
  }
  |> list.flatten
  |> result.values
  |> set.from_list
}
