module Heap = Pqueue.MakeMax (struct
  type t = int * int (* (signed count, element) *)

  let compare = compare
end)

(** [k_freq ~sign_fun nums k] returns the [k] elements of [nums] that rank
    highest by [sign_fun count]. Pass [Fun.id] for the most frequent elements or
    [Int.neg] for the least frequent. Ties go to the larger element. Returns
    fewer than [k] elements if [nums] has fewer distinct values. *)
let k_freq ~(sign_fun : int -> int) (nums : int list) (k : int) : int list =
  let freq_tbl = Hashtbl.create 256 in
  List.iter
    (fun x ->
      let n = Option.value ~default:0 (Hashtbl.find_opt freq_tbl x) in
      Hashtbl.replace freq_tbl x (n + 1))
    nums;

  let freq_heap =
    Heap.of_iter
      (fun add_fun tbl -> Hashtbl.iter (fun x n -> add_fun (sign_fun n, x)) tbl)
      freq_tbl
  in

  let rec take_top n =
    if n = 0 then []
    else
      match Heap.pop_max freq_heap with
      | Some (_, x) -> x :: take_top (n - 1)
      | None -> []
  in
  take_top k

let part1 (lines : string list) : string =
  let nums = List.map int_of_string lines in
  let three_most_freq = k_freq ~sign_fun:Fun.id nums 3 in
  List.fold_left ( * ) 1 three_most_freq |> string_of_int

let part2 (lines : string list) : string =
  let nums = List.map int_of_string lines in
  let three_least_freq = k_freq ~sign_fun:Int.neg nums 3 in
  List.fold_left ( * ) 1 three_least_freq |> string_of_int

let%expect_test "part 1 example" =
  print_endline (part1 (Util.example_lines 1));
  [%expect {| 186276 |}]

let%expect_test "part 2 example" =
  print_endline (part2 (Util.example_lines 1));
  [%expect {| 193050 |}]
