import util
import gleam/int
import gleam/result
import gleam/option.{Some, None}
import gleam/list
import gleam/string
import gleam/dict
import gleamy/priority_queue as pq

pub type Node(value) {
  Node(id: String, value: value)
}

pub type Edge {
  Edge(from: String, to: String)
}

pub fn reverse(edge: Edge) {
  Edge(edge.to, edge.from)
}

pub type EdgeList = dict.Dict(String, List(String))

pub type Graph(value) {
  Graph(nodes: dict.Dict(String, Node(value)), edges: EdgeList)
}

pub fn new_graph() {
  Graph(dict.new(), dict.new())
}

pub fn add_node(graph: Graph(value), node: Node(value)) {
  let nodes = dict.insert(graph.nodes, node.id, node)

  Graph(..graph, nodes: nodes)
}

pub fn add_edge(graph: Graph(_), edge: Edge) {
  let edges = dict.upsert(graph.edges, edge.from, fn(acc) {
    assert dict.has_key(graph.nodes, edge.from) && dict.has_key(graph.nodes, edge.to) as {
      "Edge uses unknown node: " <> string.inspect(edge)
    }

    case edge.to == edge.from, acc {
      True, None -> []
      True, Some(existing) -> existing

      False, None -> [edge.to]
      False, Some(existing) -> [edge.to, ..existing] |> list.unique
    }
  })

  Graph(..graph, edges: edges)
}

pub fn get_neighbors(graph: Graph(value), node: String) {
  dict.get(graph.edges, node) |> result.unwrap([])
}

pub fn get_neighbor_nodes(graph: Graph(value), node: String) {
  get_neighbors(graph, node)
    |> list.map(dict.get(graph.nodes, _))
    |> util.flatten_list
}

/// (graph, target, source)
type EdgeWeight(value) = fn(Graph(value), String, String) -> Int

pub type Distance(value) {
  Distance(
    graph: Graph(value)
    , source: String
    , edge_weight: EdgeWeight(value)
    , distance: dict.Dict(String, Int)
    , queue: pq.Queue(Node(Int))
  )
}

fn walk(
  distance: Distance(value)
) {
  case pq.pop(distance.queue) {
    Ok(#(focus_node, new_queue)) -> {
      case dict.has_key(distance.distance, focus_node.id) {
        // We've seen this node already, so this is further
        True -> walk(Distance(..distance, queue: new_queue))

        // Update distance + collect the next steps out
        False -> {
          let new_queue_with_next = get_neighbors(distance.graph, focus_node.id)
            |> list.fold(new_queue, fn(acc, it) {
              let weight = distance.edge_weight(distance.graph, it, distance.source)
              pq.push(acc, Node(it, focus_node.value + weight))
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

pub fn dist_map(
  graph: Graph(value),
  edge_weight: EdgeWeight(value),
  source: String
) -> Distance(value) {
  let queue = get_neighbors(graph, source)
    |> list.map(fn(neighbor) {
      Node(neighbor, edge_weight(graph, neighbor, source))
    })
    |> pq.from_list(_, fn(a, b) {
      int.compare(a.value, b.value)
    })

  walk(Distance(
    graph
    , source
    , edge_weight
    , dict.from_list([#(source, 0)])
    , queue
  ))
}
