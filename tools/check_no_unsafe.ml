(** Strong-typing and safe-subset static auditor banning unsafe casts, partial
    unwraps, unchecked exceptions, warning/coverage suppressions, polymorphic
    handle comparisons, and forbidden push commands across OCaml sources. *)

(** Single safety or strong-typing violation discovered in an OCaml file. *)
type violation = {
  file : string;  (** Path to the offending [.ml] or [.mli] file. *)
  line : int;  (** 1-based line number where the forbidden construct starts. *)
  col : int;  (** 1-based column number where the forbidden construct starts. *)
  construct : string;  (** Identifier or directive that triggered the violation. *)
  reason : string;  (** Human-readable explanation of why the construct is banned. *)
}

(** Scanner category tag for identifiers. *)
let cat_ident = 1

(** Scanner category tag for dots ['.']. *)
let cat_dot = 2

(** Scanner category tag for operators. *)
let cat_op = 3

(** Scanner category tag for attributes [[@...]]. *)
let cat_attr = 4

(** Scanner category tag for comments [(* ... *)]. *)
let cat_comment = 5

(** Scanner category tag for string literals. *)
let cat_string = 6

(** Scanner category tag for literals and punctuation. *)
let cat_other = 7

(** Positioned scanner token. *)
type scan_tok = {
  tk_cat : int;  (** Syntactic token category code. *)
  tk_str : string;  (** Token payload text. *)
  ln : int;  (** 1-based line number. *)
  cl : int;  (** 1-based column number. *)
}

(** Checks whether character [c] can start an OCaml identifier.
    @param c Character to inspect.
    @return [true] for ASCII letters and ['_']. *)
let is_id_start c =
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || Char.equal c '_'

(** Checks whether character [c] can continue an OCaml identifier.
    @param c Character to inspect.
    @return [true] for alphanumeric characters, ['_'], and ['\'']. *)
let is_id_cont c =
  is_id_start c || (c >= '0' && c <= '9') || Char.equal c '\''

