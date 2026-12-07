let num_distinct_colors (barcode : char list) : int =
  barcode
  |> List.filter (fun x -> x <> '?')
  |> List.sort_uniq Char.compare
  |> List.length

let color_to_idxs (barcode : char list) n : (char, int list) Hashtbl.t =
  let color_idxs = Hashtbl.create 8 in
  barcode
  |> List.iteri (fun i x ->
      if x <> '?' then
        let idxs = Option.value ~default:[] (Hashtbl.find_opt color_idxs x) in
        Hashtbl.replace color_idxs x ((i mod n) :: idxs));
  color_idxs

let is_non_overlapping_idxs (color_idxs : (char, int list) Hashtbl.t) : bool =
  let per_color_distinct_idxs =
    color_idxs |> Hashtbl.to_seq_values
    |> Seq.map (List.sort_uniq Int.compare)
    |> List.of_seq
  in
  let total_num_idxs =
    per_color_distinct_idxs |> List.map List.length |> List.fold_left ( + ) 0
  in
  let distinct_num_idxs =
    per_color_distinct_idxs |> List.concat |> List.sort_uniq Int.compare
  in
  total_num_idxs = List.length distinct_num_idxs

let min_instructions (barcode : char list) : int =
  let rec num_instr n =
    if is_non_overlapping_idxs (color_to_idxs barcode n) then n
    else num_instr (n + 1)
  in
  num_instr (max 1 (num_distinct_colors barcode))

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
