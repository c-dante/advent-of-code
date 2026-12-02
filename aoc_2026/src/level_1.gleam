import gleam/dict
import gleam/int
import gleam/result
import gleam/list
import gleam/order
import util

pub fn impl(input: String, ordering: fn(Int, Int) -> order.Order) {
  input
  |> util.to_lines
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

pub fn main() {
  echo "Sample"
  echo lvl_1(util.load("input/1_sample.txt"))

  echo "Main"
  echo lvl_1(util.load("input/1.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1"
  echo impl(input, order.reverse(int.compare))

  echo "Part 2"
  echo impl(input, int.compare)
}
