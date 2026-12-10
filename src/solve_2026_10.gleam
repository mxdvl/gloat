import gleam/dict
import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> list.map(fn(region) {
    let subregions = explore(region)

    subregions
    |> list.filter_map(shortest)
    |> list.map(list.length)
    |> int.sum
  })
  |> int.product
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  let _lines = input |> parse
  "-1"
}

fn explore(region: dict.Dict(Point, Space)) -> List(dict.Dict(Point, Space)) {
  let robots = region |> dict.filter(fn(_, space) { space == Robot })

  let paths =
    robots
    |> dict.fold(list.new(), fn(list, point, _) {
      [flood(region, [point], dict.new()), ..list]
    })

  // panic if any of the paths overlap
  list.fold(paths, dict.new(), fn(seen, path) {
    path
    |> dict.keys
    |> list.each(fn(point) {
      case dict.has_key(seen, point) {
        True -> panic as "paths overlap"
        False -> Nil
      }
    })
    dict.merge(seen, path)
  })

  paths
}

fn flood(
  region: dict.Dict(Point, Space),
  frontier: List(Point),
  seen: dict.Dict(Point, Space),
) -> dict.Dict(Point, Space) {
  case frontier {
    [] -> seen
    [point, ..rest] ->
      case dict.has_key(seen, point), dict.get(region, point) {
        False, Ok(space) if space != Crystal ->
          flood(
            region,
            list.append(neighbours(point), rest),
            dict.insert(seen, point, space),
          )
        _, _ -> flood(region, rest, seen)
      }
  }
}

fn neighbours(point: Point) -> List(Point) {
  [
    Point(point.x, point.y - 1),
    Point(point.x + 1, point.y),
    Point(point.x, point.y + 1),
    Point(point.x - 1, point.y),
  ]
}

fn manhattan(a: Point, b: Point) -> Int {
  int.absolute_value(a.x - b.x) + int.absolute_value(a.y - b.y)
}

fn shortest(region: dict.Dict(Point, Space)) -> Result(List(Point), Nil) {
  use #(robot, _) <- result.try(
    region
    |> dict.to_list
    |> list.find(fn(entry) { pair.second(entry) == Robot }),
  )
  use #(shelter, _) <- result.try(
    region
    |> dict.to_list
    |> list.find(fn(entry) { pair.second(entry) == Shelter }),
  )
  walk(region, [robot], shelter)
}

/// path is kept in reverse, the head being the current point
fn walk(
  region: dict.Dict(Point, Space),
  path: List(Point),
  shelter: Point,
) -> Result(List(Point), Nil) {
  case path {
    [] -> Error(Nil)
    [current, ..] if current == shelter -> Ok(list.reverse(path))
    [current, ..] ->
      neighbours(current)
      |> list.filter(fn(point) {
        case dict.get(region, point) {
          Ok(space) -> space != Crystal && !list.contains(path, point)
          Error(_) -> False
        }
      })
      |> list.sort(fn(a, b) {
        int.compare(manhattan(a, shelter), manhattan(b, shelter))
      })
      |> list.find_map(fn(point) { walk(region, [point, ..path], shelter) })
  }
}

type Point {
  Point(x: Int, y: Int)
}

type Space {
  Robot
  Path
  Shelter
  Crystal
}

fn parse(input: String) -> List(dict.Dict(Point, Space)) {
  input
  |> string.trim
  |> string.split("\n\n")
  |> list.map(fn(region) {
    {
      use line, y <- list.index_map(string.split(region, "\n"))
      use character, x <- list.index_map(string.split(line, ""))
      let space = case character {
        "@" -> Robot
        "." -> Path
        "S" -> Shelter
        "#" -> Crystal
        _ -> Crystal
      }

      #(Point(x, y), space)
    }
    |> list.flatten
    |> dict.from_list
  })
}
