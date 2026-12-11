import gleam/string
import gleam/int
import gleam/list
import gleam/result
import gleam/option.{Some, None}
import gleam/dict

pub type Cell(value) {
  Cell(row: Int, col: Int, value: value )
}

pub fn cell_to_id(cell: Cell(_)) {
  "r=" <> int.to_string(cell.row) <> "," <>
  "c=" <> int.to_string(cell.col)
}

pub type GridLine(value) = dict.Dict(Int, value)

pub type Grid(value) = dict.Dict(Int, GridLine(value))

// gleam dict.to_list is not ordered

pub fn line_to_list(grid_line: GridLine(value)) {
  dict.to_list(grid_line)
  |> list.sort(fn(a, b) {
    int.compare(a.0, b.0)
  })
}

pub fn to_list(grid: Grid(value)) {
  grid
  |> line_to_list
  |> list.flat_map(fn(x){ line_to_list(x.1) })
  |> list.map(fn(x){ x.1 })
}

pub fn max_row(grid: Grid(value)) {
  dict.to_list(grid)
  |> list.map(fn (a) { a.0 })
  |> list.max(int.compare)
  |> result.unwrap(0)
}

pub fn max_col(grid: Grid(value)) {
  dict.get(grid, 0)
  |> result.unwrap(dict.from_list([]))
  |> dict.to_list
  |> list.map(fn (a) { a.0 })
  |> list.max(int.compare)
  |> result.unwrap(0)
}

pub fn get_up(grid: Grid(value), cell: Cell(_)) {
  get(grid, cell.row - 1, cell.col)
}

pub fn get_down(grid: Grid(value), cell: Cell(_)) {
  get(grid, cell.row + 1, cell.col)
}

pub fn get_right(grid: Grid(value), cell: Cell(_)) {
  get(grid, cell.row, cell.col + 1)
}

pub fn get_left(grid: Grid(value), cell: Cell(_)) {
  get(grid, cell.row, cell.col - 1)
}

pub fn get(grid: Grid(value), row: Int, col: Int) {
  dict.get(grid, row)
  |> result.map(dict.get(_, col))
  |> result.flatten
}

pub fn set(grid: Grid(value), row: Int, col: Int, content: value) {
  dict.upsert(grid, row, fn(it) {
    case it {
      Some(line) -> dict.insert(line, col, content)
      None -> panic as "Cannot extend a grid"
    }
  })
}

pub fn set_cell(grid: Grid(Cell(value)), cell: Cell(value)) {
  dict.upsert(grid, cell.row, fn(it) {
    case it {
      Some(line) -> dict.insert(line, cell.col, cell)
      None -> panic as "Cannot extend a grid"
    }
  })
}

pub fn row(grid: Grid(value), row: Int) {
  dict.get(grid, row)
  |> result.unwrap(dict.from_list([]))
}

pub fn map_values(grid: Grid(a), xform: fn(a) -> value) {
  dict.map_values(grid, fn(_, row) {
    dict.map_values(row, fn(_, it) { xform(it) })
  })
}

pub fn map_cells(grid: Grid(Cell(a)), xform: fn(a) -> value) -> Grid(Cell(value)) {
  dict.map_values(grid, fn(_, row) {
    dict.map_values(row, fn(_, it) {
      Cell(..it, value: xform(it.value))
    })
  })
}

pub fn make_grid(input: List(List(value))) -> Grid(Cell(value)) {
  list.index_map(input, fn (row, row_idx) {
    let row_items = list.index_map(row, fn (a, col_idx) {
      #(col_idx, Cell(row_idx, col_idx, a))
    })
    |> dict.from_list

    #(row_idx, row_items)
  })
  |> dict.from_list
}

pub fn to_string(
  grid: Grid(value),
  render: fn(value) -> String
) {
  dict.map_values(grid, fn(_, row) {
    dict.to_list(row)
    |> list.sort(fn(a, b) {
      int.compare(a.0, b.0)
    })
    |> list.map(fn(it){ render(it.1) })
    |> string.join("")
  })
    |> dict.to_list
    |> list.sort(fn(a, b) {
      int.compare(a.0, b.0)
    })
    |> list.map(fn(it) { it.1 })
    |> string.join("\n")
}
