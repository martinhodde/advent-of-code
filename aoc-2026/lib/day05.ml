module IntSet = Set.Make (Int)

(** A microwave button, with its operand if it has one. *)
type button =
  | App of int (* Append *)
  | Mul of int (* Multiply *)
  | Div of int (* Divide *)
  | Repl of char * char (* Replace *)
  | Oct (* Octal representation *)
  | Bksp (* Backspace *)

(** [button_of_string str] parses one bracketed button, such as ["[*11]"],
    ["[1->8]"] or ["[oct]"]. *)
let button_of_string (str : string) : button =
  (* strip brackets and extract potential operand *)
  let str = String.sub str 1 (String.length str - 2) in
  let operand () = int_of_string (String.sub str 1 (String.length str - 1)) in
  match str with
  | "oct" -> Oct
  | "bksp" -> Bksp
  | _ when str.[0] = '*' -> Mul (operand ())
  | _ when str.[0] = '/' -> Div (operand ())
  | _ when String.contains str '>' ->
      Scanf.sscanf str "%c->%c" (fun a b -> Repl (a, b))
  | _ -> App (int_of_string str)

(** [press value button] is the displayed value after pressing [button] while
    the screen shows [value]. *)
let press (value : int) (button : button) : int =
  match button with
  | App digit -> (value * 10) + digit
  | Mul digit -> value * digit
  | Div digit -> value / digit
  | Repl (d1, d2) ->
      value |> string_of_int
      |> String.map (fun d -> if d = d1 then d2 else d)
      |> int_of_string
  | Oct -> value |> Printf.sprintf "%o" |> int_of_string
  | Bksp -> value / 10

(** [nums_reachable_in_presses presses start buttons] is every value that can be
    displayed after 1 to [max_presses] presses of [buttons], starting from
    [start]. *)
let nums_reachable_in_presses (max_presses : int) (start : int)
    (buttons : button list) : IntSet.t =
  (* BFS bounded by the max number of button presses allowed *)
  let rec search presses_left frontier reached =
    match presses_left with
    | 0 -> reached
    | _ ->
        let next_frontier =
          frontier
          |> List.concat_map (fun x -> List.map (press x) buttons)
          |> List.sort_uniq Int.compare
        in
        let next_reached =
          next_frontier |> IntSet.of_list |> IntSet.union reached
        in
        search (presses_left - 1) next_frontier next_reached
  in
  search max_presses [ start ] IntSet.empty

(** [nums_reachable_in_digits max_digits start buttons] is every value of at
    most [max_digits] digits that can be displayed by pressing any of the
    [buttons] any number of times, starting from [start]. *)
let nums_reachable_in_digits (max_digits : int) (start : int)
    (buttons : button list) : IntSet.t =
  let limit = Seq.repeat 10 |> Seq.take max_digits |> Seq.fold_left ( * ) 1 in
  let rec search frontier reached =
    match frontier with
    | [] -> reached
    | _ ->
        let next_frontier =
          frontier
          |> List.concat_map (fun x -> List.map (press x) buttons)
          |> List.filter (fun x -> x < limit && not (IntSet.mem x reached))
          |> List.sort_uniq Int.compare
        in
        let next_reached =
          next_frontier |> IntSet.of_list |> IntSet.union reached
        in
        search next_frontier next_reached
  in
  search [ start ] IntSet.empty

let part1 (lines : string list) : string =
  let max_presses = 3 in
  let start = 0 in
  let buttons =
    lines |> List.hd |> String.split_on_char ' ' |> List.map button_of_string
  in
  nums_reachable_in_presses max_presses start buttons
  |> IntSet.to_seq |> Seq.fold_left ( + ) 0 |> string_of_int

let part2 (lines : string list) : string =
  let max_digits = 4 in
  let start = 0 in
  let buttons =
    lines |> List.hd |> String.split_on_char ' ' |> List.map button_of_string
  in
  nums_reachable_in_digits max_digits start buttons
  |> IntSet.to_seq |> Seq.fold_left ( + ) 0 |> string_of_int

(* example tests *)
let%test "part 1 example" = Util.check_example 5 part1 "4268"
let%test "part 2 example" = Util.check_example 5 part2 "35332647"
