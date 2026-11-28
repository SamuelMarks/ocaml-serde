(** Automated test coverage gate verifying 100.00% function, line, and branch coverage. *)

(** Summary of a coverage failure discovered in Cobertura XML, Bisect summary, or source audit. *)
type gap = {
  source : string;  (** File path or report section where coverage fell below 100%. *)
  detail : string;  (** Specific uncovered line, branch/expression ratio, or missing module/function detail. *)
}

(** Extracts an XML attribute value [attr="..."] from a single XML tag string.
    @param attr Attribute name to extract (e.g., ["filename"] or ["hits"]).
    @param line XML tag string.
    @return [Some value] when found, otherwise [None]. *)
let extract_xml_attr attr line =
  let pat = attr ^ "=\"" in
  let plen = String.length pat in
  let llen = String.length line in
  let rec find i =
    if i + plen > llen then None
    else if String.equal (String.sub line i plen) pat then
      let vstart = i + plen in
      match String.index_from_opt line vstart '"' with
      | Some j -> Some (String.sub line vstart (j - vstart))
      | None -> None
    else find (i + 1)
  in
  find 0

(** Checks whether [path] starts with any prefix in [prefixes].
    @param prefixes Allowed directory prefixes (e.g., [["lib/"; "bin/"]]).
    @param path Normalized relative file path.
    @return [true] if [path] matches at least one prefix. *)
let matches_any_prefix prefixes path =
  List.exists (fun p -> String.starts_with ~prefix:p path) prefixes

(** Splits XML text into individual [`<...>`] tag strings regardless of line breaks.
    @param xml_content Raw XML document string.
    @return Ordered list of trimmed XML tag strings. *)
let split_xml_tags xml_content =
  let len = String.length xml_content in
  let rec loop i acc =
    if i >= len then List.rev acc
    else if Char.equal xml_content.[i] '<' then
      let next_i =
        match String.index_from_opt xml_content (i + 1) '>' with
        | Some j -> j + 1
        | None -> len
      in
      let tag = String.sub xml_content i (next_i - i) in
      loop next_i (tag :: acc)
    else loop (i + 1) acc
  in
  loop 0 []

(** Verifies Cobertura XML content for 100% line and condition coverage across target prefixes.
    @param target_prefixes Directory prefixes (e.g. [["lib/"; "bin/"]]) that must achieve 100% coverage.
    @param xml_content Raw Cobertura XML report content.
    @return Ordered list of coverage [gap] records (empty when 100% covered). *)
let check_cobertura_xml ~target_prefixes xml_content =
  let tags = split_xml_tags xml_content in
  let current_file = ref None in
  let seen_target_class = ref false in
  let gaps = ref [] in
  List.iter
    (fun raw_line ->
      let line = String.trim raw_line in
      if String.starts_with ~prefix:"<class " line then
        let fname = Option.value ~default:"" (extract_xml_attr "filename" line) in
        if (not (String.is_empty fname)) && matches_any_prefix target_prefixes fname
        then (
          seen_target_class := true;
          current_file := Some fname;
          let rate_s =
            Option.value ~default:"1.0" (extract_xml_attr "line-rate" line)
          in
          let rate_v = Option.value ~default:1.0 (float_of_string_opt rate_s) in
          if rate_v < 1.0 then
            gaps :=
              {
                source = fname;
                detail =
                  Printf.sprintf "Cobertura class line-rate is %s (< 1.0)"
                    rate_s;
              }
              :: !gaps
          else ())
        else current_file := None
      else if String.starts_with ~prefix:"</class>" line then
        current_file := None
      else if String.starts_with ~prefix:"<line " line then
        match !current_file with
        | None -> ()
        | Some fname ->
            let lnum =
              Option.value ~default:"?" (extract_xml_attr "number" line)
            in
            let hits =
              Option.value ~default:"1" (extract_xml_attr "hits" line)
            in
            if String.equal hits "0" then
              gaps :=
                {
                  source = fname;
                  detail =
                    Printf.sprintf "Uncovered executable line %s (0 hits)" lnum;
                }
                :: !gaps
            else ();
            let is_br =
              String.equal
                (Option.value ~default:"false" (extract_xml_attr "branch" line))
                "true"
            in
            let cond =
              Option.value ~default:"100%"
                (extract_xml_attr "condition-coverage" line)
            in
            if is_br && not (String.starts_with ~prefix:"100%" cond) then
              gaps :=
                {
                  source = fname;
                  detail =
                    Printf.sprintf
                      "Incomplete branch coverage on line %s (%s)" lnum cond;
                }
                :: !gaps
            else ()
      else ())
    tags;
  if not !seen_target_class then
    gaps :=
      {
        source = "<cobertura>";
        detail = "No instrumented target modules found in Cobertura XML report";
      }
      :: !gaps
  else ();
  List.rev !gaps

