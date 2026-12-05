let strip_cr s =
  let n = String.length s in
  if n > 0 && s.[n - 1] = '\r' then String.sub s 0 (n - 1) else s

(* A final newline would otherwise yield a trailing "" that every solver has to
   filter out. Interior blank lines are kept: puzzles use them to separate
   sections. *)
let lines_of_string s =
  let lines = String.split_on_char '\n' s in
  let lines =
    match List.rev lines with "" :: rest -> List.rev rest | _ -> lines
  in
  List.map strip_cr lines

let read_lines path =
  lines_of_string (In_channel.with_open_bin path In_channel.input_all)

(** [char_grid lines] is [lines] as a grid, indexed [grid.(row).(col)]. *)
let char_grid (lines : string list) : char array array =
  let row line = Array.init (String.length line) (String.get line) in
  lines |> List.map row |> Array.of_list

let input_path ~day = function
  | Some path -> path
  | None -> Printf.sprintf "inputs/day%02d.txt" day

(* Relative to the directory dune runs inline tests from (_build/.../lib), so
   this only resolves inside tests, never from the CLI. Example files reach the
   test sandbox through the deps in lib/dune. *)
let example_path ?(n = 1) day =
  Printf.sprintf "../inputs/day%02d_ex%s.txt" day
    (if n = 1 then "" else string_of_int n)

(* A missing file counts as a pass because inputs/ isn't committed, so a fresh
   clone has no examples. *)
let check_file path solve expected =
  if not (Sys.file_exists path) then (
    prerr_endline ("skipped: " ^ path ^ " not found");
    true)
  else
    let actual = solve (read_lines path) in
    if actual <> expected then
      prerr_endline ("expected " ^ expected ^ ", got " ^ actual);
    actual = expected

let check_example ?n day solve expected =
  check_file (example_path ?n day) solve expected

let show_lines lines =
  print_endline
    ("[" ^ String.concat "; " (List.map (Printf.sprintf "%S") lines) ^ "]")

let%expect_test "lines_of_string" =
  show_lines (lines_of_string "a\nb\n");
  [%expect {| ["a"; "b"] |}];
  show_lines (lines_of_string "a\r\nb\r\n");
  [%expect {| ["a"; "b"] |}];
  show_lines (lines_of_string "a\nb");
  [%expect {| ["a"; "b"] |}];
  show_lines (lines_of_string "a\n\nb\n");
  [%expect {| ["a"; ""; "b"] |}];
  show_lines (lines_of_string "");
  [%expect {| [] |}]

let%expect_test "char_grid" =
  let grid = char_grid [ "#.."; ".#." ] in
  Printf.printf "%d rows, %d cols, %c %c\n" (Array.length grid)
    (Array.length grid.(0))
    grid.(0).(0)
    grid.(1).(0);
  [%expect {| 2 rows, 3 cols, # . |}]

let%expect_test "read_lines reads a file" =
  let path = Filename.temp_file "aoc" ".txt" in
  Out_channel.with_open_bin path (fun oc ->
      Out_channel.output_string oc "x\r\ny\n");
  let lines = read_lines path in
  Sys.remove path;
  show_lines lines;
  [%expect {| ["x"; "y"] |}]

let%expect_test "input_path" =
  print_endline (input_path ~day:3 None);
  [%expect {| inputs/day03.txt |}];
  print_endline (input_path ~day:3 (Some "x.txt"));
  [%expect {| x.txt |}]

let%expect_test "example_path" =
  print_endline (example_path 1);
  [%expect {| ../inputs/day01_ex.txt |}];
  print_endline (example_path ~n:2 12);
  [%expect {| ../inputs/day12_ex2.txt |}];
  print_endline (example_path ~n:1 3);
  [%expect {| ../inputs/day03_ex.txt |}]

let%expect_test "check_file" =
  let path = Filename.temp_file "aoc" ".txt" in
  Out_channel.with_open_bin path (fun oc ->
      Out_channel.output_string oc "a\nb\n");
  let count lines = string_of_int (List.length lines) in
  Printf.printf "%b\n" (check_file path count "2");
  [%expect {| true |}];
  Printf.printf "%b\n" (check_file path count "3");
  [%expect {|
    expected 3, got 2
    false
    |}];
  Sys.remove path;
  Printf.printf "%b\n" (check_file "missing.txt" count "2");
  [%expect {|
    skipped: missing.txt not found
    true
    |}]
