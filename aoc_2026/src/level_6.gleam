import gleam/string
import gleam/dict
import gleam/list
import util
import graph.{Edge, Node}

fn edge_weight(graph: graph.Graph(_), source: String, target: String) {
  1
}

pub fn impl(input: String) {
  let edges = input
  |> util.to_lines
  |> list.flat_map(fn (line) {
    case string.split(line, "-") {
      [node, parts] -> {
        parts
          |> string.split(",")
          |> list.map(Edge(node, _))
          |> list.flat_map(fn(it) { [it, graph.reverse(it)] } )
      }

      _ -> panic as { "Invalid line " <> line }
    }
  })

  let graph = edges
    |> list.flat_map(fn(edge) {
      [Node(edge.from, 1), Node(edge.to, 1)]
    })
    |> list.fold(graph.new_graph(), graph.add_node)
    |> list.fold(edges, _, graph.add_edge)

  // Get the corners
  let distances = dict.filter(graph.edges, fn(_, edges) { list.length(edges) == 2 })
    |> dict.keys
    // Dijkstra them
    |> list.map(graph.dist_map(graph, edge_weight, _))
    // |> echo
    // Flatten out all edges
    |> list.flat_map(fn(dist) {
      dist.distance
        |> dict.to_list
        |> list.map(fn(it) {
          Node(dist.source <> it.0, it)
        })
    })
    // Group by distance
    |> list.group(fn(it) {
      it.value.1
    })
    // |> echo
    // Sub-group by target
    |> dict.map_values(fn(_, group) {
      list.group(group, fn(it) {
        it.value.0
      })
    })
    // |> echo
    // Filter to the node with all 4 same distance
    |> dict.map_values(fn(distance, targets) {
      targets
        |> dict.filter(fn(target, edges) {
          list.length(edges) == 4
        })
    })
    // Project out
    |> dict.to_list
    |> list.filter_map(fn(it) {
      let #(dist, targets) = it
      case dict.to_list(targets) {
        [] -> Error(Nil)
        [#(key, _), ..] -> Ok(#(key, dist))
      }
    })
}

pub fn main() {
  echo "Sample: 6"
  echo lvl_1(util.load("input/6_sample.txt"))

  // ID 1 at 11,20, place the light with ID 2 at 10,22, and place the light with ID 3 at 12,20, then the light with ID 7 would end up at coordinates 12,22

  echo "Main"
  echo lvl_1(util.load("input/6.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1: " <> string.inspect(impl(input))

  // echo "Part 2: " <> string.inspect(part_two(operations))
  // The light with ID 1 goes at coordinates 47,30.
  // The light with ID 2 goes at coordinates 29,59.
  // The light with ID 3 goes at coordinates 56,35.
  // what are the coordinates of the light with ID 2026


  Nil
}
