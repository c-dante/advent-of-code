import gleam/int
import gleam/order
import gleam/result
import gleam/string
import gleam/list
import gleam/dict
import simplifile

pub fn load(path: String) {
  simplifile.read(from: path)
    |> result.unwrap("")
    |> string.trim
}

pub fn to_lines(val: String) {
  val |> string.split("\n")
  |> list.map(string.trim)
  |> list.filter(fn(x) { x != "\n"})
}

pub fn count(items: List(String)) {
  items
    |> list.map(fn(it){
      dict.from_list([#(it, 1)])
    })
    |> list.reduce(fn(a, b){ dict.combine(a, b, fn (x, y) { x + y }) })
    |> result.unwrap(dict.from_list([]))
}

pub fn count_sort(
  items: List(String),
  ordering: fn(Int, Int) -> order.Order
) {
  count(items)
    |> dict.to_list
    |> list.sort(fn(a, b) {
      let #(_, a_val) = a
      let #(_, b_val) = b
      ordering(a_val, b_val)
    })
}

pub type Grid(value) =
  dict.Dict(Int, dict.Dict(Int, value))

pub type GridLine(value) = dict.Dict(Int, value)
pub fn grid_list(grid: GridLine(value)) {
  dict.to_list(grid)
  |> list.sort(fn(a, b) {
    int.compare(a.0, b.0)
  })
}

pub fn grid_max_row(grid: Grid(value)) {
  dict.to_list(grid)
  |> list.map(fn (a) { a.0 })
  |> list.max(int.compare)
  |> result.unwrap(0)
}

pub fn grid_max_col(grid: Grid(value)) {
  dict.get(grid, 0)
  |> result.unwrap(dict.from_list([]))
  |> dict.to_list
  |> list.map(fn (a) { a.0 })
  |> list.max(int.compare)
  |> result.unwrap(0)
}

pub fn grid_get(grid: Grid(value), row: Int, col: Int) {
  dict.get(grid, row)
  |> result.map(dict.get(_, col))
  |> result.flatten
}

pub fn grid_get_row(grid: Grid(value), row: Int) {
  dict.get(grid, row)
  |> result.unwrap(dict.from_list([]))
}

pub fn grid_to_list(grid: Grid(value)) {
  grid
  |> grid_list
  |> list.flat_map(fn(x){ grid_list(x.1) })
  |> list.map(fn(x){ x.1 })
}