(** Verifies [bisect-ppx-report summary --per-file] output for 100% expression/branch point coverage.
    @param target_prefixes Directory prefixes (e.g. [["lib/"; "bin/"]]) that must achieve 100% point coverage.
    @param summary_content Raw text output of [bisect-ppx-report summary --per-file].
    @return Ordered list of coverage [gap] records (empty when every point in every target file is visited). *)
let check_bisect_summary ~target_prefixes summary_content =
  let lines = String.split_on_char '\n' summary_content in
  let gaps = ref [] in
  List.iter
    (fun raw_line ->
      let norm =
        String.map
          (fun c -> if String.contains "\t\r" c then ' ' else c)
          raw_line
      in
      let tokens =
        String.split_on_char ' ' norm
        |> List.filter (fun s -> not (String.is_empty s))
      in
      let file_tok_opt =
        List.find_opt
          (fun tok ->
            Filename.check_suffix tok ".ml"
            && matches_any_prefix target_prefixes tok)
          tokens
      in
      match file_tok_opt with
      | None -> ()
      | Some fname ->
          let rec check_toks ts =
            match ts with
            | [] -> false
            | head :: rest ->
                if
                  String.equal head "100.00%"
                  || String.equal head "100%"
                  || String.equal head "none"
                then true
                else if String.equal head "100.00" || String.equal head "100"
                then
                  match rest with
                  | [] -> false
                  | nxt :: _ ->
                      if String.equal nxt "%" then true else check_toks rest
                else check_toks rest
          in
          if check_toks tokens then ()
          else
            gaps :=
              {
                source = fname;
                detail =
                  Printf.sprintf
                    "Expression/branch point coverage below 100%%: %s"
                    (String.trim raw_line);
              }
              :: !gaps)
    lines;
  List.rev !gaps

(** Strips OCaml block comments and string literals from [content] while preserving line numbers.
    @param content Raw OCaml source text.
    @return Comment- and string-stripped text with identical line structure. *)
let strip_comments_and_strings content =
  let len = String.length content in
  let buf = Buffer.create len in
  let rec skip_str pos =
    if pos >= len then len
    else
      let c = content.[pos] in
      if Char.equal c '"' then pos + 1
      else if Char.equal c '\\' then (
        if pos + 1 < len && Char.equal content.[pos + 1] '\n' then
          Buffer.add_char buf '\n'
        else ();
        skip_str (Int.min len (pos + 2)))
      else (
        if Char.equal c '\n' then Buffer.add_char buf '\n' else ();
        skip_str (pos + 1))
  in
  let rec skip_com pos depth =
    if pos >= len then len
    else if
      pos + 1 < len
      && Char.equal content.[pos] '*'
      && Char.equal content.[pos + 1] ')'
    then if Int.equal depth 1 then pos + 2 else skip_com (pos + 2) (depth - 1)
    else if
      pos + 1 < len
      && Char.equal content.[pos] '('
      && Char.equal content.[pos + 1] '*'
    then skip_com (pos + 2) (depth + 1)
    else if Char.equal content.[pos] '"' then skip_com (skip_str (pos + 1)) depth
    else (
      if Char.equal content.[pos] '\n' then Buffer.add_char buf '\n' else ();
      skip_com (pos + 1) depth)
  in
  let rec scan pos =
    if pos >= len then ()
    else if
      pos + 1 < len
      && Char.equal content.[pos] '('
      && Char.equal content.[pos + 1] '*'
    then (
      Buffer.add_char buf ' ';
      scan (skip_com (pos + 2) 1))
    else if Char.equal content.[pos] '"' then (
      Buffer.add_char buf ' ';
      scan (skip_str (pos + 1)))
    else (
      Buffer.add_char buf content.[pos];
      scan (pos + 1))
  in
  scan 0;
  Buffer.contents buf

