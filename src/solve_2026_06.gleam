import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub fn part_one(input: String) -> String {
  input
  |> parse
  |> peel
  |> int.to_string
}

pub fn part_two(input: String) -> String {
  input
  |> parse

  -1
  |> int.to_string
}

fn peel(graph: Dict(Int, Set(Int))) {
  let peeled = {
    use graph, node, connections <- dict.fold(graph, graph)
    case set.size(connections) < 4 {
      True -> remove(graph, node)
      False -> graph
    }
  }
  case dict.size(peeled) {
    1 -> peeled |> dict.keys |> list.first |> result.unwrap(-1)
    _ -> peel(peeled)
  }
}

fn add(graph: Dict(Int, Set(Int)), node: Int, connections: Set(Int)) {
  let graph =
    graph
    |> dict.upsert(node, fn(existing) {
      existing |> option.unwrap(set.new()) |> set.union(connections)
    })
  use graph, connection <- set.fold(connections, graph)
  use set <- dict.upsert(graph, connection)
  set |> option.unwrap(set.new()) |> set.insert(node)
}

fn remove(graph: Dict(Int, Set(Int)), node: Int) {
  let connections = graph |> dict.get(node) |> result.unwrap(set.new())
  let graph = graph |> dict.delete(node)
  use graph, connection <- set.fold(connections, graph)
  use set <- dict.upsert(graph, connection)
  set |> option.unwrap(set.new()) |> set.delete(node)
}

fn parse(input: String) -> Dict(Int, Set(Int)) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.filter_map(string.split_once(_, "-"))
  |> list.filter_map(fn(pair) {
    let #(node, connections) = pair
    case int.parse(node) {
      Ok(node) ->
        Ok(#(
          node,
          connections
            |> string.split(",")
            |> list.filter_map(int.parse)
            |> set.from_list,
        ))
      Error(_) -> Error(Nil)
    }
  })
  |> list.fold(dict.new(), fn(graph, pair) {
    let #(node, connections) = pair
    add(graph, node, connections)
  })
}
