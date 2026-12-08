import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util
import grid

pub type TreeState {
  Empty
  Tree
}

type Planted = grid.Cell(TreeState)

fn make_tree_grid(input: String) {
  input
    |> util.to_lines
    |> list.map(string.split(_, ""))
    |> grid.make_grid
    |> grid.map_cells(fn (char) {
      case char {
        "." -> Empty
        "#" -> Tree
        _ -> panic as { "Unknown cell value: " <> char }
      }
    })
}

pub type Candidate {
  Candidate(row_dist: Int, col_dist: Int, tree: Planted)
}

fn aligned_trees(base: Planted, tree_grid: grid.Grid(Planted)) -> List(Candidate) {
  grid.row(tree_grid, base.row)
    |> grid.line_to_list
    |> list.drop(base.col + 1)
    |> list.filter_map(fn(it) {
      case it {
        #(_, cell) if cell.value == Tree -> Ok(Candidate(0, cell.col - base.col, cell))
        _ -> Error(Nil)
      }
    })
}

fn angled_trees(base: Planted, tree_grid: grid.Grid(Planted)) -> List(Candidate) {
  grid.to_list(tree_grid)
    |> list.filter_map(fn(it) {
      case it {
        grid.Cell(row, col, Tree) as cell if row >= base.row && col > base.col -> {
          Ok(Candidate(row - base.row, col - base.col, cell))
        }
        _ -> Error(Nil)
      }
    })
}

pub fn impl(input: String, candidates: fn(Planted, grid.Grid(Planted)) -> List(Candidate)) {
  let tree_grid = make_tree_grid(input)

  let trees = grid.to_list(tree_grid)
    |> list.filter(fn(x) { x.value == Tree })

  list.flat_map(trees, fn(tree) {
    candidates(tree, tree_grid)
      |> list.map(fn(it) {
        let dx = it.col_dist
        let dy = it.row_dist
        let bottom_left = grid.get(tree_grid, tree.row + dx, tree.col - dy)
        let bottom_right = grid.get(tree_grid, it.tree.row + dx, it.tree.col - dy)
        // echo "Compare: "
        //   <> string.inspect(tree) <> "> "
        //   <> string.inspect(it) <> ", "
        //   <> string.inspect(bottom_left) <> ", "
        //   <> string.inspect(bottom_right)

        case bottom_left, bottom_right {
          Ok(grid.Cell(_, _, Tree)), Ok(grid.Cell(_, _, Tree)) -> 1
          _, _ -> 0
        }
      })
  })
  |> list.fold(0, fn(a, b) { a + b })
}

pub fn main() {
  // echo "Sample 0: 1"
  // echo lvl_1(util.load("input/3_sample_0.txt"))

  // echo "Sample 1: 2"
  // echo lvl_1(util.load("input/3_sample_1.txt"))

  // echo "Sample 2: 30"
  // echo lvl_1(util.load("input/3_sample_2.txt"))

  // echo "Sample 3: 5"
  // echo lvl_1(util.load("input/3_sample_3.txt"))

  // echo "Sample 4: 2"
  // echo lvl_1(util.load("input/3_sample_4.txt"))

  // echo "Sample 5: 2"
  // echo lvl_1(util.load("input/3_sample_5.txt"))

  echo "Sample 2.0...3: 1"
  echo lvl_1(util.load("input/3_sample_2_0.txt"))
  echo lvl_1(util.load("input/3_sample_2_1.txt"))
  echo lvl_1(util.load("input/3_sample_2_2.txt"))
  echo lvl_1(util.load("input/3_sample_2_3.txt"))

  echo "Sample 2.4: 6"
  echo lvl_1(util.load("input/3_sample_2_4.txt"))

  echo "Sample 2.5: 5"
  echo lvl_1(util.load("input/3_sample_2_5.txt"))

  echo "Sample 2.6: 196"
  echo lvl_1(util.load("input/3_sample_2_6.txt"))

  echo "Main"
  echo lvl_1(util.load("input/3.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1: " <> string.inspect(impl(input, aligned_trees))

  echo "Part 2: " <> string.inspect(impl(input, angled_trees))

  Nil
}
