type solver = string list -> string

let days : (int * (solver * solver)) list = [ (1, (Day01.part1, Day01.part2)) ]

let lookup ~day ~part =
  match (List.assoc_opt day days, part) with
  | Some (solve, _), 1 -> Some solve
  | Some (_, solve), 2 -> Some solve
  | _ -> None

let%expect_test "lookup" =
  let show day part =
    Printf.printf "day %d part %d: %b\n" day part
      (Option.is_some (lookup ~day ~part))
  in
  show 1 1;
  show 1 2;
  show 1 3;
  show 0 1;
  show 2 1;
  show 13 1;
  [%expect
    {|
    day 1 part 1: true
    day 1 part 2: true
    day 1 part 3: false
    day 0 part 1: false
    day 2 part 1: false
    day 13 part 1: false
    |}]
