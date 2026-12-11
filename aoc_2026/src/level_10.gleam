import gleam/order
import gleam/float
import gleam/io
import gleam/option
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util
import grid
import graph
import gleamy/priority_queue as pq

// paths (.), crystals (#), robots (@), and shelters (S).
// maps have multiple regions, split by blank lines

type Terrain {
  Path
  Crystal
  Shelter
}

fn terrain_walkable(it: Terrain) {
  case it {
    Path | Shelter -> True
    _ -> False
  }
}

fn terrain_to_str(it: Terrain) {
  case it {
    Path -> "."
    Crystal -> "#"
    Shelter -> "S"
  }
}

type Content {
  Content(terrain: Terrain, robot: Bool)
}

fn content_to_str(input: Content) {
  case input.robot {
    True -> "@"
    False -> terrain_to_str(input.terrain)
  }
}

fn content_from_str(input: String) {
  case input {
    "." -> Content(Path, False)
    "#" -> Content(Crystal, False)
    "@" -> Content(Path, True)
    "S" -> Content(Shelter, False)
    _ -> panic as { "Unhandled: " <> input }
  }
}

type Tile = grid.Cell(Content)
type Map = grid.Grid(Tile)

fn print_map(map: Map, header: String) {
  io.println(header)
  io.println(grid.to_string(map, fn(c){ content_to_str(c.value) }))
  map
}

fn parse_map(input: String) {
  input
    |> util.to_lines
    |> list.map(string.split(_, on: ""))
    |> grid.make_grid
    |> grid.map_cells(content_from_str)
}

// Next step is to make a nav mesh over the map graph
type World {
  World(
    map: Map
    , nav: graph.Graph(Tile)
    , robots: List(Tile) // TODO: keep in sync is going to be hard!
    , shelters: List(Tile)
  )
}

fn print_world(world: World, header: String) {
  print_map(world.map, header)
}

fn cell_to_node(cell: grid.Cell(_)) {
  graph.Node(grid.cell_to_id(cell), cell)
}

fn map_to_world(map: Map) {
  let nav = map
    |> grid.to_list
    |> list.map(cell_to_node)
    |> list.fold(graph.new_graph(), fn(acc, node) {
      let with_node = graph.add_node(acc, node)

      case terrain_walkable(node.value.value.terrain) {
        // Crystal is not connected
        False -> with_node
        True -> {
          // Grab up and left, that should be enough w/ reflexive edge adds
          [grid.get_up(map, node.value), grid.get_left(map, node.value)]
            |> util.flatten_list
            // Ensure walkable
            |> list.filter(fn(it) { terrain_walkable(it.value.terrain) })
            // Connect terrain
            |> list.fold(with_node, fn(acc, cell) {
              let as_node = cell_to_node(cell)
              let edge = graph.Edge(node.id, as_node.id)
              graph.add_node(acc, as_node)
                |> graph.add_edge(edge)
                |> graph.add_edge(graph.reverse(edge))
            })
        }
      }
    })

  let robots = map
    |> grid.to_list
    |> list.filter(fn(it) { it.value.robot })

  let shelters = map
    |> grid.to_list
    |> list.filter(fn(it) { case it.value.terrain {
      Shelter -> True
      _ -> False
    } })

  World(map, nav, robots: robots, shelters: shelters)
}

// 2 parts to the problem
// 1: connectivity. It's not guaranteed each shelter is connected to each robot
// 2: shortest path
// let's do it by a vague A* from each shelter to each robot, marking if there's no path
type NavState {
  NavState(
    world: World
    , path: List(graph.Node(Tile))
    , visited: set.Set(String)
    , source: graph.Node(Tile)
    , target: graph.Node(Tile)
    , found: Bool
    , distance_fn: fn(graph.Node(Tile), graph.Node(Tile)) -> order.Order
  )
}

fn node_distance(from: graph.Node(Tile), to: graph.Node(Tile)) {
  let dx = int.to_float(to.value.row - from.value.row)
  let dy = int.to_float(to.value.col - from.value.col)
  float.square_root({ dx *. dx } +. { dy *. dy })
}

fn visit(state: NavState, node: graph.Node(Tile)) {
  let new_visited = set.insert(state.visited, node.id)
  let new_path = [node, ..state.path]

  case node == state.target {
    // Done!
    True -> Ok(NavState(..state, path: new_path, visited: new_visited, found: True))

    // Deeper
    False -> {
      let sorted_neighbors = graph.get_neighbor_nodes(state.world.nav, node.id)
        |> list.filter(fn(it){ !set.contains(state.visited, it.id) })
        |> list.sort(state.distance_fn)

      let next_state = NavState(..state, path: new_path, visited: new_visited)
      sorted_neighbors
        |> list.find_map(fn(it) {
          visit(next_state, it)
        })
    }
  }
}

fn find_path(world: World, source: String, target: String) {
  let assert Ok(start) = dict.get(world.nav.nodes, source)
  let assert Ok(end) = dict.get(world.nav.nodes, target)
  let distance_fn = fn(a: graph.Node(Tile), b: graph.Node(Tile)) {
    let a = node_distance(end, a) |> result.unwrap(0.0)
    let b = node_distance(end, b) |> result.unwrap(0.0)
    float.compare(a, b)
  }

  let nav = NavState(world, [], set.new(), start, end, False, distance_fn)
  visit(nav, start)
}


pub fn impl(input: String) {
  input
    |> string.split("\n\n")
    // |> list.map(fn(x) { io.println("Map!\n" <> x) })
    |> list.map(parse_map)
    // |> list.map(print_map(_, "Parsed: "))
    // |> list.take(1) // For now
    |> list.map(map_to_world)
    // |> list.map(print_world(_, "World: "))
    |> list.map(fn(it){
      print_world(it, "World: ")
      it.shelters
        |> list.flat_map(fn(shelter) {
          list.map(it.robots, fn(robot) {
            find_path(it, cell_to_node(shelter).id, cell_to_node(robot).id)
              |> result.map(fn(it){
                // io.println("Shelter: " <> string.inspect(shelter)
                // <> "\nRobot: " <> string.inspect(robot)
                // <> "\nPath: " <> string.inspect(it.path))

                it.path
              })
          })
        })
        |> util.flatten_list
        |> list.map(fn(it) { list.length(it) - 1}) // escl start
        |> echo
        |> int.sum
        |> echo
    })
    |> echo
    |> list.reduce(int.multiply)
    |> echo
    // |> list.map(string.split(_, on: ""))
    // |> grid.make_grid
    // |> grid.map_cells(content_from_str)
    //

    Nil
}

pub fn main() {
  echo "Sample 0: 28 * 36 * 48 = 48384"
  echo lvl_1(util.load("input/10_sample.txt"))

  echo "Main"
  echo lvl_1(util.load("input/10.txt"))
}

fn lvl_1(input: String) {
  // As many times as you need to, you can send any single robot an instruction to move up, down, left, or right. For each region, you need to determine the fewest instructions required to move all robots onto a shelter.
  echo "Part 1:" <> string.inspect(impl(input))

  Nil
}
