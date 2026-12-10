import gleam/option
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util

pub fn impl(input: String) {
  todo
}

pub fn main() {
  echo "Sample: dceacbed"
  echo lvl_1(util.load("input/8_sample.txt"))

  echo "Main"
  echo lvl_1(util.load("input/8.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1: " <> string.inspect(impl(input))

  // echo "Part 2: " <> string.inspect(part_two(operations))

  Nil
}
