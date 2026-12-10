import gleam/io
import gleam/option
import gleam/set
import gleam/result
import gleam/string
import gleam/dict
import gleam/int
import gleam/list
import util
import grid

type Connection {
  RightDown
  RightUp
  Vertical
  Horizontal
  LeftUp
  LeftDown
}

type Content {
  Obstruction
  Solder(direction: Connection)
  Undecided(options: List(Connection))
}

fn content_to_str(input: Content) {
  case input {
    Solder(RightDown) -> "F"
    Solder(RightUp) -> "L"
    Solder(LeftDown) -> "7"
    Solder(LeftUp) -> "J"
    Solder(Vertical) -> "|"
    Solder(Horizontal) -> "-"
    Obstruction -> "#"
    Undecided(_) -> "."
  }
}

type Motherboard = grid.Grid(grid.Cell(Content))

fn print_map(map: Motherboard) {
  io.println(grid.to_string(map, fn(c){ content_to_str(c.value) }))
}

fn content_from_str(input: String) {
  case input {
    "F" -> Solder(RightDown)
    "L" -> Solder(RightUp)
    "7" -> Solder(LeftDown)
    "J" -> Solder(LeftUp)
    "|" -> Solder(Vertical)
    "-" -> Solder(Horizontal)
    "#" -> Obstruction
    "." -> Undecided([RightDown, RightUp, Vertical, Horizontal, LeftUp, LeftDown])
    _ -> panic as { "Unhandled: " <> input }
  }
}

fn has_down_edge(it: Connection) {
  case it {
    RightDown | LeftDown | Vertical -> True
    _ -> False
  }
}

fn has_up_edge(it: Connection) {
  case it {
    RightUp | LeftUp | Vertical -> True
    _ -> False
  }
}

fn has_left_edge(it: Connection) {
  case it {
    LeftDown | LeftUp | Horizontal -> True
    _ -> False
  }
}

fn has_right_edge(it: Connection) {
  case it {
    RightDown | RightUp | Horizontal -> True
    _ -> False
  }
}

fn connects(it: Result(Content, Nil), check: fn(Connection) -> Bool) {
  case it {
    Ok(Obstruction) -> False
    Ok(Solder(connection)) -> check(connection)
    Ok(Undecided(options)) -> list.any(options, check)
    Error(_) -> False
  }
}

fn not_connects(it: Result(Content, Nil), check: fn(Connection) -> Bool) {
  case it {
    Ok(Obstruction) -> True
    Ok(Solder(connection)) -> !check(connection)
    Ok(Undecided(options)) -> list.any(options, util.not(check))
    Error(_) -> True
  }
}

fn valid_content(it: Content, check: fn(Connection) -> Bool) {
  case connects(Ok(it), check) {
    True -> Ok(it)
    False -> Error(Nil)
  }
}

fn try_solder(values: List(Connection), desired: Connection) {
  case list.contains(values, desired) {
    True -> Ok(Solder(desired))
    False -> Error(Nil)
  }
}

fn valid_connection(
  a: Connection
  , up: Result(Content, Nil)
  , right: Result(Content, Nil)
  , down: Result(Content, Nil)
  , left: Result(Content, Nil)
) {
  case a {
    RightDown ->
      not_connects(up, has_down_edge)
      && connects(right, has_left_edge)
      && connects(down, has_up_edge)
      && not_connects(left, has_right_edge)

    RightUp ->
      connects(up, has_down_edge)
        && connects(right, has_left_edge)
        && not_connects(down, has_up_edge)
        && not_connects(left, has_right_edge)

    Vertical ->
      connects(up, has_down_edge)
        && not_connects(right, has_left_edge)
        && connects(down, has_up_edge)
        && not_connects(left, has_right_edge)

    Horizontal ->
      not_connects(up, has_down_edge)
        && connects(right, has_left_edge)
        && not_connects(down, has_up_edge)
        && connects(left, has_right_edge)

    LeftUp ->
      connects(up, has_down_edge)
        && not_connects(right, has_left_edge)
        && not_connects(down, has_up_edge)
        && connects(left, has_right_edge)

    LeftDown ->
      not_connects(up, has_down_edge)
        && not_connects(right, has_left_edge)
        && connects(down, has_up_edge)
        && connects(left, has_right_edge)
  }
}

