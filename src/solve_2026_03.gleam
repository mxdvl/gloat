import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/set
import gleam/string

pub fn part_one(input: String) -> Int {
  let points =
    input
    |> parse

  let pairs =
    points
    |> set.to_list
    |> list.combination_pairs
    |> list.map(order)
    |> list.filter_map(fn(pair) {
      let #(a, b) = pair
      case a.x < b.x, a.y == b.y {
        True, True -> Ok(pair)
        _, _ -> Error(Nil)
      }
    })

  use count, #(a, b) <- list.fold(pairs, 0)
  let distance = a.x - b.x |> int.absolute_value

  let c = Point(..a, y: a.y + distance)
  let d = Point(..b, y: b.y + distance)

  let contains = fn(point) { points |> set.contains(point) }
  case contains(c), contains(d) {
    True, True -> count + 1
    _, _ -> count
  }
}

pub fn part_two(input: String) -> Int {
  let points =
    input
    |> parse

  let pairs =
    points
    |> set.to_list
    |> list.combination_pairs
    |> list.map(order)
    |> list.filter_map(fn(pair) {
      let #(a, b) = pair
      case a.x < b.x, a.y <= b.y {
        True, True -> Ok(pair)
        _, _ -> Error(Nil)
      }
    })

  use count, #(a, b) <- list.fold(pairs, 0)
  let delta_x = b.x - a.x
  let delta_y = b.y - a.y

  // turning clockwise
  let c = Point(x: b.x - delta_y, y: b.y + delta_x)
  let d = Point(x: c.x - delta_x, y: c.y - delta_y)

  let contains = fn(point) { points |> set.contains(point) }
  case contains(c), contains(d) {
    True, True -> count + 1
    _, _ -> count
  }
}

fn order(pair: #(Point, Point)) {
  case pair.0.x < pair.1.x {
    True -> pair
    False -> pair |> pair.swap
  }
}

type Point {
  Point(x: Int, y: Int)
}

fn parse(input: String) -> set.Set(Point) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.index_map(fn(line, y) {
    let characters = line |> string.split("")
    use character, x <- list.index_map(characters)
    case character {
      "#" -> Ok(Point(x, y))
      _ -> Error(Nil)
    }
  })
  |> list.flatten
  |> result.values
  |> set.from_list
}
