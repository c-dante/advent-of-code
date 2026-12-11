import gleam/io
import gleam/option.{Some, None}
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util
import grid

pub fn impl(input: String) {
  // let map = input
  //   |> util.to_lines
  //   |> list.map(string.split(_, on: ""))
  //   |> grid.make_grid
  //   |> grid.map_cells(content_from_str)
}

pub fn main() {
  echo "Sample 0: 290521, 662985"
  echo lvl_1(util.load("input/n_sample.txt"))

  echo "Main"
  echo lvl_1(util.load("input/n.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1 & 2: " <> string.inspect(impl(input))

  Nil
}
