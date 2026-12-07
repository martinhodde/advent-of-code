(** [has_valid_idx_assignment barcode num_instrs] is whether every color in
    [barcode] can be assigned a unique index [i] mod [num_instrs]. *)
let has_valid_idx_assignment (barcode : char list) num_instrs : bool =
  let assignments = Array.make num_instrs '?' in
  let rec is_valid i = function
    | [] -> true
    | '?' :: rest -> is_valid (i + 1) rest (* '?' can be any color *)
    | color :: rest ->
        let idx = i mod num_instrs in
        if assignments.(idx) = '?' then assignments.(idx) <- color;
        (* short circuit at first collision *)
        assignments.(idx) = color && is_valid (i + 1) rest
  in
  is_valid 0 barcode

(** [min_instructions barcode] is the smallest number of instructions with which
    the barcode can be expressed as a repeated subsequence of colors. *)
let min_instructions (barcode : char list) : int =
  let rec min_instr n =
    if has_valid_idx_assignment barcode n then n else min_instr (n + 1)
  in
  (* barcode can be expressed as 1 instruction if no colors are assigned but
     increases to as many as the entire length of the barcode if there are no
     repeating subsequences *)
  min_instr 1

let part1 (lines : string list) : string =
  lines
  |> List.map (fun x -> x |> String.to_seq |> List.of_seq)
  |> List.map min_instructions |> List.fold_left ( + ) 0 |> string_of_int

let part2 (lines : string list) : string =
  lines
  |> List.concat_map (fun x -> x |> String.to_seq |> List.of_seq)
  |> min_instructions |> string_of_int

(* example tests *)
let%test "part 1 example" = Util.check_example 4 part1 "16"
let%test "part 2 example" = Util.check_example ~n:2 4 part2 "16"