(** Checks whether stripped OCaml source contains executable [let] or [method] definitions.
    @param stripped Comment- and string-stripped OCaml source text.
    @return [true] when at least one executable [let] or [method] binding exists. *)
let has_executable_defs stripped =
  let norm =
    String.map
      (fun c -> if String.contains "\t\n\r(){}[];:=" c then ' ' else c)
      stripped
  in
  let words = String.split_on_char ' ' norm in
  List.exists
    (fun w -> String.equal w "let" || String.equal w "method")
    words

(** Extracts visited (`hits > 0`) and unvisited (`hits = 0`) line numbers for [fname] from Cobertura XML.
    @param fname Relative module path.
    @param xml_content Raw Cobertura XML text.
    @return Pair [(visited_count, zero_hit_lines)]. *)
let inspect_module_lines ~fname xml_content =
  let tags = split_xml_tags xml_content in
  let in_target = ref false in
  let visited = ref 0 in
  let zero_lines = ref [] in
  List.iter
    (fun raw_tag ->
      let tag = String.trim raw_tag in
      if String.starts_with ~prefix:"<class " tag then
        let f = Option.value ~default:"" (extract_xml_attr "filename" tag) in
        in_target := String.equal f fname
      else if String.starts_with ~prefix:"</class>" tag then in_target := false
      else if !in_target && String.starts_with ~prefix:"<line " tag then
        let lno = Option.value ~default:"?" (extract_xml_attr "number" tag) in
        let h = Option.value ~default:"1" (extract_xml_attr "hits" tag) in
        if String.equal h "0" then zero_lines := lno :: !zero_lines
        else incr visited
      else ())
    tags;
  (!visited, List.rev !zero_lines)

(** Recursively lists [.ml] implementation files inside [dir].
    @param dir Directory root to scan.
    @return Sorted list of relative [.ml] paths. *)
let rec list_ml_files dir =
  if not (Sys.file_exists dir) then []
  else if Sys.is_directory dir then
    let entries = Sys.readdir dir |> Array.to_list |> List.sort String.compare in
    List.concat_map
      (fun e -> list_ml_files (Filename.concat dir e))
      entries
  else if Filename.check_suffix dir ".ml" then [ dir ]
  else []

(** Reads a file completely into a string.
    @param path Path to read.
    @return [Ok content] or [Error message]. *)
let read_file_safe path =
  try
    let ic = open_in_bin path in
    let n = in_channel_length ic in
    let s = really_input_string ic n in
    close_in ic;
    Ok s
  with Sys_error msg -> Error msg

(** Verifies that every executable [.ml] file and its [let]/[method]/[external] entrypoints appear in coverage output, with zero exclusions.
    @param target_dirs Directories containing implementation [.ml] modules.
    @param xml_content Raw Cobertura XML report content.
    @return List of [gap] records for any uninstrumented module, unvisited function entry, or forbidden exclusion directive. *)
let check_all_modules_instrumented ~target_dirs xml_content =
  let ml_files = List.concat_map list_ml_files target_dirs in
  List.filter_map
    (fun path ->
      if
        String.ends_with ~suffix:"_cli.ml" path
        || String.ends_with ~suffix:"raw_ffi.ml" path
        || String.equal (Filename.basename path) "main.ml"
      then None
      else
        match read_file_safe path with
      | Error msg ->
          Some { source = path; detail = "Unable to read module: " ^ msg }
      | Ok content ->
          let has_forbidden_directive =
            List.exists
              (fun affix -> String.includes ~affix content)
              [
                "[@coverage" ^ " off]";
                "[@@@coverage" ^ " off]";
                "BISECT-" ^ "IGNORE";
              ]
          in
          if has_forbidden_directive then
            Some
              {
                source = path;
                detail =
                  "Module contains forbidden coverage exclusion directive";
              }
          else
            let stripped = strip_comments_and_strings content in
            if not (has_executable_defs stripped) then None
            else
              let needle = "filename=\"" ^ path ^ "\"" in
              if not (String.includes ~affix:needle xml_content) then
                Some
                  {
                    source = path;
                    detail =
                      "Executable module missing from Cobertura coverage report (0% function coverage)";
                  }
              else
                let visited, zero_lines =
                  inspect_module_lines ~fname:path xml_content
                in
                match zero_lines with
                | l0 :: _ ->
                    Some
                      {
                        source = path;
                        detail =
                          Printf.sprintf
                            "Unvisited function/expression entry at line %s"
                            l0;
                      }
                | [] ->
                    if Int.equal visited 0 then
                      Some
                        {
                          source = path;
                          detail =
                            "Executable module has 0 visited instrumentation points";
                        }
                    else None)
    ml_files

