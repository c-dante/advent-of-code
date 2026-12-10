import gleam/option.{Some, None}
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util
import point.{Point}
import gleam/regexp

type Action {
  Location(pt: point.Point)
  Translation(pt: point.Point, subject: String)
  // X = pt + Y
  // X = pt + Z
  // Y = Z
  //
  // X = pt + A
  // Y = pt + A
  // X = Y
  Between(source: String, target: String)
  // Extended Infer?
  // X = A to B
  // X = B to A
  // A = B
  //
  // X = A to B
  // Y = A to B
  // X = Y
  Alias(target: String)
}

type Instruction {
  Instruction(subject: String, action: Action)
}

fn try_location(input: String) -> Result(Action, Nil) {
  let assert Ok(re) = regexp.from_string("at (\\d+),(\\d+)")
  case regexp.scan(re, input) {
    [
      regexp.Match(_, [Some(x), Some(y)])
    ] -> {
      let assert Ok(x) = int.parse(x)
      let assert Ok(y) = int.parse(y)
      Ok(Location(Point(x, y)))
    }
    _ -> Error(Nil)
  }
}

fn try_offset(input: String) -> Result(Action, Nil) {
  let assert Ok(re) = regexp.from_string("([+-]\\d+),([+-]\\d+) from (\\w+)")
  case regexp.scan(re, input) {
    [
      regexp.Match(_, [Some(x), Some(y), Some(subject)])
    ] -> {
      let assert Ok(x) = int.parse(x)
      let assert Ok(y) = int.parse(y)
      Ok(Translation(Point(x, y), subject))
    }
    _ -> Error(Nil)
  }
}

fn try_between(input: String) -> Result(Action, Nil) {
  let assert Ok(re) = regexp.from_string("between (\\w+) and (\\w+)")
  case regexp.scan(re, input) {
    [
      regexp.Match(_, [Some(source), Some(target)])
    ] -> {
      Ok(Between(source, target))
    }
    _ -> Error(Nil)
  }
}

fn parse_action(input: String) -> Result(Action, Nil) {
  try_location(input)
    |> result.lazy_or(fn(){ try_offset(input) })
    |> result.lazy_or(fn(){ try_between(input) })
}

fn to_instruction(input: String) {
  let assert Ok(re) = regexp.from_string("(\\w+) is (.*)")
  case regexp.scan(re, input) {
    [
      regexp.Match(_, [Some(subject), Some(action), .._])
    ] -> parse_action(action) |> result.map(Instruction(subject, _))
    _ -> panic as { "Invalid input " <> input }
  }
}

type InstructionMap = dict.Dict(String, Action)

fn resolve(instructions: InstructionMap, target: String) {
  dict.get(instructions, target)
    |> result.map(fn(x) {
      case x {
        Location(pt) -> #(pt, instructions)

        Translation(pt, subject) -> {
          let assert Ok(#(source, updates)) = resolve(instructions, subject)
          let out = point.add(pt, source)
          #(out, dict.insert(updates, target, Location(out)))
        }

        Between(from, to) -> {
          let assert Ok(#(from_pt, updates)) = resolve(instructions, from)
          let assert Ok(#(to_pt, updates)) = resolve(updates, to)
          let out = Point({from_pt.x + to_pt.x} / 2, {from_pt.y + to_pt.y} / 2)
          #(out, dict.insert(updates, target, Location(out)))
        }

        Alias(target) -> {
          let assert Ok(#(out, updates)) = resolve(instructions, target)
          #(out, dict.insert(updates, target, Location(out)))
        }
      }
    })
}

pub fn impl(input: String) {
  let instructions = input
    |> util.to_lines
    |> list.map(to_instruction)
    |> util.flatten_list
    |> list.map(fn(it) { #(it.subject, it.action) })
    |> dict.from_list
    // |> echo

  let assert Ok(#(pt, instructions)) = resolve(instructions, "SHOVEL")
  echo "SHOVEL: " <> string.inspect(pt)

  // Inference required
  let x = resolve(instructions, "X")
    |> result.map(fn(x) { x.0 })

  echo "X: " <> string.inspect(x)

  Nil
}

pub fn main() {
  echo "Sample: 10185,13797"
  echo lvl_1(util.load("input/7_sample.txt"))

  echo "Main"
  echo lvl_1(util.load("input/7.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1 & 2: " <> string.inspect(impl(input))

  Nil
}