fn try_resolve(map: Motherboard, cell: grid.Cell(Content)) {
  let assert Undecided(values) = cell.value

  let up = grid.get(map, cell.row - 1, cell.col)
    |> result.map(fn(cell){ cell.value })
    |> result.try(valid_content(_, has_down_edge))

  let right = grid.get(map, cell.row, cell.col + 1)
    |> result.map(fn(cell){ cell.value })
    |> result.try(valid_content(_, has_left_edge))

  let down = grid.get(map, cell.row + 1, cell.col)
    |> result.map(fn(cell){ cell.value })
    |> result.try(valid_content(_, has_up_edge))

  let left = grid.get(map, cell.row, cell.col - 1)
    |> result.map(fn(cell){ cell.value })
    |> result.try(valid_content(_, has_right_edge))

  // case cell {
  //   grid.Cell(5, 1, _) -> {
  //     io.println(string.inspect(cell) <>
  //     "\nU: " <> string.inspect(up) <>
  //     "\nR: " <> string.inspect(right) <>
  //     "\nD: " <> string.inspect(down) <>
  //     "\nL: " <> string.inspect(left))
  //   }
  //   _ -> Nil
  // }

  let maybe_result = case up, right, down, left {
    // Corners
    Error(_), Ok(_), Ok(_), Error(_) -> try_solder(values, RightDown)
    Ok(_), Ok(_), Error(_), Error(_) -> try_solder(values, RightUp)
    Error(_), Error(_), Ok(_), Ok(_) -> try_solder(values, LeftDown)
    Ok(_), Error(_), Error(_), Ok(_) -> try_solder(values, LeftUp)
    // Vertical/Horizontal
    Ok(_), Error(_), Ok(_), Error(_) -> try_solder(values, Vertical)
    Error(_), Ok(_), Error(_), Ok(_) -> try_solder(values, Horizontal)
    // Otherwise, filter to possible cases
    _, _, _, _ -> {
      let filtered = list.filter(values, fn(it) { valid_connection(it, up, right, down, left) })
      case filtered {
        [single] -> Ok(Solder(single))

        [] -> panic as {
          echo "Oh no! None Left!"


          string.inspect(cell) <>
          "\nU: " <> string.inspect(up) <>
          "\nR: " <> string.inspect(right) <>
          "\nD: " <> string.inspect(down) <>
          "\nL: " <> string.inspect(left)
        }

        many if filtered != values -> Ok(Undecided(many))

        _ -> Error(Nil)
      }
    }
  }

  result.map(maybe_result, fn(it) { grid.Cell(..cell, value: it) })
}

fn resolve_grid(map: Motherboard, undecided: List(grid.Cell(Content))) {
  let #(changed, unresolved, new_map) = undecided
    |> list.fold(#(False, [], map), fn(acc, to_resolve) {
      let #(changed, unresolved, last_map) = acc

      case try_resolve(last_map, to_resolve) {
        Ok(new_cell) -> {
          let new_map = grid.set_cell(last_map, new_cell)
          // echo new_cell
          // print_map(new_map)
          let new_undecided = case new_cell.value {
            Undecided(_) -> list.append(unresolved, [new_cell])
            _ -> unresolved
          }
          #(True, new_undecided, new_map)
        }

        Error(_) -> {
          #(changed, list.append(unresolved, [to_resolve]), last_map)
        }
      }
    })

  case changed, list.is_empty(unresolved) {
    // Nothing left
    _, True -> #(new_map, unresolved)
    // Nothing changed
    False, _ -> #(new_map, unresolved)
    // More work
    True, False -> resolve_grid(new_map, unresolved)
  }
}

fn score(map: Motherboard) {
  grid.to_list(map)
    |> list.map(fn(cell) {
      let base = case cell.value {
        // | takes 2 microseconds to print.
        Solder(Vertical) -> 2
        // - takes 3 microseconds to print.
        Solder(Horizontal) -> 3
        // J takes 13 microseconds to print.
        Solder(LeftUp) -> 13
        // 7 takes 7 microseconds to print.
        Solder(LeftDown) -> 7
        // F takes 5 microseconds to print.
        Solder(RightDown) -> 5
        // L takes 11 microseconds to print.
        Solder(RightUp) -> 11
        _ -> 0
      }
      let factor = 1 + { cell.row } + { cell.col * 1000 }

      base * factor
    })
    |> int.sum
}

pub fn impl(input: String) {
  let map = input
    |> util.to_lines
    |> list.map(string.split(_, on: ""))
    |> grid.make_grid
    |> grid.map_cells(content_from_str)

  let undecided = grid.to_list(map)
    |> list.filter(fn(it) {
      case it.value {
        Undecided(_) -> True
        _ -> False
      }
    })

  print_map(map)
  let #(resolved, _) = resolve_grid(map, undecided)
  echo "Resolved"
  print_map(resolved)

  score(resolved)
}

pub fn main() {
  echo "Sample 0: 290521, 662985"
  echo lvl_1(util.load("input/9_sample_0.txt"))
  // F-7#F7
  // L7|FJ|
  // FJLJFJ
  // L7F7L7
  // FJ|L7|
  // L-J#LJ

  echo "Sample 1: 1853455, 2663193"
  echo lvl_1(util.load("input/9_sample_1.txt"))

  // F7F-7F7F-7
  // |||FJ||L7|
  // ||||FJL-J|
  // |LJLJF---J
  // L--7#L---7
  // F--JF-7F7|
  // |F7#L7||||
  // |||F7|LJLJ
  // |||||L---7
  // LJLJL----J

  echo "Main"
  echo lvl_1(util.load("input/9.txt"))
}

fn lvl_1(input: String) {
  // Todo for part 2, need to make 1 fully connected board. This can probably be done by recursive backtracking. Every empty cell is a super-position of options, we pick one and recurse and on fail we rewind
  echo "Part 1 & 2: " <> string.inspect(impl(input))

  Nil
}
