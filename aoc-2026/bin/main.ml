let usage = "usage: aoc -day N -part P [-input PATH]"

let fail code msg =
  prerr_endline msg;
  exit code

let () =
  let day = ref 0 and part = ref 0 and input = ref None in
  Arg.parse
    [
      ("-day", Arg.Set_int day, "N day number (1-12)");
      ("-part", Arg.Set_int part, "P part number (1 or 2)");
      ( "-input",
        Arg.String (fun path -> input := Some path),
        "PATH input file (default inputs/dayNN.txt)" );
    ]
    (fun arg -> raise (Arg.Bad ("unexpected argument " ^ arg)))
    usage;
  let day = !day and part = !part in
  if day < 1 || day > 12 then fail 2 (Printf.sprintf "invalid day: %d" day);
  if part <> 1 && part <> 2 then fail 2 (Printf.sprintf "invalid part: %d" part);
  match Aoc.Solutions.lookup ~day ~part with
  | None ->
      fail 1 (Printf.sprintf "no solver registered for day %d part %d" day part)
  | Some solve -> (
      match Aoc.Util.read_lines (Aoc.Util.input_path ~day !input) with
      | exception Sys_error msg -> fail 1 ("failed to load input: " ^ msg)
      | lines -> print_endline (solve lines))