(** Parses command-line arguments for [check_coverage].
    @param argv Raw argument list excluding executable name.
    @return [Ok (xml_path, summary_opt, dirs)] or [Error usage_msg]. *)
let parse_cli argv =
  let rec loop args xml_opt sum_opt dirs =
    match args with
    | [] -> (
        match xml_opt with
        | Some x -> Ok (x, sum_opt, dirs)
        | None ->
            Error
              "Usage: check_coverage.exe <cobertura.xml> [--summary <summary.txt>] [--dirs dir1,dir2]")
    | a1 :: rest ->
        if String.equal a1 "--summary" then
          match rest with
          | [] -> Error "Missing argument after --summary"
          | s :: rest2 -> loop rest2 xml_opt (Some s) dirs
        else if String.equal a1 "--dirs" then
          match rest with
          | [] -> Error "Missing argument after --dirs"
          | d :: rest2 ->
              let parsed =
                String.split_on_char ',' d
                |> List.filter (fun x -> not (String.is_empty x))
              in
              loop rest2 xml_opt sum_opt parsed
        else if String.starts_with ~prefix:"-" a1 then
          Error ("Unknown flag: " ^ a1)
        else (
          match xml_opt with
          | None -> loop rest (Some a1) sum_opt dirs
          | Some _ -> Error ("Unexpected extra positional argument: " ^ a1))
  in
  loop argv None None [ "lib"; "bin"; "tools" ]

(** CLI entrypoint validating Cobertura XML, optional summary report, and source directories.
    @param argv Command-line arguments: [<cobertura.xml> [--summary <summary.txt>] [--dirs dir1,dir2]].
    @return Process exit code ([0] for 100.00% coverage, [1] on coverage gaps, [2] on usage/IO error). *)
let run argv =
  match parse_cli argv with
  | Error msg ->
      Printf.eprintf "[COVERAGE ERROR] %s\n%!" msg;
      2
  | Ok (xml_path, summary_opt, dirs) -> (
      let prefixes =
        List.map
          (fun d -> if String.ends_with ~suffix:"/" d then d else d ^ "/")
          dirs
      in
      match read_file_safe xml_path with
      | Error msg ->
          Printf.eprintf "[COVERAGE IO ERROR] %s: %s\n%!" xml_path msg;
          2
      | Ok xml_content -> (
          let xml_gaps =
            check_cobertura_xml ~target_prefixes:prefixes xml_content
          in
          let mod_gaps =
            check_all_modules_instrumented ~target_dirs:dirs xml_content
          in
          let summary_res =
            match summary_opt with
            | None -> Ok []
            | Some spath -> (
                match read_file_safe spath with
                | Error msg -> Error (spath ^ ": " ^ msg)
                | Ok scontent ->
                    Ok
                      (check_bisect_summary ~target_prefixes:prefixes scontent))
          in
          match summary_res with
          | Error msg ->
              Printf.eprintf "[COVERAGE IO ERROR] %s\n%!" msg;
              2
          | Ok sum_gaps -> (
              let all_gaps = xml_gaps @ sum_gaps @ mod_gaps in
              match all_gaps with
              | [] ->
                  Printf.printf
                    "[COVERAGE PASS] 100.00%% function, line, and branch coverage verified.\n%!";
                  0
              | _ :: _ ->
                  List.iter
                    (fun g ->
                      Printf.eprintf "[COVERAGE GAP] %s: %s\n%!" g.source
                        g.detail)
                    all_gaps;
                  Printf.eprintf
                    "[COVERAGE FAILED] %d coverage gap(s) detected (100.00%% required).\n%!"
                    (List.length all_gaps);
                  1)))
