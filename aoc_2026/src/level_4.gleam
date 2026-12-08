import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util

fn solve(input: String) {
  // rgbrgbrgbr
  // check current pattern against next char, does it work? yes, okay, no? how?

  // ?rv
  // {roygbv}, ?    // match, fine
  // {r}, ?r        // match, fine
  // {v}r, ?rv      // fail, either rrv OR vr

  // o??v???y
  // [o, ?, ?, v, ?, ?, ?, y]
  // o??v
}

pub fn impl(input: String) {
  util.to_lines(input)
  |> list.map(solve)
}

pub fn main() {
  echo "Sample: 16"
  echo lvl_1(util.load("input/4_sample.txt"))

  // echo "Main"
  // echo lvl_1(util.load("input/4.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1: " <> string.inspect(impl(input))

  // echo "Part 2: " <> string.inspect(impl(input, angled_trees))

  Nil
}
