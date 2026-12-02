import gleam/order
import gleam/int
import gleam/string
import gleam/dict
import gleam/result
import gleam/list
import util

pub type Cursor {
  Cursor(pointer: Int, distance: Int)
}

pub fn impl(program: String, start: String) {
  let ring = dict.from_list([
    #("r", 0),
    #("o", 1),
    #("y", 2),
    #("g", 3),
    #("b", 4),
    #("v", 5),
  ])
  let mod = 6

  let start = Cursor(
    pointer: dict.get(ring, start) |> result.unwrap(0),
    distance: 0
  )

  program
    |> string.split("")
    |> list.fold(start, fn (cursor, goal) {
      let target = dict.get(ring, goal) |> result.unwrap(0)
      let travel = case target == cursor.pointer {
        True -> mod
        False -> { mod + { target - cursor.pointer } } % mod
      }
      // echo "From " <> string.inspect(cursor) <> " to " <> goal <> " is " <> string.inspect(travel)

      Cursor(
        pointer: target,
        distance: cursor.distance + travel
      )
    })
}

fn optimize_program(input: String) {
  let instructions = input
    |> string.split("")
    |> util.count

    let expand = fn(letter: String) {
      dict.get(instructions, letter)
      |> result.unwrap(0)
      |> string.repeat(letter, _)
    }

    expand("r") <> expand("v") <> expand("b") <> expand("g") <> expand("y") <> expand("o")
}

pub fn main() {
  echo "Sample"
  lvl_1(util.load("input/2_sample.txt"))

  echo "Main"
  lvl_1(util.load("input/2.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1"
  echo impl(input, "r")

  echo "Part 2"
  echo impl(optimize_program(input), "r")
}