(** Checks whether [c] is an operator character.
    @param c Character to inspect.
    @return [true] if [c] belongs to OCaml's operator character class. *)
let is_op_char c = String.contains "!$%&*+-/:<=>?@^|~" c

(** Checks whether [sub] occurs in [src] at byte offset [pos].
    @param src Full input string.
    @param pos Starting byte index in [src].
    @param sub Substring to match at [pos].
    @return [true] if [sub] matches at [pos]. *)
let matches_at src pos sub =
  let slen = String.length src in
  let mlen = String.length sub in
  if pos + mlen > slen then false
  else String.equal (String.sub src pos mlen) sub

(** Skips a double-quoted string literal starting after the opening quote.
    @param src Source buffer.
    @param pos Byte offset after opening quote.
    @param line Current 1-based line.
    @param col Current 1-based column.
    @return Tuple [(next_pos, next_line, next_col)]. *)
let rec skip_string src pos line col =
  let len = String.length src in
  if pos >= len then (len, line, col)
  else
    let c = src.[pos] in
    if Char.equal c '"' then (pos + 1, line, col + 1)
    else if Char.equal c '\\' then
      let step = Int.min len (pos + 2) in
      let nl = pos + 1 < len && Char.equal src.[pos + 1] '\n' in
      skip_string src step (if nl then line + 1 else line)
        (if nl then 1 else col + (step - pos))
    else if Char.equal c '\n' then skip_string src (pos + 1) (line + 1) 1
    else skip_string src (pos + 1) line (col + 1)

(** Attempts to skip a quoted string [{delim|...|delim}] starting at ['{'].
    @param src Source buffer.
    @param pos Byte offset of ['{'].
    @param line Current 1-based line.
    @param col Current 1-based column.
    @return [Some (next_pos, next_line, next_col)] if valid quoted string, else [None]. *)
let skip_quoted_string src pos line col =
  let len = String.length src in
  let rec scan_delim p =
    if p >= len then None
    else
      let c = src.[p] in
      if Char.equal c '|' then
        Some (String.sub src (pos + 1) (p - pos - 1), p + 1)
      else if (c >= 'a' && c <= 'z') || Char.equal c '_' then
        scan_delim (p + 1)
      else None
  in
  match scan_delim (pos + 1) with
  | None -> None
  | Some (delim, body_pos) ->
      let term = "|" ^ delim ^ "}" in
      let tlen = String.length term in
      let rec seek p ln cl =
        if p >= len then Some (len, ln, cl)
        else if matches_at src p term then Some (p + tlen, ln, cl + tlen)
        else if Char.equal src.[p] '\n' then seek (p + 1) (ln + 1) 1
        else seek (p + 1) ln (cl + 1)
      in
      seek body_pos line (col + (body_pos - pos))

(** Skips a nested OCaml comment starting immediately after ["(*"].
    @param src Source buffer.
    @param pos Byte offset after ["(*"].
    @param line Current 1-based line.
    @param col Current 1-based column.
    @param depth Nesting depth (starts at [1]).
    @return Tuple [(next_pos, next_line, next_col)]. *)
let rec skip_comment src pos line col depth =
  let len = String.length src in
  if pos >= len then (len, line, col)
  else if matches_at src pos "*)" then
    if Int.equal depth 1 then (pos + 2, line, col + 2)
    else skip_comment src (pos + 2) line (col + 2) (depth - 1)
  else if matches_at src pos "(*" then
    skip_comment src (pos + 2) line (col + 2) (depth + 1)
  else if Char.equal src.[pos] '"' then
    let p2, l2, c2 = skip_string src (pos + 1) line (col + 1) in
    skip_comment src p2 l2 c2 depth
  else if Char.equal src.[pos] '{' then
    match skip_quoted_string src pos line col with
    | Some (p2, l2, c2) -> skip_comment src p2 l2 c2 depth
    | None -> skip_comment src (pos + 1) line (col + 1) depth
  else if Char.equal src.[pos] '\n' then
    skip_comment src (pos + 1) (line + 1) 1 depth
  else skip_comment src (pos + 1) line (col + 1) depth

(** Skips an attribute payload starting immediately after ["["].
    @param src Source buffer.
    @param pos Byte offset after ["["].
    @param line Current 1-based line.
    @param col Current 1-based column.
    @param depth Bracket nesting depth (starts at [1]).
    @return Tuple [(next_pos, next_line, next_col)]. *)
let rec skip_attr src pos line col depth =
  let len = String.length src in
  if pos >= len then (len, line, col)
  else
    let c = src.[pos] in
    if Char.equal c ']' then
      if Int.equal depth 1 then (pos + 1, line, col + 1)
      else skip_attr src (pos + 1) line (col + 1) (depth - 1)
    else if Char.equal c '[' then skip_attr src (pos + 1) line (col + 1) (depth + 1)
    else if Char.equal c '"' then
      let p2, l2, c2 = skip_string src (pos + 1) line (col + 1) in
      skip_attr src p2 l2 c2 depth
    else if matches_at src pos "(*" then
      let p2, l2, c2 = skip_comment src (pos + 2) line (col + 2) 1 in
      skip_attr src p2 l2 c2 depth
    else if Char.equal c '\n' then skip_attr src (pos + 1) (line + 1) 1 depth
    else skip_attr src (pos + 1) line (col + 1) depth

(** Tokenizes an OCaml source file while isolating strings and comments.
    @param src UTF-8 source text.
    @return Ordered list of [scan_tok] tokens. *)
let tokenize src =
  let len = String.length src in
  let rec loop pos line col acc =
    if pos >= len then List.rev acc
    else
      let c = src.[pos] in
      if String.contains " \t\r\012" c then loop (pos + 1) line (col + 1) acc
      else if Char.equal c '\n' then loop (pos + 1) (line + 1) 1 acc
      else if matches_at src pos "(*" then
        let p2, l2, c2 = skip_comment src (pos + 2) line (col + 2) 1 in
        let body = String.sub src (pos + 2) (Int.max 0 (p2 - pos - 4)) in
        loop p2 l2 c2
          ({ tk_cat = cat_comment; tk_str = body; ln = line; cl = col } :: acc)
      else if matches_at src pos "[@" then
        let p2, l2, c2 = skip_attr src (pos + 1) line (col + 1) 1 in
        let body = String.sub src (pos + 1) (Int.max 0 (p2 - pos - 2)) in
        loop p2 l2 c2
          ({ tk_cat = cat_attr; tk_str = body; ln = line; cl = col } :: acc)
      else if Char.equal c '"' then
        let p2, l2, c2 = skip_string src (pos + 1) line (col + 1) in
        let lit = String.sub src (pos + 1) (Int.max 0 (p2 - pos - 2)) in
        loop p2 l2 c2
          ({ tk_cat = cat_string; tk_str = lit; ln = line; cl = col } :: acc)
      else if Char.equal c '{' then
        match skip_quoted_string src pos line col with
        | Some (p2, l2, c2) ->
            let lit = String.sub src pos (p2 - pos) in
            loop p2 l2 c2
              ({ tk_cat = cat_string; tk_str = lit; ln = line; cl = col } :: acc)
        | None ->
            loop (pos + 1) line (col + 1)
              ({ tk_cat = cat_op; tk_str = "{"; ln = line; cl = col } :: acc)
      else if Char.equal c '\'' then
        if
          pos + 2 < len
          && (not (Char.equal src.[pos + 1] '\\'))
          && Char.equal src.[pos + 2] '\''
        then
          loop (pos + 3) line (col + 3)
            ({ tk_cat = cat_other; tk_str = ""; ln = line; cl = col } :: acc)
        else if pos + 2 < len && Char.equal src.[pos + 1] '\\' then
          let p2 =
            match String.index_from_opt src (pos + 3) '\'' with
            | Some q -> q + 1
            | None -> len
          in
          loop p2 line (col + (p2 - pos))
            ({ tk_cat = cat_other; tk_str = ""; ln = line; cl = col } :: acc)
        else
          let rec end_tv p =
            if p < len && is_id_cont src.[p] then end_tv (p + 1) else p
          in
          let p2 = Int.max (pos + 1) (end_tv (pos + 1)) in
          loop p2 line (col + (p2 - pos))
            ({ tk_cat = cat_other; tk_str = ""; ln = line; cl = col } :: acc)
      else if is_id_start c then
        let rec end_id p =
          if p < len && is_id_cont src.[p] then end_id (p + 1) else p
        in
        let p2 = end_id (pos + 1) in
        let id = String.sub src pos (p2 - pos) in
        loop p2 line (col + (p2 - pos))
          ({ tk_cat = cat_ident; tk_str = id; ln = line; cl = col } :: acc)
      else if Char.equal c '.' then
        loop (pos + 1) line (col + 1)
          ({ tk_cat = cat_dot; tk_str = "."; ln = line; cl = col } :: acc)
      else if is_op_char c then
        let rec end_op p =
          if p < len && is_op_char src.[p] then end_op (p + 1) else p
        in
        let p2 = end_op (pos + 1) in
        let op = String.sub src pos (p2 - pos) in
        loop p2 line (col + (p2 - pos))
          ({ tk_cat = cat_op; tk_str = op; ln = line; cl = col } :: acc)
      else
        loop (pos + 1) line (col + 1)
          ({ tk_cat = cat_other; tk_str = ""; ln = line; cl = col } :: acc)
  in
  loop 0 1 1 []

(** Checks whether a file path is an executable entrypoint allowed to call [Stdlib.exit].
    @param path File path to classify.
    @return [true] for [bin/main.ml], [tools/*_cli.ml], and [test/test_*.ml]. *)
let is_default_exit_allowed path =
  let base = Filename.basename path in
  String.equal base "main.ml"
  || String.ends_with ~suffix:"_cli.ml" base
  || String.starts_with ~prefix:"test_" base

(** Checks whether [lit] contains a forbidden git-push shell command.
    @param lit String literal text.
    @return [true] if [lit] contains ["git" ^ " push"]. *)
let has_git_push lit =
  let needle = "git" ^ " " ^ "push" in
  String.includes ~affix:needle (String.lowercase_ascii lit)

(** Checks whether [tok] is an operator matching [expected].
    @param expected Operator spelling.
    @param tok Scanner token.
    @return [true] when [tok] is an operator equal to [expected]. *)
let is_op expected tok =
  Int.equal tok.tk_cat cat_op && String.equal tok.tk_str expected

(** Classifies a qualified [Mod.member] call as a banned construct if applicable.
    @param exit_ok Whether [Stdlib.exit] is permitted.
    @param prev_mod Enclosing parent module name before [mod_name], or [""] if root.
    @param mod_name Qualifying module identifier.
    @param member Member identifier.
    @return [Some (construct, reason)] when banned, else [None]. *)
let check_qualified ~exit_ok ~prev_mod mod_name member =
  if
    String.equal mod_name "Obj"
    && (String.equal prev_mod "" || String.equal prev_mod "Stdlib")
  then
    Some ("Obj." ^ member, "Unsafe Obj module operations violate strong typing")
  else if String.equal mod_name "Option" && String.equal member "get" then
    Some ("Option.get", "Partial Option.get unwrap is forbidden")
  else if
    String.equal mod_name "Result"
    && (String.equal member "get_ok" || String.equal member "get_error")
  then Some ("Result." ^ member, "Partial Result unwrap is forbidden")
  else if
    String.equal mod_name "List"
    && (String.equal member "hd" || String.equal member "tl")
  then Some ("List." ^ member, "Partial List." ^ member ^ " is forbidden")
  else if String.starts_with ~prefix:"unsafe_" member then
    Some
      ( mod_name ^ "." ^ member,
        "Unsafe bounds-unchecked operations are forbidden" )
  else if
    String.equal mod_name "Stdlib"
    && (String.equal member "failwith" || String.equal member "invalid_arg")
  then Some ("Stdlib." ^ member, "Unchecked exception throw is forbidden")
  else if String.equal mod_name "Stdlib" && String.equal member "compare" then
    Some
      ( "Stdlib.compare",
        "Polymorphic Stdlib.compare is forbidden; use typed T.compare" )
  else if
    String.equal mod_name "Stdlib" && String.equal member "exit" && not exit_ok
  then Some ("Stdlib.exit", "Stdlib.exit is forbidden outside CLI entrypoints")
  else None

(** Checks whether token stream [rest] following an unqualified identifier indicates a declaration (`val x :` or `let x ... =`).
    @param rest Remaining tokens after the identifier.
    @return [true] when the identifier is being declared rather than called. *)
let is_ident_declaration rest =
  let rec has_eq xs =
    match xs with
    | [] -> false
    | x :: xr ->
        if is_op "=" x then true
        else if Int.equal x.tk_cat cat_ident then has_eq xr
        else false
  in
  match rest with
  | [] -> false
  | tn :: _ -> is_op ":" tn || has_eq rest

(** Audits a single OCaml source or interface string for banned constructs.
    @param allow_exit Whether [Stdlib.exit] / [exit] is permitted (true only for CLI entrypoints).
    @param allow_raise Whether [raise] / [raise_notrace] is permitted (false by default).
    @param file Logical file path used in diagnostics.
    @param content UTF-8 source text to inspect.
    @return Ordered list of [violation] records (empty when 100% compliant). *)
let check_source ?allow_exit ?(allow_raise = false) ~file content =
  let exit_ok = Option.value ~default:(is_default_exit_allowed file) allow_exit in
  let all_toks = tokenize content in
  let bisect_ign = "BISECT-" ^ "IGNORE" in
  let cov_off_lbl = "[@coverage" ^ " off]" in
  let directive_errs =
    List.filter_map
      (fun t ->
        if
          Int.equal t.tk_cat cat_comment
          && String.includes ~affix:bisect_ign t.tk_str
        then
          Some
            {
              file;
              line = t.ln;
              col = t.cl;
              construct = bisect_ign;
              reason = "Coverage suppression comments are forbidden";
            }
        else if
          Int.equal t.tk_cat cat_attr
          && String.includes ~affix:"coverage" t.tk_str
          && String.includes ~affix:"off" t.tk_str
        then
          Some
            {
              file;
              line = t.ln;
              col = t.cl;
              construct = cov_off_lbl;
              reason = "Coverage exclusion attributes are forbidden";
            }
        else if
          Int.equal t.tk_cat cat_attr
          && String.includes ~affix:"warning" t.tk_str
          && String.includes ~affix:"\"-" t.tk_str
        then
          Some
            {
              file;
              line = t.ln;
              col = t.cl;
              construct = "[@warning \"-...\"]";
              reason = "Compiler warning suppressions are forbidden";
            }
        else if Int.equal t.tk_cat cat_string && has_git_push t.tk_str then
          Some
            {
              file;
              line = t.ln;
              col = t.cl;
              construct = "git" ^ " push";
              reason = "Remote repository push commands are strictly prohibited";
            }
        else None)
      all_toks
  in
  let code_toks =
    List.filter
      (fun t ->
        (not (Int.equal t.tk_cat cat_comment))
        && not (Int.equal t.tk_cat cat_attr))
      all_toks
  in
  let rec scan prev_dot prev_mod last_id ts acc =
    match ts with
    | [] -> List.rev acc
    | t1 :: rest ->
        if Int.equal t1.tk_cat cat_dot then scan true last_id "" rest acc
        else if not (Int.equal t1.tk_cat cat_ident) then
          scan false "" "" rest acc
        else
          let id1 = t1.tk_str in
          let qualified_opt =
            match rest with
            | [] -> None
            | t2 :: rest2 -> (
                if Int.equal t2.tk_cat cat_dot then
                  match rest2 with
                  | [] -> None
                  | t3 :: rest3 ->
                      if Int.equal t3.tk_cat cat_ident then
                        Some (t3.tk_str, rest3)
                      else None
                else None)
          in
          match qualified_opt with
          | Some (member, rest_after_qual) -> (
              match check_qualified ~exit_ok ~prev_mod id1 member with
              | Some (construct, reason) ->
                  scan false "" "" rest_after_qual
                    ({ file; line = t1.ln; col = t1.cl; construct; reason }
                    :: acc)
              | None -> scan false "" id1 rest acc)
          | None ->
              if prev_dot then scan false "" id1 rest acc
              else if
                String.equal id1 "failwith" || String.equal id1 "invalid_arg"
              then
                scan false "" "" rest
                  ({
                     file;
                     line = t1.ln;
                     col = t1.cl;
                     construct = id1;
                     reason = "Unchecked exception throw is forbidden";
                   }
                  :: acc)
              else if String.equal id1 "assert" then
                let is_af =
                  match rest with
                  | [] -> false
                  | tn :: _ ->
                      Int.equal tn.tk_cat cat_ident
                      && String.equal tn.tk_str "false"
                in
                scan false "" "" rest
                  ({
                     file;
                     line = t1.ln;
                     col = t1.cl;
                     construct = (if is_af then "assert false" else "assert");
                     reason = "Runtime assert is forbidden; type exhaustively";
                   }
                  :: acc)
              else if
                (String.equal id1 "raise" || String.equal id1 "raise_notrace")
                && not allow_raise
              then
                scan false "" "" rest
                  ({
                     file;
                     line = t1.ln;
                     col = t1.cl;
                     construct = id1;
                     reason = "Raw exception raising is forbidden; return Error.t";
                   }
                  :: acc)
              else if String.equal id1 "exit" && not exit_ok then
                if is_ident_declaration rest then scan false "" "" rest acc
                else
                  scan false "" "" rest
                    ({
                       file;
                       line = t1.ln;
                       col = t1.cl;
                       construct = "exit";
                       reason = "Process exit is forbidden outside CLI entrypoints";
                     }
                    :: acc)
              else if String.equal id1 "compare" then
                if is_ident_declaration rest then scan false "" "" rest acc
                else
                  scan false "" "" rest
                    ({
                       file;
                       line = t1.ln;
                       col = t1.cl;
                       construct = "compare";
                       reason =
                         "Unqualified polymorphic compare is forbidden; use typed T.compare";
                     }
                    :: acc)
              else scan false "" id1 rest acc
  in
  directive_errs @ scan false "" "" code_toks []

(** Recursively lists [.ml] and [.mli] files under an existing [root].
    @param root Existing file or directory path.
    @return Sorted list of OCaml source/interface paths. *)
let rec collect_files root =
  if Sys.is_directory root then
    let base = Filename.basename root in
    if List.mem base [ "_build"; "_opam" ] || String.starts_with ~prefix:"." base
    then []
    else
      let entries =
        Sys.readdir root |> Array.to_list |> List.sort String.compare
      in
      List.concat_map (fun e -> collect_files (Filename.concat root e)) entries
  else if Filename.check_suffix root ".ml" || Filename.check_suffix root ".mli"
  then [ root ]
  else []

(** Reads a file completely into memory without throwing uncaught exceptions.
    @param path File path to read.
    @return [Ok content] or [Error detail]. *)
let read_file_safe path =
  try
    let ic = open_in_bin path in
    let len = in_channel_length ic in
    let buf = really_input_string ic len in
    close_in ic;
    Ok buf
  with Sys_error msg -> Error msg

(** Recursively audits a list of files or directories for banned constructs.
    @param allow_raise Whether [raise] is permitted in scanned files.
    @param paths File or directory roots to scan (defaults to [["lib"; "lib_ctypes"; "bin"; "tools"]] when empty).
    @return [Ok violations] on success or [Error io_detail] when a root is missing or unreadable. *)
let check_paths ?(allow_raise = false) paths =
  let roots =
    match paths with
    | [] -> List.filter Sys.file_exists [ "lib"; "lib_ctypes"; "bin"; "tools" ]
    | _ :: _ -> paths
  in
  let missing = List.filter (fun p -> not (Sys.file_exists p)) roots in
  match missing with
  | m :: _ -> Error ("Path does not exist: " ^ m)
  | [] ->
      let files = List.concat_map collect_files roots in
      let rec loop fs acc =
        match fs with
        | [] -> Ok (List.rev acc)
        | f :: rest -> (
            match read_file_safe f with
            | Error e -> Error (f ^ ": " ^ e)
            | Ok src ->
                let vs = check_source ~allow_raise ~file:f src in
                loop rest (List.rev_append vs acc))
      in
      loop files []

(** Parses command-line flags for [check_no_unsafe].
    @param argv Arguments excluding executable name.
    @return [Ok (allow_raise, paths)] or [Error usage_msg]. *)
let parse_cli argv =
  let rec go args allow_r paths_rev =
    match args with
    | [] -> Ok (allow_r, List.rev paths_rev)
    | arg :: rest ->
        if String.equal arg "--allow-raise" then go rest true paths_rev
        else if String.starts_with ~prefix:"-" arg then
          Error ("Unknown flag: " ^ arg)
        else go rest allow_r (arg :: paths_rev)
  in
  go argv false []

(** Command-line entrypoint scanning target paths and returning a process exit code.
    @param argv Command-line arguments ([--allow-raise] followed by file/directory paths).
    @return [0] when zero violations exist, [1] when violations are found, or [2] on CLI/IO error. *)
let run argv =
  match parse_cli argv with
  | Error msg ->
      Printf.eprintf "[NO-UNSAFE ERROR] %s\n%!" msg;
      2
  | Ok (allow_raise, paths) -> (
      match check_paths ~allow_raise paths with
      | Error detail ->
          Printf.eprintf "[NO-UNSAFE IO ERROR] %s\n%!" detail;
          2
      | Ok vs -> (
          match vs with
          | [] ->
              Printf.printf
                "[NO-UNSAFE PASS] Zero unsafe casts, partial unwraps, or suppressions found.\n%!";
              0
          | _ :: _ ->
              List.iter
                (fun v ->
                  Printf.eprintf "%s:%d:%d: [FORBIDDEN %s] %s\n%!" v.file v.line
                    v.col v.construct v.reason)
                vs;
              Printf.eprintf
                "[NO-UNSAFE FAILED] %d strong-typing/safety violation(s) detected.\n%!"
                (List.length vs);
              1))
