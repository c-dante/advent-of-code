import gleam/order
import gleam/dict
import gleam/result
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile

pub fn main() -> Nil {
  let lvl_1_input = "57
  57
  55
  57
  76
  78
  57
  45
  43
  78
  43
  76
  43
  78
  57
  45
  57
  76
  43
  43
  76"

  let lvl_1_input = result.unwrap(simplifile.read(from: "1.input"), "")
  io.println(lvl_1(lvl_1_input, order.reverse(int.compare)) |> string.inspect)
  io.println(lvl_1(lvl_1_input, int.compare) |> string.inspect)
}

fn lvl_1(input: String, ordering: fn(Int, Int) -> order.Order) {
  input
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.map(int.parse)
  |> result.values
  |> list.map(fn(it) { dict.from_list([#(int.to_string(it), 1)]) })
  |> list.reduce(fn(a, b){ dict.combine(a, b, fn (x, y) { x + y }) })
  |> result.unwrap(dict.from_list([]))
  |> dict.to_list
  |> list.sort(fn(a, b) {
    let #(_, a_val) = a
    let #(_, b_val) = b
    ordering(a_val, b_val)
  })
  |> list.take(3)
  |> echo
  |> list.fold(1, fn(a, b) {
    let #(val, _) = b
    a * result.unwrap(int.parse(val), 1)
  })
}
