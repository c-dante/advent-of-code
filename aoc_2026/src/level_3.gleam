import gleam/io
import gleam/string
import gleam/dict
import gleam/int
import gleam/result
import gleam/list
import gleam/order
import util

pub type CellState {
  Empty
  Tree
}

pub type Cell {
  Cell(row: Int, col: Int, state: CellState )
}

pub fn impl(input: String) {
  let grid = input
  |> util.to_lines
  |> list.index_map(fn (row, row_idx) {
    let row_dict = row
      |> string.split("")
      |> list.index_map(fn (char, col_idx) {
        let cell = case char {
          "." -> Cell(row_idx, col_idx, Empty)
          "#" -> Cell(row_idx, col_idx, Tree)
          _ -> panic as {
            "Unknown cell: "
              <> char
              <> " at (row="
              <> int.to_string(row_idx)
              <> ", col="
              <> int.to_string(col_idx)
              <> ")"
          }
        }

        #(col_idx, cell)
      })
      |> dict.from_list

      #(row_idx, row_dict)
  })
  |> dict.from_list

  let trees = util.grid_to_list(grid)
    |> list.filter(fn(x) { x.state == Tree })

  // echo "Rows=" <> int.to_string(util.grid_max_row(grid))
  // echo "Cols=" <> int.to_string(util.grid_max_col(grid))

  list.flat_map(trees, fn(tree) {
    echo "Test: " <> string.inspect(tree)
    util.grid_get_row(grid, tree.row)
      |> util.grid_list
      |> list.drop(tree.col + 1)
      |> list.map(fn(x) { x.1 })
      |> list.filter(fn(x) { x.state == Tree })
      |> list.map(fn(it) {
        echo "    Against: " <> string.inspect(it)
        let edge = it.col - tree.col
        echo "    Width: " <> string.inspect(edge)
        let bottom_left = util.grid_get(grid, tree.row + edge, tree.col)
        let bottom_right = util.grid_get(grid, tree.row + edge, tree.col + edge)

        case bottom_left, bottom_right {
          Ok(Cell(_, _, Tree)), Ok(Cell(_, _, Tree)) -> 1
          _, _ -> 0
        }
      })
  })
  |> list.reduce(fn(a, b) { a + b })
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

  echo "Main"
  echo lvl_1(util.load("input/3.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1"
  echo impl(input)

  // echo "Part 2"
  // echo impl(input, int.compare)

  Nil
}
