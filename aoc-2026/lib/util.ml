let strip_cr s =
  let n = String.length s in
  if n > 0 && s.[n - 1] = '\r' then String.sub s 0 (n - 1) else s

(* A final newline would otherwise yield a trailing "" that every solver
   has to filter out. Interior blank lines are kept: puzzles use them to
   separate sections. *)
let lines_of_string s =
  let lines = String.split_on_char '\n' s in
  let lines =
    match List.rev lines with "" :: rest -> List.rev rest | _ -> lines
  in
  List.map strip_cr lines

let read_lines path =
  lines_of_string (In_channel.with_open_bin path In_channel.input_all)

let input_path ~day = function
  | Some path -> path
  | None -> Printf.sprintf "inputs/day%02d.txt" day

(* Relative to the directory dune runs inline tests from (_build/.../lib),
   so these only resolve inside expect tests, never from the CLI. That is
   also why a day must read its example inside the test body: a top-level
   binding would run at library init on every CLI invocation and fail.
   Example files reach the test sandbox through the deps in lib/dune. *)
let example_path ?(n = 1) day =
  Printf.sprintf "../inputs/day%02d_ex%s.txt" day
    (if n = 1 then "" else string_of_int n)

let example_lines ?n day = read_lines (example_path ?n day)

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

let%expect_test "example_lines names the missing file" =
  (match example_lines 99 with
  | _ -> print_endline "unexpectedly read a file"
  | exception Sys_error msg -> print_endline msg);
  [%expect {| ../inputs/day99_ex.txt: No such file or directory |}]
