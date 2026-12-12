import gleam/bool
import gleam/dict
import gleam/list
import gleam/result
import gleam/set
import gleam/string

pub fn part_one(input: String) -> String {
  let rooms =
    input
    |> parse

  let assert Ok(t) = rooms |> dict.get("T")

  echo lookup(rooms, t, Point(123, 456), 8)

  "-1"
}

pub fn part_two(input: String) -> String {
  input
  |> parse

  "-1"
}

type Direction {
  North
  East
  South
  West
}

type Connection {
  Connection(from: Direction, to: Direction)
}

type Room {
  Room(
    size: Int,
    recursive: dict.Dict(Point, String),
    mundane: dict.Dict(Connection, Int),
  )
}

fn parse(input: String) -> dict.Dict(String, Room) {
  input
  |> string.trim
  |> string.split("\n\n\n")
  |> list.filter_map(fn(room) {
    case string.split(room, "\n\n") {
      [name, recursive, mundane] -> {
        let name = name |> string.slice(-3, 1)
        let size = recursive |> string.split("\n") |> list.length
        let recursive = recursive |> lay
        let mundane = mundane |> explore
        use mundane <- result.map(mundane)
        #(name, Room(size:, recursive:, mundane:))
      }
      _ -> Error(Nil)
    }
  })
  |> echo
  |> dict.from_list
}

type Point {
  Point(x: Int, y: Int)
}

fn explore(mundane: String) -> Result(dict.Dict(Connection, Int), Nil) {
  // we need to fill the graph, and then find how many steps
  // between any entry point to an exit
  // if there’s no way to get from a direction to another
  // then it’s not in the dictionary

  let path =
    mundane
    |> string.split("\n")
    |> list.index_map(fn(line, y) {
      line
      |> string.split("")
      |> list.index_map(fn(character, x) { #(character, Point(x, y)) })
    })
    |> list.flatten
    |> list.filter_map(fn(entry) {
      case entry {
        #(".", point) -> Ok(point)
        _ -> Error(Nil)
      }
    })

  use point <- result.map(path |> list.first)

  let #(north, east, south, west) =
    list.fold(path, #(point, point, point, point), fn(entries, point) {
      let #(north, east, south, west) = entries
      let north = case point.y < north.y {
        True -> point
        False -> north
      }
      let east = case point.x > east.x {
        True -> point
        False -> east
      }
      let south = case point.y > south.y {
        True -> point
        False -> south
      }
      let west = case point.x < west.x {
        True -> point
        False -> west
      }

      #(north, east, south, west)
    })

  echo #(north, east, south, west)

  // TODO, we need to actually explore this

  dict.new()
}

fn lay(recursive: String) {
  recursive
  |> string.split("\n")
  |> list.index_map(fn(line, y) {
    line
    |> string.split("")
    |> list.index_map(fn(character, x) { #(Point(x, y), character) })
  })
  |> list.flatten
  |> dict.from_list
}

/// Find the room at a given position so
/// we can traverse the graph by expanding
/// a certain number of times
fn lookup(
  rooms: dict.Dict(String, Room),
  room: Room,
  point: Point,
  expansions: Int,
) {
  case expansions {
    0 -> room.recursive |> dict.get(point)
    expansions -> {
      let expansions = expansions - 1

      let x = point.x / room.size
      let y = point.y / room.size
      let parent = Point(x:, y:)

      use name <- result.try(lookup(rooms, room, parent, expansions))
      use next <- result.try(dict.get(rooms, name))

      let x = point.x % room.size
      let y = point.y % room.size
      let point = Point(x:, y:)

      next.recursive |> dict.get(point)
    }
  }
}
