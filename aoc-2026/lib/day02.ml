(** [dist waypoints curr next] is the number of steps forward from [curr] to
    [next], wrapping around at the end of [waypoints]. It is a full lap if they
    are the same. Raises [Not_found] if either isn't in [waypoints]. *)
let dist (waypoints : string) (curr : char) (next : char) : int =
  let curr_pos = String.index waypoints curr
  and next_pos = String.index waypoints next in
  let delta = next_pos - curr_pos in
  if curr_pos < next_pos then delta else String.length waypoints + delta

(** [total_dist waypoints start program] is the total number of steps needed to
    visit each waypoint in [program] in order, beginning at [start]. *)
let total_dist (waypoints : string) (start : char) (program : char list) : int =
  let rec go point = function
    | [] -> 0
    | next :: rest -> dist waypoints point next + go next rest
  in
  program |> go start

(** [max_dist waypoints start program] is the total number of steps needed to
    visit every waypoint in [program], beginning at [start] and always going to
    the farthest one remaining. *)
let max_dist (waypoints : string) (start : char) (program : char list) : int =
  (* Greedily traveling to the farthest waypoint guarantees that they are
     visited in descending order of distance from [start], so sorting once is
     sufficient. *)
  let select_farthest x y =
    Int.compare (dist waypoints start y) (dist waypoints start x)
  in
  program |> List.sort select_farthest |> total_dist waypoints start

let part1 (lines : string list) : string =
  (* infinitely repeated sequence of red-orange-yellow-green-blue-violet
     waypoints, starting with red *)
  let waypoints = "roygbv" and start = 'r' and program = List.hd lines in
  program |> String.to_seq |> List.of_seq |> total_dist waypoints start
  |> string_of_int

let part2 (lines : string list) : string =
  let waypoints = "roygbv" and start = 'r' and program = List.hd lines in
  program |> String.to_seq |> List.of_seq |> max_dist waypoints start
  |> string_of_int

(* example tests *)
let%test "part 1 example" = Util.check_example 2 part1 "16"
let%test "part 2 example" = Util.check_example ~n:2 2 part2 "32"
