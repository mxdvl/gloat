import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set
import gleam/string

pub fn part_one(input: String) -> String {
  let rooms =
    input
    |> parse

  rooms
  |> crossing(8)
  |> result.unwrap(-1)
  |> int.to_string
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
        use mundane <- result.map(mundane |> open_points |> explore)
        #(name, Room(size:, recursive:, mundane:))
      }
      _ -> Error(Nil)
    }
  })
  |> dict.from_list
}

type Point {
  Point(x: Int, y: Int)
}

/// The points of a mundane room that are empty space
fn open_points(mundane: String) -> List(Point) {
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
}

fn explore(path: List(Point)) -> Result(dict.Dict(Connection, Int), Nil) {
  // we need to fill the graph, and then find how many steps
  // between any entry point to an exit
  // if there’s no way to get from a direction to another
  // then it’s not in the dictionary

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

  let open = set.from_list(path)
  let doors = [#(North, north), #(East, east), #(South, south), #(West, west)]

  {
    use #(from, start) <- list.flat_map(doors)
    let distances = spread(open, [start], dict.from_list([#(start, 0)]), 0)

    use #(to, end) <- list.filter_map(doors)
    case from == to {
      True -> Error(Nil)
      False ->
        dict.get(distances, end)
        |> result.map(fn(steps) { #(Connection(from:, to:), steps) })
    }
  }
  |> dict.from_list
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

// -- Jean-Claude --

// How `crossing` works
//
// The map is rooms inside rooms inside rooms, far too big to walk cell by
// cell (trillions of cells), so we never build it. Instead each room is
// summed up by how it looks from the outside:
//
// 1. Every mundane room has exactly one opening in the middle of each side,
//    so from the outside it is four doors, and the steps between the pairs of
//    doors that are connected. That is what `explore` works out, and
//    `level_zero` turns it into a `Table`.
//
// 2. A room made of other rooms looks the same from the outside: doors on its
//    edges, and the steps between the ones that are connected. We can build its
//    table from the tables of the rooms it is made of (`compose`): their
//    door to door steps, plus one step across where two doors face each other,
//    then the cheapest way from each outer door to the other outer doors.
//
// 3. This stays cheap because almost no outer doors connect to each other.
//    On the real input no table has more than 12 entries, however many levels
//    we go up, so each level is only a handful of entries for each room type.
//
// 4. One level is one expansion. At the end the answer is the cheapest way
//    from a west door to an east door of room `T`.
//
// A door's `index` is how far along its side it is, counted in mundane rooms
// (so it is always 0 for a single room), which keeps the doors of bigger rooms
// apart. Checked against the page: 40 steps at no expansions, 19472200 at 8.

fn neighbours(point: Point) -> List(Point) {
  [
    Point(point.x, point.y - 1),
    Point(point.x + 1, point.y),
    Point(point.x, point.y + 1),
    Point(point.x - 1, point.y),
  ]
}

/// Breadth first: the number of steps from where we started to every point
/// we can reach, one ring of points at a time.
fn spread(
  open: set.Set(Point),
  frontier: List(Point),
  seen: dict.Dict(Point, Int),
  steps: Int,
) -> dict.Dict(Point, Int) {
  let next =
    frontier
    |> list.flat_map(neighbours)
    |> list.filter(fn(point) {
      set.contains(open, point) && !dict.has_key(seen, point)
    })
    |> list.unique

  case next {
    [] -> seen
    _ -> {
      let steps = steps + 1
      let seen =
        list.fold(next, seen, fn(seen, point) {
          dict.insert(seen, point, steps)
        })
      spread(open, next, seen, steps)
    }
  }
}

fn power(base: Int, exponent: Int) -> Int {
  case exponent {
    0 -> 1
    _ -> base * power(base, exponent - 1)
  }
}

/// A door on the outside of a room, `index` counts along that side
/// across all the mundane rooms that make it up
type Door {
  Door(side: Direction, index: Int)
}

/// The steps between each pair of doors that are connected through a room
type Table =
  dict.Dict(#(Door, Door), Int)

/// A door of one of the rooms that a bigger room is made of
type Node {
  Node(x: Int, y: Int, door: Door)
}

type Edges =
  dict.Dict(Node, List(#(Node, Int)))

fn add_edge(edges: Edges, from: Node, to: Node, steps: Int) -> Edges {
  dict.upsert(edges, from, fn(existing) {
    case existing {
      Some(others) -> [#(to, steps), ..others]
      None -> [#(to, steps)]
    }
  })
}

/// A single mundane room has a door in the middle of each side
fn level_zero(room: Room) -> Table {
  room.mundane
  |> dict.to_list
  |> list.map(fn(entry) {
    let #(Connection(from:, to:), steps) = entry
    #(#(Door(from, 0), Door(to, 0)), steps)
  })
  |> dict.from_list
}

/// The table of a room made of other rooms, one level further than the
/// `tables` we are given, where `span` is how many mundane rooms wide the
/// rooms in `tables` are.
fn compose(room: Room, tables: dict.Dict(String, Table), span: Int) -> Table {
  let n = room.size

  // the doors of each room it is made of, and how they connect
  let edges =
    room.recursive
    |> dict.to_list
    |> list.fold(dict.new(), fn(edges, entry) {
      let #(Point(x:, y:), name) = entry
      let table = dict.get(tables, name) |> result.unwrap(dict.new())
      table
      |> dict.to_list
      |> list.fold(edges, fn(edges, entry) {
        let #(#(from, to), steps) = entry
        add_edge(edges, Node(x, y, from), Node(x, y, to), steps)
      })
    })

  // and a step through the doors that face each other
  let edges =
    edges
    |> dict.keys
    |> list.fold(edges, fn(edges, node) {
      let partner = case node.door.side {
        East -> Ok(Node(node.x + 1, node.y, Door(West, node.door.index)))
        South -> Ok(Node(node.x, node.y + 1, Door(North, node.door.index)))
        _ -> Error(Nil)
      }
      case partner {
        Ok(partner) ->
          case dict.has_key(edges, partner) {
            True ->
              edges
              |> add_edge(node, partner, 1)
              |> add_edge(partner, node, 1)
            False -> edges
          }
        Error(_) -> edges
      }
    })

  // the doors on the outside of this room are the ones we can leave by
  let boundary =
    edges
    |> dict.keys
    |> list.filter(fn(node) {
      case node.door.side {
        West -> node.x == 0
        East -> node.x == n - 1
        North -> node.y == 0
        South -> node.y == n - 1
      }
    })

  let position = fn(node: Node) {
    let along = case node.door.side {
      West | East -> node.y
      North | South -> node.x
    }
    Door(node.door.side, along * span + node.door.index)
  }

  list.flat_map(boundary, fn(from) {
    let distances = shortest(edges, from)
    list.filter_map(boundary, fn(to) {
      case to == from {
        True -> Error(Nil)
        False ->
          dict.get(distances, to)
          |> result.map(fn(steps) { #(#(position(from), position(to)), steps) })
      }
    })
  })
  |> dict.from_list
}

/// The steps from a door to all the doors that can be reached from it
fn shortest(edges: Edges, start: Node) -> dict.Dict(Node, Int) {
  settle(edges, [#(0, start)], dict.from_list([#(start, 0)]))
}

/// Keep the queue ordered, the fewest steps first
fn insert_sorted(
  queue: List(#(Int, Node)),
  item: #(Int, Node),
) -> List(#(Int, Node)) {
  case queue {
    [first, ..rest] if first.0 <= item.0 -> [
      first,
      ..insert_sorted(rest, item)
    ]
    _ -> [item, ..queue]
  }
}

fn settle(
  edges: Edges,
  queue: List(#(Int, Node)),
  distances: dict.Dict(Node, Int),
) -> dict.Dict(Node, Int) {
  case queue {
    [] -> distances
    [#(steps, node), ..rest] ->
      case dict.get(distances, node) {
        // we have since found a shorter way here
        Ok(known) if known < steps -> settle(edges, rest, distances)
        _ -> {
          let #(queue, distances) =
            dict.get(edges, node)
            |> result.unwrap([])
            |> list.fold(#(rest, distances), fn(state, edge) {
              let #(queue, distances) = state
              let #(next, weight) = edge
              let steps = steps + weight
              case dict.get(distances, next) {
                Ok(known) if known <= steps -> state
                _ -> #(
                  insert_sorted(queue, #(steps, next)),
                  dict.insert(distances, next, steps),
                )
              }
            })
          settle(edges, queue, distances)
        }
      }
  }
}

/// The fewest steps from any empty space in the leftmost column to any empty
/// space in the rightmost column, after a number of expansions. Instead of
/// walking the map, each level of rooms is summed up by the steps between
/// its doors, so every room is only worked out once for each level.
fn crossing(
  rooms: dict.Dict(String, Room),
  expansions: Int,
) -> Result(Int, Nil) {
  use t <- result.try(dict.get(rooms, "T"))

  let tables =
    list.fold(
      list.range(0, expansions),
      dict.map_values(rooms, fn(_, room) { level_zero(room) }),
      fn(tables, level) {
        let span = power(t.size, level)
        dict.map_values(rooms, fn(_, room) { compose(room, tables, span) })
      },
    )

  use table <- result.try(dict.get(tables, "T"))
  table
  |> dict.to_list
  |> list.filter_map(fn(entry) {
    case entry {
      #(#(Door(West, _), Door(East, _)), steps) -> Ok(steps)
      _ -> Error(Nil)
    }
  })
  |> list.reduce(int.min)
}
