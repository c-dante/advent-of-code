import gleam/option
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util
import gleamy/priority_queue as pq

pub type Node(value) {
  Node(id: String, value: value)
}

pub type Edge {
  Edge(from: String, to: String)
}

fn reverse(edge: Edge) {
  Edge(edge.to, edge.from)
}

type EdgeList = dict.Dict(String, List(String))

pub type Graph(value) {
  Graph(nodes: dict.Dict(String, Node(value)), edges: EdgeList)
}

pub fn new_graph() {
  Graph(dict.new(), dict.new())
}

fn add_node(graph: Graph(Int), node: Node(Int)) {
  let nodes = dict.insert(graph.nodes, node.id, node)

  Graph(..graph, nodes: nodes)
}

fn add_edge(graph: Graph(_), edge: Edge) {
  let edges = dict.upsert(graph.edges, edge.from, fn(acc) {
    assert dict.has_key(graph.nodes, edge.from) && dict.has_key(graph.nodes, edge.to) as {
      "Edge uses unknown node: " <> string.inspect(edge)
    }

    case edge.to == edge.from, acc {
      True, option.None -> []
      True, option.Some(existing) -> existing

      False, option.None -> [edge.to]
      False, option.Some(existing) -> [edge.to, ..existing] |> list.unique
    }
  })

  Graph(..graph, edges: edges)
}

fn get_neighbors(graph: Graph(value), node: String) {
  dict.get(graph.edges, node) |> result.unwrap([])
}

type Distance(value) {
  Distance(
    graph: Graph(value)
    , source: String
    , distance: dict.Dict(String, Int)
    , queue: pq.Queue(Node(Int))
  )
}

fn walk(distance: Distance(Int)) {
  case pq.pop(distance.queue) {
    Ok(#(focus_node, new_queue)) -> {
      case dict.has_key(distance.distance, focus_node.id) {
        // We've seen this node already, so this is further
        True -> walk(Distance(..distance, queue: new_queue))

        // Update distance + collect the next steps out
        False -> {
          let new_queue_with_next = get_neighbors(distance.graph, focus_node.id)
            |> list.fold(new_queue, fn(acc, it) {
              pq.push(acc, Node(it, focus_node.value + 1))
            })

          let new_distance = dict.upsert(distance.distance, focus_node.id, fn(a) {
            case a {
              option.None -> focus_node.value
              option.Some(other) -> other
            }
          })

          walk(Distance(..distance, distance: new_distance, queue: new_queue_with_next))
        }
      }
    }

    // Queue empty!
    _ -> distance
  }
}

fn dist_map(graph: Graph(Int), source: String) -> Distance(Int) {
  let queue = get_neighbors(graph, source)
    |> list.map(Node(_, 1))
    |> pq.from_list(_, fn(a, b) {
      int.compare(a.value, b.value)
    })

  walk(Distance(graph, source, dict.from_list([#(source, 0)]), queue))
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
          |> list.flat_map(fn(it) { [it, reverse(it)] } )
      }

      _ -> panic as { "Invalid line " <> line }
    }
  })

  let graph = edges
    |> list.flat_map(fn(edge) {
      [Node(edge.from, 1), Node(edge.to, 1)]
    })
    |> list.fold(new_graph(), add_node)
    |> list.fold(edges, _, add_edge)

  // Get the corners
  let distances = dict.filter(graph.edges, fn(_, edges) { list.length(edges) == 2 })
    |> dict.keys
    // Dijkstra them
    |> list.map(dist_map(graph, _))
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
