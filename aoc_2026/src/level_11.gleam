import gleam/io
import gleam/option.{Some, None}
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util
import grid
import gleam/regexp as re

type Comparator {
  LessThan
  GreaterThan
}

type Instruction {
  Condition(comparison: Comparator, value: Int, instruction: Instruction)
  Add(value: Int)
  Subtract(value: Int)
}

fn parse_math(input: String) {
  let assert Ok(math_split) = re.from_string("(acc|-?\\d+) (\\+|-) (acc|-?\\d+)")
  case re.scan(math_split, input) {
    [re.Match(_, [
      Some(left), Some(operator), Some(right)
    ])] -> {
      case operator {
        "-" -> int.parse(left) |> result.map(Subtract)
        "+" -> int.parse(right) |> result.map(Add)
        _ -> panic as { "Unknown operator: " <> operator <> ", from: " <> input }
      }
    }
    _ -> panic as { "Unhandled Input: " <> input }
  }
}

fn parse_condition(input: String, instruction: Instruction) {
  let assert Ok(comparison_split) = re.from_string("acc (>|<) (-?\\d+)")
  case re.scan(comparison_split, input) {
    [re.Match(_, [
      Some(operator), Some(digit)
    ])] -> {
      case operator {
        ">" -> int.parse(digit) |> result.map(Condition(GreaterThan, _, instruction))
        "<" -> int.parse(digit) |> result.map(Condition(LessThan, _, instruction))
        _ -> panic as { "Unknown operator: " <> operator <> ", from: " <> input }
      }
    }
    _ -> panic as { "Unhandled Input: " <> input }
  }
}

fn parse_line(input: String) {
  let assert Ok(guard_split) = re.from_string("(.*) if (.*)")

  let predicate_str = string.remove_prefix(input, "acc = ")

  // Check for guards
  let assert Ok(out) = case re.scan(guard_split, predicate_str) {
    [re.Match(_, [
      Some(left), Some(right)
    ])] -> {
      let assert Ok(instruction) = parse_math(left)
      parse_condition(right, instruction)
    }

    _ -> parse_math(predicate_str)
  }

  out
}

fn run_instruction(acc: Int, it: Instruction) {
  case it {
    Add(value) -> acc + value
    Subtract(value) -> value - acc
    Condition(LessThan, value, action) if acc < value -> run_instruction(acc, action)
    Condition(GreaterThan, value, action) if acc > value -> run_instruction(acc, action)
    _ -> acc
  }
}

pub fn impl(input: String) {
  input
    |> util.to_lines
    |> list.map(parse_line)
    |> list.fold(2026, run_instruction)
    |> echo

  Nil
}

pub fn main() {
  echo "Sample 0: 3545"
  echo lvl_1(util.load("input/11_sample.txt"))

  echo "Main"
  echo lvl_1(util.load("input/11.txt"))
}

fn lvl_1(input: String) {
  echo "Part 1 & 2: " <> string.inspect(impl(input))

  Nil
}
