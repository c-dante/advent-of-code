import gleam/option
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util

type Basis {
  Basis(seed: String, start: Int, length: Int)
}

fn get_input(in: String, n: Int, until: Int) {
  case string.length(in) < until {
    True -> {
      let next = in <> string.slice(in, n - 1, n) |> string.reverse
      get_input(next, n + 1, until)
    }

    False -> in
  }
}

fn solve(basis: Basis) {
  let input = get_input(basis.seed, 1, basis.start + basis.length)
  echo input
  string.slice(input, basis.start - 1, basis.length)
}

pub fn impl(input: String) {
  let input = case input |> util.to_lines {
    [seed_raw, start_raw, length_raw, .._] -> {
      let seed = string.remove_prefix(seed_raw, "Seed: ")
      let assert Ok(start) = string.remove_prefix(start_raw, "Password start: ") |> int.parse
      let assert Ok(length) = string.remove_prefix(length_raw, "Password length: ") |> int.parse
      Basis(seed, start, length)
    }

    _ -> panic as "Invalid input"
  }

  solve(input)
}

pub fn main() {
  echo "Sample: dceacbed"
  echo lvl_1(util.load("input/8_sample.txt"))

  echo "Main"
  echo lvl_1(util.load("input/8.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1: " <> impl(input)

  // echo "Part 2: " <> string.inspect(part_two(operations))

  Nil
}
