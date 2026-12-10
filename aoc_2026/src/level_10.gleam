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

// paths (.), crystals (#), robots (@), and shelters (S).
// maps have multiple regions, split by blank lines

type Terrain {
  Path
  Crystal
  Shelter
}

fn terrain_to_str(input: Terrain) {
  case input {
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

type Map = grid.Grid(grid.Cell(Content))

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

pub fn impl(input: String) {
  let map = input
    |> string.split("\n\n")
    // |> list.map(fn(x) { io.println("Map!\n" <> x) })
    |> list.map(parse_map)
    |> list.map(print_map(_, "Parsed: "))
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
