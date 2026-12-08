import gleam/option
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util

fn append(input: Int, value: Int) {
  case input {
    0 -> value
    other -> other * 10 + value
  }
  |> Ok
}

fn replace(input: Int, from: Int, to: Int) {
  int.to_string(input)
  |> string.replace(each: int.to_string(from), with: int.to_string(to))
  |> int.parse
}

fn mult(input: Int, by: Int) {
  input
   |> int.multiply(by)
   |> Ok
}

fn div(input: Int, by: Int) {
  input
   |> int.floor_divide(by)
}

pub fn impl(operations: List(fn(Int) -> Result(Int, Nil))) {
  let possible_operations = list.append(operations, operations)
    |> list.append(operations)
    |> list.combinations(3)

  possible_operations
    |> list.map(fn(ops) {
      ops
        |> list.fold(Ok(0), fn(acc, op) { result.map(acc, op) |> result.flatten })
    })
    |> list.map(result.unwrap(_, 0))
    |> list.unique
    |> int.sum
}

fn trunc(val: Int) {
  val -  { val / 10000 } * 10000
}

fn no_op(val: Int) {
  case val > 9999 {
    True -> 0
    False -> val
  }
}

type Operation = fn(Int) -> Result(Int, Nil)

fn explore(observed: set.Set(Int), to_explore: List(Int), operations: List(Operation)) {
  case to_explore {
    [value, ..rest] -> {
      let new_values = operations
        // Apply every operation to the value + truncate
        |> list.map(fn(op){ op(value) |> result.map(no_op) |> result.unwrap(0) })
        // Drop observed values
        |> list.filter(fn(x) { !set.contains(observed, x) })

      // Observe new values
      let new_observed = set.union(observed, set.from_list(new_values))

      // Explore new values
      let new_explore = list.append(rest, new_values) |> list.unique

      explore(new_observed, new_explore, operations)
    }

    [] -> observed
  }
}

pub fn part_two(operations: List(Operation)) {
  let result = explore(set.new(), [0], operations)
    |> set.to_list
    |> int.sum

  echo result
}

pub fn main() {
  // [oct]
  let oct = fn(x: Int){ x |> int.to_base8 |> int.parse }

  // [bksp]
  let bksp = div(_, 10)

  // [9] [*9] [/2] [1->9] [oct] [bksp]
  echo "Sample: 4268, 35332647"
  echo lvl_1([
    append(_, 9),
    mult(_, 9),
    div(_, 2),
    replace(_, 1, 9),
    oct,
    bksp,
  ])

  // [5] [*7] [*6] [1->9] [oct] [bksp] [9] [/2] [0->8]
  echo "Main"
  echo lvl_1([
    append(_, 5),
    mult(_, 7),
    mult(_, 6),
    replace(_, 1, 9),
    oct,
    bksp,
    append(_, 9),
    div(_, 2),
    replace(_, 0, 8),
  ])
}

fn lvl_1(operations: List(fn(Int) -> Result(Int, Nil))) {
  echo "Part 1: " <> string.inspect(impl(operations))

  echo "Part 2: " <> string.inspect(part_two(operations))

  Nil
}
