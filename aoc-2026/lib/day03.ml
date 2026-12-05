let tree = '#'

(** [is_tree_square grid size r c] is whether the four corners of the square in
    [grid] whose top-left corner is ([r], [c]) and whose side length is [size]
    all contain a tree. The corners must be in bounds. *)
let is_tree_square (grid : char array array) size r c : bool =
  grid.(r).(c) = tree
  && grid.(r).(c + size) = tree
  && grid.(r + size).(c) = tree
  && grid.(r + size).(c + size) = tree

(** [num_tree_squares grid] counts the squares in [grid] of every possible size
    whose four corners are all trees. *)
let num_tree_squares (grid : char array array) : int =
  let count = ref 0 in
  for size = 1 to Array.length grid do
    for row = 0 to Array.length grid - size - 1 do
      for col = 0 to Array.length grid.(0) - size - 1 do
        if is_tree_square grid size row col then incr count
      done
    done
  done;
  !count

let part1 (lines : string list) : string =
  lines |> Util.char_grid |> num_tree_squares |> string_of_int

let part2 (_lines : string list) : string = "not implemented"

(* example tests *)
let%test "part 1 example 1" = Util.check_example 3 part1 "1"
let%test "part 1 example 2" = Util.check_example ~n:2 3 part1 "5"
let%test "part 1 example 3" = Util.check_example ~n:3 3 part1 "30"
let%test "part 2 example" = Util.check_example 3 part2 "not implemented"
