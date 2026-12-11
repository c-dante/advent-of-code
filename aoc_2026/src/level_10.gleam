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

pub fn impl(input: String) {
  let map = input
    |> string.split("\n\n")
    // |> list.map(fn(x) { io.println("Map!\n" <> x) })
    |> list.map(parse_map)
    |> list.map(print_map(_, "Parsed: "))
    |> list.take(1) // For now
    |> list.map(map_to_world)
    |> list.map(print_world(_, "World: "))
    // |> list.map(string.split(_, on: ""))
    // |> grid.make_grid
    // |> grid.map_cells(content_from_str)
    //

    Nil
}

pub fn main() {
  echo "Sample 0: 28 * 36 * 48 = 48384"
  echo lvl_1(util.load("input/10_sample.txt"))

  // echo "Main"
  // echo lvl_1(util.load("input/10.txt"))
}

fn lvl_1(input: String) {
  // As many times as you need to, you can send any single robot an instruction to move up, down, left, or right. For each region, you need to determine the fewest instructions required to move all robots onto a shelter.
  echo "Part 1:" <> string.inspect(impl(input))

  Nil
}
