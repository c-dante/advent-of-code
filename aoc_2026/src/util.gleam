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

pub fn flatten_list(input: List(Result(value, _))) -> List(value) {
  input
  |> list.flat_map(fn(x) {
    case x {
      Ok(v) -> [v]
      _ -> []
    }
  })
}

pub fn not(check: fn(value) -> Bool) {
  fn(it) { !check(it) }
}
