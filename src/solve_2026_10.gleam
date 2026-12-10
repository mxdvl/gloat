import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> list.map(fn(region) {
    region
    |> explore
    |> list.filter_map(shortest)
    |> int.sum
  })
  |> int.product
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  input
  |> parse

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

fn shortest(region: dict.Dict(Point, Space)) -> Result(Int, Nil) {
  let #(robot, shelter) =
    dict.fold(region, #(Error(Nil), Error(Nil)), fn(positions, point, space) {
      let #(robot, shelter) = positions
      case space {
        Robot -> #(Ok(point), shelter)
        Shelter -> #(robot, Ok(point))
        _ -> positions
      }
    })

  case robot, shelter {
    Ok(robot), Ok(shelter) -> {
      use list <- result.try(walk(region, [robot], shelter))
      show(region, list)
      let moves = list |> list.length |> int.subtract(1)
      Ok(moves)
    }
    _, _ -> Error(Nil)
  }
}

fn walk(
  region: dict.Dict(Point, Space),
  path: List(Point),
  shelter: Point,
) -> Result(List(Point), Nil) {
  case path {
    [] -> Error(Nil)
    [current, ..] if current == shelter -> Ok(path)
    [current, ..] ->
      neighbours(current)
      |> list.filter(fn(point) {
        let space = region |> dict.get(point) |> result.unwrap(Crystal)
        space != Crystal && !list.contains(path, point)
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

// -- Jean-Claude --

/// Print the region with the path overlaid, then hand the path back.
fn show(region: dict.Dict(Point, Space), path: List(Point)) -> List(Point) {
  io.println("\n" <> draw(region, path))
  path
}

/// Draw the region with box-drawing characters, and emoji for the robots and
/// shelters: open points are joined to
/// their open neighbours with single lines, and the steps of the path use
/// double lines. Crystals are left blank.
fn draw(region: dict.Dict(Point, Space), path: List(Point)) -> String {
  let steps =
    path
    |> list.zip(list.drop(path, 1))
    |> list.flat_map(fn(step) { [step, #(step.1, step.0)] })
    |> list.map(fn(step) { #(step, Nil) })
    |> dict.from_list

  let is_open = fn(point) {
    case dict.get(region, point) {
      Ok(Crystal) | Error(_) -> False
      Ok(_) -> True
    }
  }

  let weight = fn(from: Point, to: Point) {
    case is_open(to), dict.has_key(steps, #(from, to)) {
      False, _ -> "0"
      True, True -> "2"
      True, False -> "1"
    }
  }

  let points = region |> dict.keys
  let #(min_x, max_x) = extent(points |> list.map(fn(point) { point.x }))
  let #(min_y, max_y) = extent(points |> list.map(fn(point) { point.y }))

  list.range(min_y, max_y)
  |> list.map(fn(y) {
    list.range(min_x, max_x)
    |> list.map(fn(x) {
      let point = Point(x, y)
      // every cell is two columns wide, to fit the emoji
      case dict.get(region, point) {
        Ok(Robot) -> "🤖"
        Ok(Shelter) -> "🏠"
        Ok(Crystal) | Error(_) -> "  "
        Ok(Path) -> {
          let east = weight(point, Point(x + 1, y))
          let key =
            weight(point, Point(x, y - 1))
            <> east
            <> weight(point, Point(x, y + 1))
            <> weight(point, Point(x - 1, y))
          let glyph = case box(key) {
            "" ->
              // no mixed glyph exists for a turn that also has a branch, so
              // keep the path and drop the single lines
              case box(string.replace(key, "1", "0")) {
                "" -> "·"
                glyph -> glyph
              }
            glyph -> glyph
          }
          glyph
          <> case east {
            "1" -> "─"
            "2" -> "═"
            _ -> " "
          }
        }
      }
    })
    |> string.concat
  })
  |> string.join("\n")
}

/// The glyph for the weights of the north, east, south and west lines,
/// where 0 is no line, 1 is single and 2 is double.
fn box(key: String) -> String {
  case key {
    "1000" -> "╵"
    "0100" -> "╶"
    "0010" -> "╷"
    "0001" -> "╴"
    "2000" | "0020" -> "║"
    "0200" | "0002" -> "═"
    "1010" -> "│"
    "2020" -> "║"
    "0101" -> "─"
    "0202" -> "═"
    "1100" -> "└"
    "2100" -> "╙"
    "1200" -> "╘"
    "2200" -> "╚"
    "1001" -> "┘"
    "2001" -> "╜"
    "1002" -> "╛"
    "2002" -> "╝"
    "0110" -> "┌"
    "0210" -> "╒"
    "0120" -> "╓"
    "0220" -> "╔"
    "0011" -> "┐"
    "0012" -> "╕"
    "0021" -> "╖"
    "0022" -> "╗"
    "1110" -> "├"
    "2120" -> "╟"
    "1210" -> "╞"
    "2220" -> "╠"
    "1011" -> "┤"
    "2021" -> "╢"
    "1012" -> "╡"
    "2022" -> "╣"
    "0111" -> "┬"
    "0121" -> "╥"
    "0212" -> "╤"
    "0222" -> "╦"
    "1101" -> "┴"
    "2101" -> "╨"
    "1202" -> "╧"
    "2202" -> "╩"
    "1111" -> "┼"
    "2121" -> "╫"
    "1212" -> "╪"
    "2222" -> "╬"
    _ -> ""
  }
}

fn extent(values: List(Int)) -> #(Int, Int) {
  #(
    values |> list.reduce(int.min) |> result.unwrap(0),
    values |> list.reduce(int.max) |> result.unwrap(0),
  )
}
