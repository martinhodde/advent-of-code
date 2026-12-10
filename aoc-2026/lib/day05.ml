(** A microwave button, with its operand if it has one *)
type button =
  | App of int (* Append *)
  | Mul of int (* Multiply *)
  | Div of int (* Divide *)
  | Repl of char * char (* Replace *)
  | Oct (* Octal representation *)
  | Bksp (* Backspace *)

(** [button_of_string str] parses one bracketed button, such as ["[*9]"],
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

module IntSet = Set.Make (Int)

(** How far [nums_reachable] searches *)
type limit =
  | Presses of int (* at most this many presses *)
  | Digits of int (* values with at most this many digits *)

(** [nums_reachable limit start buttons] is every value that can be displayed by
    pressing [buttons], starting from [start], within [limit]. With [Digits],
    every value along the way must fit as well. *)
let nums_reachable (limit : limit) (start : int) (buttons : button list) :
    IntSet.t =
  let max_presses, max_value =
    match limit with
    | Presses n -> (n, max_int)
    | Digits d -> (max_int, Seq.repeat 10 |> Seq.take d |> Seq.fold_left ( * ) 1)
  in
  let rec search presses frontier reached =
    if presses = max_presses || List.is_empty frontier then reached
    else
      let next_frontier =
        frontier
        |> List.concat_map (fun x -> List.map (press x) buttons)
        |> List.filter (fun x -> x < max_value && not (IntSet.mem x reached))
        |> List.sort_uniq Int.compare
      in
      let next_reached =
        next_frontier |> IntSet.of_list |> IntSet.union reached
      in
      search (presses + 1) next_frontier next_reached
  in
  search 0 [ start ] IntSet.empty

let solve (limit : limit) (lines : string list) : string =
  let start = 0 in
  let buttons =
    lines |> List.hd |> String.split_on_char ' ' |> List.map button_of_string
  in
  nums_reachable limit start buttons
  |> IntSet.to_seq |> Seq.fold_left ( + ) 0 |> string_of_int

let part1 (lines : string list) : string = solve (Presses 3) lines
let part2 (lines : string list) : string = solve (Digits 4) lines

(* example tests *)
let%test "part 1 example" = Util.check_example 5 part1 "4268"
let%test "part 2 example" = Util.check_example 5 part2 "35332647"
