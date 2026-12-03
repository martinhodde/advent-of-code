module MaxHeap = Pqueue.MakeMax (struct
  type t = int * int

  let compare = compare
end)

(** [k_most_freq nums k] returns the [k] most frequent elements of [nums], most
    frequent first. Ties are broken by comparing the elements themselves.
    Returns fewer than [k] elements if [nums] has fewer distinct values. *)
let k_most_freq (nums : int list) (k : int) : int list =
  let freq_tbl = Hashtbl.create 256 in
  List.iter
    (fun x ->
      let n = Option.value ~default:0 (Hashtbl.find_opt freq_tbl x) in
      Hashtbl.replace freq_tbl x (n + 1))
    nums;

  let freq_heap =
    MaxHeap.of_iter
      (fun f tbl -> Hashtbl.iter (fun a b -> f (b, a)) tbl)
      freq_tbl
  in

  let rec take n =
    if n = 0 then []
    else
      match MaxHeap.pop_max freq_heap with
      | Some (_, x) -> x :: take (n - 1)
      | None -> []
  in
  take k

let part1 (lines : string list) : string =
  let nums = List.map int_of_string lines in
  let three_most_freq = k_most_freq nums 3 in
  List.fold_left ( * ) 1 three_most_freq |> string_of_int

let part2 (_lines : string list) = "not implemented"

let%expect_test "part 1 example" =
  print_endline (part1 (Util.example_lines 1));
  [%expect {| 186276 |}]

let%expect_test "part 2 example" =
  print_endline (part2 (Util.example_lines 1));
  [%expect {| not implemented |}]
