let tree = '#'

(** [is_square grid size r c offset] is whether all four corners of a square
    contain a tree. The square is inscribed in the [size]-wide box whose
    top-left corner is ([r], [c]), with each corner [offset] cells along a side
    of the box. [offset = 0] is the box itself and larger offsets rotate it
    counterclockwise. *)
let is_square (grid : char array array) size r c offset : bool =
  grid.(r + offset).(c) = tree
  && grid.(r).(c + size - offset) = tree
  && grid.(r + size).(c + offset) = tree
  && grid.(r + size - offset).(c + size) = tree

(** [num_squares grid] counts the squares in [grid] whose four corners are all
    trees. Only aligned squares count unless [rotate = true], in which case
    rotated squares are considered as well. *)
let num_squares ?(rotate : bool = false) (grid : char array array) : int =
  let rows = Array.length grid and cols = Array.length grid.(0) in
  let count = ref 0 in
  for size = 1 to min rows cols - 1 do
    let max_offset = if rotate then size - 1 else 0 in
    for r = 0 to rows - size - 1 do
      for c = 0 to cols - size - 1 do
        for offset = 0 to max_offset do
          if is_square grid size r c offset then incr count
        done
      done
    done
  done;
  !count

let part1 (lines : string list) : string =
  lines |> Util.char_grid |> num_squares |> string_of_int

let part2 (lines : string list) : string =
  lines |> Util.char_grid |> num_squares ~rotate:true |> string_of_int

(* example tests *)
let%test "part 1 example 1" = Util.check_example 3 part1 "1"
let%test "part 1 example 2" = Util.check_example ~n:2 3 part1 "5"
let%test "part 1 example 3" = Util.check_example ~n:3 3 part1 "30"
let%test "part 2 example 1" = Util.check_example 3 part2 "5"
let%test "part 2 example 2" = Util.check_example ~n:2 3 part2 "6"
let%test "part 2 example 3" = Util.check_example ~n:3 3 part2 "50"
let%test "part 2 example 4" = Util.check_example ~n:4 3 part2 "196"
