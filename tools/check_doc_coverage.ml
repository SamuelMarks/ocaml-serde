(** Command-line verifier enforcing 100% OCaml documentation coverage across files,
    modules, includes, functors, types, fields, constructors, classes, inherits,
    initializers, methods, functions, and arguments. *)

(** Diagnostic violation reported for a source file. *)
type violation = {
  file : string;  (** Path to the offending [.ml] or [.mli] file. *)
  line : int;  (** 1-based line number of the offending construct. *)
  col : int;  (** 1-based column number of the offending construct. *)
  message : string;  (** Human-readable explanation of the violation. *)
}

(** Aggregated documentation coverage metrics across audited OCaml files. *)
type stats = {
  files_checked : int;  (** Number of [.ml] and [.mli] files audited. *)
  total_items : int;  (** Total documentable constructs discovered. *)
  documented_items : int;  (** Number of constructs fully compliant with doc rules. *)
  violations : violation list;  (** Ordered list of all violations discovered. *)
  percentage : float;  (** Documentation coverage percentage in [0.0 .. 100.0]. *)
}

(** Token category: [(** ... *)] docstring. *)
let c_doc = 1

(** Token category: [(* ... *)] regular comment. *)
let c_comment = 2

(** Token category: [[@...]] attribute. *)
let c_attr = 3

(** Token category: lowercase identifier or keyword. *)
let c_lident = 4

(** Token category: uppercase module or constructor identifier. *)
let c_uident = 5

(** Token category: labeled or optional parameter ([~name] or [?name]). *)
let c_label = 6

(** Token category: binding operator ([let*], [and+], etc.). *)
let c_bop = 7

(** Token category: type variable (['a]). *)
let c_tyvar = 8

(** Token category: operator or punctuation delimiter. *)
let c_punct = 9

(** Token category: literal (string, char, number). *)
let c_lit = 10

(** Positioned lexical token. *)
type tok = {
  cat : int;  (** Token category constant ([c_doc]..[c_lit]). *)
  str : string;  (** Token text payload. *)
  tk_line : int;  (** 1-based starting line number. *)
  tk_col : int;  (** 1-based starting column number. *)
  tk_end_line : int;  (** 1-based ending line number. *)
}

(** Checks whether a character can start a lowercase OCaml identifier.
    @param c Character to inspect.
    @return [true] when [c] is ['a'..'z'] or ['_']. *)
let is_ident_start_lower c =
  (c >= 'a' && c <= 'z') || Char.equal c '_'

(** Checks whether a character can start an uppercase OCaml identifier.
    @param c Character to inspect.
    @return [true] when [c] is ['A'..'Z']. *)
let is_ident_start_upper c = c >= 'A' && c <= 'Z'

(** Checks whether a character can continue an OCaml identifier.
    @param c Character to inspect.
    @return [true] for alphanumeric characters, ['_'], and ['\'']. *)
let is_ident_char c =
  is_ident_start_lower c || is_ident_start_upper c
  || (c >= '0' && c <= '9')
  || Char.equal c '\''

(** Checks whether a character is an OCaml operator symbol.
    @param c Character to inspect.
    @return [true] when [c] belongs to the OCaml operator character class. *)
let is_op_char c = String.contains "!$%&*+-./:<=>?@^|~" c

(** Checks if substring [sub] matches [src] starting at byte offset [pos].
    @param src Source string.
    @param pos Starting byte index in [src].
    @param sub Expected prefix at [pos].
    @return [true] when [sub] matches at [pos]. *)
let starts_with_at src pos sub =
  let slen = String.length src in
  let sublen = String.length sub in
  if pos + sublen > slen then false
  else String.equal (String.sub src pos sublen) sub

(** Attempts to scan a quoted string [{delim|...|delim}] starting at [pos].
    @param src Full input source string.
    @param pos Index of the opening ['{'] character.
    @param line Current 1-based line number.
    @param col Current 1-based column number.
    @return [Some (next_pos, end_line, end_col)] if a quoted string starts at [pos], else [None]. *)
let scan_quoted_string src pos line col =
  let len = String.length src in
  let rec read_delim p =
    if p >= len then None
    else
      let c = src.[p] in
      if Char.equal c '|' then
        Some (String.sub src (pos + 1) (p - pos - 1), p + 1)
      else if is_ident_start_lower c then read_delim (p + 1)
      else None
  in
  match read_delim (pos + 1) with
  | None -> None
  | Some (delim, body_start) ->
      let closing = "|" ^ delim ^ "}" in
      let clen = String.length closing in
      let rec find_end p ln cl =
        if p >= len then Some (len, ln, cl)
        else if starts_with_at src p closing then
          Some (p + clen, ln, cl + clen)
        else if Char.equal src.[p] '\n' then find_end (p + 1) (ln + 1) 1
        else find_end (p + 1) ln (cl + 1)
      in
      find_end body_start line (col + (body_start - pos))

(** Scans a regular string literal starting right after the opening quote.
    @param src Full input source string.
    @param pos Byte index immediately after the opening double quote.
    @param line Current 1-based line number.
    @param col Current 1-based column number.
    @return Tuple [(next_pos, end_line, end_col)]. *)
let rec scan_string src pos line col =
  let len = String.length src in
  if pos >= len then (len, line, col)
  else
    let c = src.[pos] in
    if Char.equal c '"' then (pos + 1, line, col + 1)
    else if Char.equal c '\\' then
      let step = Int.min len (pos + 2) in
      if pos + 1 < len && Char.equal src.[pos + 1] '\n' then
        scan_string src step (line + 1) 1
      else scan_string src step line (col + 2)
    else if Char.equal c '\n' then scan_string src (pos + 1) (line + 1) 1
    else scan_string src (pos + 1) line (col + 1)

(** Scans a nested OCaml comment starting right after the opening ["(*"].
    @param src Full input source string.
    @param pos Byte index immediately after ["(*"].
    @param line Current 1-based line number.
    @param col Current 1-based column number.
    @param depth Current comment nesting depth (starts at [1]).
    @return Tuple [(next_pos, end_line, end_col)]. *)
let rec scan_comment src pos line col depth =
  let len = String.length src in
  if pos >= len then (len, line, col)
  else if starts_with_at src pos "*)" then
    if Int.equal depth 1 then (pos + 2, line, col + 2)
    else scan_comment src (pos + 2) line (col + 2) (depth - 1)
  else if starts_with_at src pos "(*" then
    scan_comment src (pos + 2) line (col + 2) (depth + 1)
  else if Char.equal src.[pos] '"' then
    let p2, l2, c2 = scan_string src (pos + 1) line (col + 1) in
    scan_comment src p2 l2 c2 depth
  else if Char.equal src.[pos] '{' then
    match scan_quoted_string src pos line col with
    | Some (p2, l2, c2) -> scan_comment src p2 l2 c2 depth
    | None -> scan_comment src (pos + 1) line (col + 1) depth
  else if Char.equal src.[pos] '\n' then
    scan_comment src (pos + 1) (line + 1) 1 depth
  else scan_comment src (pos + 1) line (col + 1) depth

(** Scans an attribute block [[@...]] starting right after the opening ['['].
    @param src Full input source string.
    @param pos Byte index immediately after ['['].
    @param line Current 1-based line number.
    @param col Current 1-based column number.
    @param depth Bracket nesting depth (starts at [1]).
    @return Tuple [(next_pos, end_line, end_col)]. *)
let rec scan_attr src pos line col depth =
  let len = String.length src in
  if pos >= len then (len, line, col)
  else
    let c = src.[pos] in
    if Char.equal c ']' then
      if Int.equal depth 1 then (pos + 1, line, col + 1)
      else scan_attr src (pos + 1) line (col + 1) (depth - 1)
    else if Char.equal c '[' then
      scan_attr src (pos + 1) line (col + 1) (depth + 1)
    else if Char.equal c '"' then
      let p2, l2, c2 = scan_string src (pos + 1) line (col + 1) in
      scan_attr src p2 l2 c2 depth
    else if starts_with_at src pos "(*" then
      let p2, l2, c2 = scan_comment src (pos + 2) line (col + 2) 1 in
      scan_attr src p2 l2 c2 depth
    else if Char.equal c '\n' then scan_attr src (pos + 1) (line + 1) 1 depth
    else scan_attr src (pos + 1) line (col + 1) depth

(** Tokenizes an OCaml source string into positioned [tok] records.
    @param src Full UTF-8 source text.
    @return Ordered list of lexical tokens. *)
let lex_source src =
  let len = String.length src in
  let mk cat str tk_line tk_col tk_end_line =
    { cat; str; tk_line; tk_col; tk_end_line }
  in
  let rec loop pos line col acc =
    if pos >= len then List.rev acc
    else
      let c = src.[pos] in
      if String.contains " \t\r\012" c then loop (pos + 1) line (col + 1) acc
      else if Char.equal c '\n' then loop (pos + 1) (line + 1) 1 acc
      else if Int.equal pos 0 && starts_with_at src 0 "#!" then
        let nl = Option.value ~default:len (String.index_from_opt src pos '\n') in
        loop nl line (col + (nl - pos)) acc
      else if starts_with_at src pos "(**)" then
        loop (pos + 4) line (col + 4) (mk c_comment "" line col line :: acc)
      else if starts_with_at src pos "(*" then
        let p2, l2, c2 = scan_comment src (pos + 2) line (col + 2) 1 in
        let inner_len = Int.max 0 (p2 - pos - 4) in
        let raw_inner = String.sub src (pos + 2) inner_len in
        if
          inner_len >= 1
          && Char.equal raw_inner.[0] '*'
          && not (starts_with_at raw_inner 1 "*")
        then
          let d = String.sub raw_inner 1 (inner_len - 1) in
          loop p2 l2 c2 (mk c_doc d line col l2 :: acc)
        else loop p2 l2 c2 (mk c_comment raw_inner line col l2 :: acc)
      else if starts_with_at src pos "[@" then
        let p2, l2, c2 = scan_attr src (pos + 1) line (col + 1) 1 in
        let body = String.sub src (pos + 1) (Int.max 0 (p2 - pos - 2)) in
        loop p2 l2 c2 (mk c_attr body line col l2 :: acc)
      else if Char.equal c '"' then
        let p2, l2, c2 = scan_string src (pos + 1) line (col + 1) in
        loop p2 l2 c2 (mk c_lit "" line col l2 :: acc)
      else if Char.equal c '{' then
        match scan_quoted_string src pos line col with
        | Some (p2, l2, c2) -> loop p2 l2 c2 (mk c_lit "" line col l2 :: acc)
        | None -> loop (pos + 1) line (col + 1) (mk c_punct "{" line col line :: acc)
      else if Char.equal c '\'' then
        if
          pos + 2 < len
          && (not (Char.equal src.[pos + 1] '\\'))
          && Char.equal src.[pos + 2] '\''
        then loop (pos + 3) line (col + 3) (mk c_lit "" line col line :: acc)
        else if pos + 2 < len && Char.equal src.[pos + 1] '\\' then
          let p2 =
            match String.index_from_opt src (pos + 3) '\'' with
            | Some q -> q + 1
            | None -> len
          in
          loop p2 line (col + (p2 - pos)) (mk c_lit "" line col line :: acc)
        else
          let rec end_id p =
            if p < len && is_ident_char src.[p] then end_id (p + 1) else p
          in
          let p2 = end_id (pos + 1) in
          if p2 > pos + 1 then
            let v = String.sub src (pos + 1) (p2 - pos - 1) in
            loop p2 line (col + (p2 - pos)) (mk c_tyvar v line col line :: acc)
          else
            loop (pos + 1) line (col + 1) (mk c_punct "'" line col line :: acc)
      else if
        String.contains "~?" c
        && pos + 1 < len
        && is_ident_start_lower src.[pos + 1]
      then
        let rec end_id p =
          if p < len && is_ident_char src.[p] then end_id (p + 1) else p
        in
        let p2 = end_id (pos + 1) in
        let name = String.sub src (pos + 1) (p2 - pos - 1) in
        let has_colon = p2 < len && Char.equal src.[p2] ':' in
        let p3 = if has_colon then p2 + 1 else p2 in
        let payload = if has_colon then name ^ ":" else name in
        loop p3 line (col + (p3 - pos))
          (mk c_label payload line col line :: acc)
      else if is_ident_start_lower c then
        let rec end_id p =
          if p < len && is_ident_char src.[p] then end_id (p + 1) else p
        in
        let p2 = end_id (pos + 1) in
        let word = String.sub src pos (p2 - pos) in
        if
          List.mem word [ "let"; "and" ] && p2 < len && is_op_char src.[p2]
        then
          let rec end_op p =
            if p < len && is_op_char src.[p] then end_op (p + 1) else p
          in
          let p3 = end_op p2 in
          let bop = String.sub src pos (p3 - pos) in
          loop p3 line (col + (p3 - pos)) (mk c_bop bop line col line :: acc)
        else
          loop p2 line (col + (p2 - pos)) (mk c_lident word line col line :: acc)
      else if is_ident_start_upper c then
        let rec end_id p =
          if p < len && is_ident_char src.[p] then end_id (p + 1) else p
        in
        let p2 = end_id (pos + 1) in
        let word = String.sub src pos (p2 - pos) in
        loop p2 line (col + (p2 - pos)) (mk c_uident word line col line :: acc)
      else if c >= '0' && c <= '9' then
        let rec end_num p =
          if p < len && (is_ident_char src.[p] || Char.equal src.[p] '.') then
            end_num (p + 1)
          else p
        in
        let p2 = end_num (pos + 1) in
        loop p2 line (col + (p2 - pos)) (mk c_lit "NUM" line col line :: acc)
      else if starts_with_at src pos ";;" then
        loop (pos + 2) line (col + 2) (mk c_punct ";;" line col line :: acc)
      else if starts_with_at src pos "->" then
        loop (pos + 2) line (col + 2) (mk c_punct "->" line col line :: acc)
      else if is_op_char c then
        let rec end_op p =
          if p < len && is_op_char src.[p] then end_op (p + 1) else p
        in
        let p2 = end_op (pos + 1) in
        let op = String.sub src pos (p2 - pos) in
        loop p2 line (col + (p2 - pos)) (mk c_punct op line col line :: acc)
      else
        let s = String.make 1 c in
        loop (pos + 1) line (col + 1) (mk c_punct s line col line :: acc)
  in
  loop 0 1 1 []

(** Checks whether [t] is a lowercase identifier equal to [expected].
    @param expected Target lowercase word.
    @param t Token to inspect.
    @return [true] when [t] is [c_lident] with [expected]. *)
let is_lident expected t =
  Int.equal t.cat c_lident && String.equal t.str expected

(** Checks whether [t] is punctuation equal to [expected].
    @param expected Target punctuation string.
    @param t Token to inspect.
    @return [true] when [t] is [c_punct] with [expected]. *)
let is_punct expected t =
  Int.equal t.cat c_punct && String.equal t.str expected

(** Updates parenthesis/bracket/brace depth for token [t].
    @param depth Current parenthesis depth.
    @param t Token to inspect.
    @return Updated parenthesis depth. *)
let step_p_depth depth t =
  if Int.equal t.cat c_punct && List.mem t.str [ "("; "["; "{" ] then depth + 1
  else if Int.equal t.cat c_punct && List.mem t.str [ ")"; "]"; "}" ] then
    Int.max 0 (depth - 1)
  else depth

(** Updates [struct]/[sig]/[object]/[begin]..[end] block depth for token [t].
    @param depth Current block depth.
    @param t Token to inspect.
    @return Updated block depth. *)
let step_b_depth depth t =
  if
    Int.equal t.cat c_lident
    && List.mem t.str [ "struct"; "sig"; "object"; "begin" ]
  then depth + 1
  else if is_lident "end" t then Int.max 0 (depth - 1)
  else depth

(** Splits a string into non-empty whitespace-separated words.
    @param s Input string to split.
    @return Ordered list of non-empty words. *)
let split_whitespace s =
  let norm =
    String.map (fun c -> if String.contains "\t\n\r" c then ' ' else c) s
  in
  String.split_on_char ' ' norm |> List.filter (fun w -> not (String.is_empty w))

(** Extracts all [@param <name>] parameter names from a docstring body.
    @param doc Raw docstring body text.
    @return Ordered list of parameter names documented via [@param]. *)
let extract_doc_params doc =
  let words = split_whitespace doc in
  let rec collect ws acc =
    match ws with
    | [] -> List.rev acc
    | w1 :: rest ->
        if String.equal w1 "@param" then
          match rest with
          | [] -> List.rev acc
          | name :: rest2 -> collect rest2 (name :: acc)
        else collect rest acc
  in
  collect words []

(** Checks whether a docstring body contains an [@return] tag.
    @param doc Raw docstring body text.
    @return [true] when [@return] is present. *)
let has_return_tag doc =
  List.mem "@return" (split_whitespace doc)

(** Checks whether a token starts a top-level structure or signature item.
    @param t Token to inspect.
    @return [true] when [t] introduces a new declaration item at depth 0. *)
let is_item_start t =
  Int.equal t.cat c_lident
  && List.mem t.str
       [
         "type";
         "val";
         "let";
         "module";
         "class";
         "open";
         "include";
         "exception";
         "external";
       ]

(** Checks whether the most recent non-doc token requires an expression continuation.
    @param cur_rev Reversed tokens accumulated for the current item.
    @return [true] when the previous token cannot end a top-level declaration. *)
let prev_expects_expr cur_rev =
  let rec find_prev ts =
    match ts with
    | [] -> false
    | prev :: r ->
        if Int.equal prev.cat c_doc then find_prev r
        else if Int.equal prev.cat c_lident then
          List.mem prev.str
            [
              "in";
              "then";
              "else";
              "try";
              "do";
              "when";
              "lazy";
              "assert";
              "fun";
              "function";
              "match";
              "with";
              "of";
              "and";
            ]
        else if Int.equal prev.cat c_punct then
          not (List.mem prev.str [ ")"; "]"; "}"; ";;"; "'" ])
        else false
  in
  find_prev cur_rev

(** Checks whether [let] or [let*]/[let+] starts a local expression binding rather than an operator name [( let* )].
    @param t Current token.
    @param rest Remaining tokens.
    @return [true] if [t] introduces a [let ... in] scope. *)
let is_local_let_open t rest =
  let is_let_kw =
    is_lident "let" t
    || (Int.equal t.cat c_bop && String.starts_with ~prefix:"let" t.str)
  in
  if not is_let_kw then false
  else
    match rest with
    | [] -> true
    | nxt :: _ -> not (is_punct ")" nxt)

(** Splits a flat module-level token list into [(leading_doc, first_tok, rest_toks)] items.
    @param toks Token list inside a file or [struct]/[sig] body.
    @return List of triples associating each declaration item with its attached leading docstring. *)
let split_items toks =
  let rec loop ts pending_doc cur_doc cur_rev p_depth b_depth let_in_depth
      in_rhs acc =
    let flush acc_in =
      match List.rev cur_rev with
      | [] -> acc_in
      | first_tok :: rest_toks -> (cur_doc, first_tok, rest_toks) :: acc_in
    in
    match ts with
    | [] -> List.rev (flush acc)
    | t :: rest ->
        if Int.equal t.cat c_comment || Int.equal t.cat c_attr then
          loop rest pending_doc cur_doc cur_rev p_depth b_depth let_in_depth
            in_rhs acc
        else if
          is_punct ";;" t
          && Int.equal p_depth 0
          && Int.equal b_depth 0
          && Int.equal let_in_depth 0
        then loop rest None None [] 0 0 0 false (flush acc)
        else if
          Int.equal t.cat c_doc
          && Int.equal p_depth 0
          && Int.equal b_depth 0
          && Int.equal let_in_depth 0
          && not (prev_expects_expr cur_rev)
        then
          let rec peek_next rs =
            match rs with
            | [] -> None
            | hd :: tl ->
                if Int.equal hd.cat c_comment || Int.equal hd.cat c_attr then
                  peek_next tl
                else Some hd
          in
          let after_prev_line =
            match cur_rev with
            | [] -> true
            | h :: _ -> t.tk_line > h.tk_end_line
          in
          let starts_next =
            match peek_next rest with
            | Some nt ->
                (is_item_start nt || Int.equal nt.cat c_doc) && after_prev_line
            | None -> false
          in
          if starts_next then
            loop rest (Some t.str) None [] 0 0 0 false (flush acc)
          else
            match cur_rev with
            | [] -> loop rest (Some t.str) None [] 0 0 0 false acc
            | _ :: _ ->
                loop rest pending_doc cur_doc (t :: cur_rev) p_depth b_depth
                  let_in_depth in_rhs acc
        else
          let is_compound_kw =
            match cur_rev with
            | [ only ] ->
                is_lident "type" t
                && (is_lident "module" only || is_lident "class" only)
            | [] -> false
            | _ :: _ :: _ -> false
          in
          if
            Int.equal p_depth 0
            && Int.equal b_depth 0
            && Int.equal let_in_depth 0
            && is_item_start t
            && (not (prev_expects_expr cur_rev))
            && not is_compound_kw
          then loop rest None pending_doc [ t ] 0 0 0 false (flush acc)
          else
            let p_depth2 = step_p_depth p_depth t in
            let b_depth2 = step_b_depth b_depth t in
            let in_rhs2, let_in_depth2 =
              if
                is_punct "=" t
                && Int.equal p_depth 0
                && Int.equal b_depth 0
                && not in_rhs
              then (true, 0)
              else if
                Int.equal b_depth 0
                && (in_rhs || p_depth > 0)
                && is_local_let_open t rest
              then (in_rhs, let_in_depth + 1)
              else if Int.equal b_depth 0 && is_lident "in" t && let_in_depth > 0
              then (in_rhs, let_in_depth - 1)
              else (in_rhs, let_in_depth)
            in
            loop rest pending_doc cur_doc (t :: cur_rev) p_depth2 b_depth2
              let_in_depth2 in_rhs2 acc
  in
  loop toks None None [] 0 0 0 false []

(** Splits a token list on a top-level delimiter predicate (depth 0).
    @param pred Predicate identifying separator tokens at depth 0.
    @param toks Token slice to split.
    @return List of sub-slices between matching separators. *)
let split_top_level pred toks =
  let rec loop ts p_depth b_depth cur acc =
    match ts with
    | [] -> List.rev (List.rev cur :: acc)
    | t :: rest ->
        if Int.equal p_depth 0 && Int.equal b_depth 0 && pred t then
          loop rest 0 0 [] (List.rev cur :: acc)
        else
          loop rest (step_p_depth p_depth t) (step_b_depth b_depth t)
            (t :: cur) acc
  in
  loop toks 0 0 [] []

(** Splits a token list at the first depth-0 token satisfying [pred].
    @param pred Delimiter predicate.
    @param toks Token slice.
    @return Pair [(before, after_delimiter)]. *)
let split_first_top_level pred toks =
  let rec loop ts d bef =
    match ts with
    | [] -> (List.rev bef, [])
    | t :: r ->
        if Int.equal d 0 && pred t then (List.rev bef, r)
        else loop r (step_p_depth d t) (t :: bef)
  in
  loop toks 0 []

(** Checks record field documentation inside [{ ... }] braces.
    @param file File path for diagnostics.
    @param type_name Enclosing type or constructor name.
    @param inside_toks Tokens strictly inside [{ ... }].
    @return Violations for any undocumented record fields. *)
let check_record_fields ~file ~type_name inside_toks =
  let rec attach_trailing_docs ts cur all =
    match ts with
    | [] -> (
        match List.rev cur with
        | [] -> List.rev all
        | _ :: _ as final -> List.rev (final :: all))
    | t1 :: rest ->
        if is_punct ";" t1 then
          let same_line_doc =
            match rest with
            | [] -> None
            | t2 :: rest2 ->
                if Int.equal t2.cat c_doc && Int.equal t2.tk_line t1.tk_end_line
                then Some (t2, rest2)
                else None
          in
          match same_line_doc with
          | Some (t2, rest2) ->
              attach_trailing_docs rest2 [] (List.rev (t2 :: t1 :: cur) :: all)
          | None ->
              attach_trailing_docs rest [] (List.rev (t1 :: cur) :: all)
        else attach_trailing_docs rest (t1 :: cur) all
  in
  let groups = attach_trailing_docs inside_toks [] [] in
  List.filter_map
    (fun grp ->
      let has_doc =
        List.exists
          (fun t ->
            Int.equal t.cat c_doc && not (String.is_empty (String.trim t.str)))
          grp
      in
      let field_tok_opt =
        List.find_opt
          (fun t ->
            Int.equal t.cat c_lident && not (String.equal t.str "mutable"))
          grp
      in
      match field_tok_opt with
      | None -> None
      | Some ft ->
          if has_doc then None
          else
            Some
              {
                file;
                line = ft.tk_line;
                col = ft.tk_col;
                message =
                  Printf.sprintf "Missing docstring for record field '%s.%s'"
                    type_name ft.str;
              })
    groups

(** Collects tokens strictly inside balanced braces starting right after ['{'].
    @param toks Tokens after opening brace.
    @return Tokens inside the matching ['}']. *)
let collect_until_close_brace toks =
  let rec loop ts depth acc =
    match ts with
    | [] -> List.rev acc
    | t :: r ->
        if is_punct "}" t && Int.equal depth 0 then List.rev acc
        else if is_punct "{" t then loop r (depth + 1) (t :: acc)
        else if is_punct "}" t then loop r (depth - 1) (t :: acc)
        else loop r depth (t :: acc)
  in
  loop toks 0 []

(** Checks variant constructor documentation on a sum type RHS.
    @param file File path for diagnostics.
    @param type_name Enclosing sum type name.
    @param rhs_toks Tokens after top-level [=] of the type declaration.
    @return Violations for undocumented variant constructors or inline record fields. *)
let check_variant_ctors ~file ~type_name rhs_toks =
  let arms = split_top_level (is_punct "|") rhs_toks in
  let has_uident arm = List.exists (fun t -> Int.equal t.cat c_uident) arm in
  let rec shift_leading_docs prev_doc arms_in acc =
    match arms_in with
    | [] -> List.rev acc
    | arm :: rest ->
        let has_more = match rest with [] -> false | _ :: _ -> true in
        let trailing_for_next, kept_rev =
          match List.rev arm with
          | [] -> (None, [])
          | dt :: rem ->
              if
                has_more && Int.equal dt.cat c_doc
                && List.for_all (fun r -> dt.tk_line > r.tk_end_line) rem
              then (Some dt, rem)
              else (None, List.rev arm)
        in
        let full_arm =
          match prev_doc with
          | Some pd -> pd :: List.rev kept_rev
          | None -> List.rev kept_rev
        in
        shift_leading_docs trailing_for_next rest (full_arm :: acc)
  in
  let normalized =
    shift_leading_docs None arms [] |> List.filter has_uident
  in
  List.concat_map
    (fun arm ->
      let ctor_tok = List.find (fun t -> Int.equal t.cat c_uident) arm in
      let rec has_top_doc ts depth =
        match ts with
        | [] -> false
        | t :: r ->
            if is_punct "{" t then has_top_doc r (depth + 1)
            else if is_punct "}" t then has_top_doc r (Int.max 0 (depth - 1))
            else if
              Int.equal depth 0
              && Int.equal t.cat c_doc
              && not (String.is_empty (String.trim t.str))
            then true
            else has_top_doc r depth
      in
      let ctor_err =
        if has_top_doc arm 0 then []
        else
          [
            {
              file;
              line = ctor_tok.tk_line;
              col = ctor_tok.tk_col;
              message =
                Printf.sprintf "Missing docstring for constructor '%s.%s'"
                  type_name ctor_tok.str;
            };
          ]
      in
      let rec find_inline_brace ts =
        match ts with
        | [] -> None
        | t1 :: r1 -> (
            if is_lident "of" t1 then
              match r1 with
              | [] -> None
              | t2 :: r2 ->
                  if is_punct "{" t2 then Some (collect_until_close_brace r2)
                  else find_inline_brace r1
            else find_inline_brace r1)
      in
      let inline_errs =
        match find_inline_brace arm with
        | Some inside ->
            check_record_fields ~file
              ~type_name:(type_name ^ "." ^ ctor_tok.str)
              inside
        | None -> []
      in
      ctor_err @ inline_errs)
    normalized

(** Collects tokens inside parentheses and returns [(inner, remaining)].
    @param toks Tokens right after opening ['('].
    @return Pair [(inner_toks, after_close_paren)]. *)
let collect_paren_group toks =
  let rec loop rs d inner =
    match rs with
    | [] -> (List.rev inner, [])
    | t :: rem ->
        if is_punct ")" t then
          if Int.equal d 0 then (List.rev inner, rem)
          else loop rem (d - 1) (t :: inner)
        else if is_punct "(" t then loop rem (d + 1) (t :: inner)
        else loop rem d (t :: inner)
  in
  loop toks 0 []

(** Skips tokens until the matching closing parenthesis [')'] at depth 0.
    @param toks Tokens right after opening ['('].
    @return Remaining tokens after closing [')']. *)
let skip_until_close_paren toks = snd (collect_paren_group toks)

(** Extracts parameter names from a function header token slice (between binding name and [=]).
    @param header_toks Tokens strictly between the function identifier and [=] (or [->]).
    @return Ordered list of parameter names requiring [@param] tags. *)
let extract_let_params header_toks =
  let without_ret, _ = split_first_top_level (is_punct ":") header_toks in
  let rec parse ps acc =
    match ps with
    | [] -> List.rev acc
    | t1 :: rest ->
        if Int.equal t1.cat c_label then
          if String.ends_with ~suffix:":" t1.str then
            let lname = String.sub t1.str 0 (String.length t1.str - 1) in
            let next_ps =
              match rest with
              | [] -> []
              | t2 :: rest2 ->
                  if is_punct "(" t2 then skip_until_close_paren rest2 else rest2
            in
            parse next_ps (lname :: acc)
          else parse rest (t1.str :: acc)
        else if is_punct "~" t1 || is_punct "?" t1 then
          match rest with
          | [] -> List.rev acc
          | t2 :: rest2 ->
              if is_punct "(" t2 then
                let inner, rem = collect_paren_group rest2 in
                let pname =
                  match
                    List.find_opt (fun x -> Int.equal x.cat c_lident) inner
                  with
                  | Some id_t -> id_t.str
                  | None -> "_opt"
                in
                parse rem (pname :: acc)
              else parse rest acc
        else if is_punct "(" t1 then
          let inner, rem = collect_paren_group rest in
          match inner with
          | [] -> parse rem ("()" :: acc)
          | first_in :: rest_in ->
              if is_lident "type" first_in then parse rem acc
              else if is_lident "module" first_in then
                let mname =
                  match
                    List.find_opt (fun x -> Int.equal x.cat c_uident) rest_in
                  with
                  | Some m_tok -> m_tok.str
                  | None -> "_module"
                in
                parse rem (mname :: acc)
              else if Int.equal first_in.cat c_lident then
                parse rem (first_in.str :: acc)
              else parse rem ("_arg" :: acc)
        else if Int.equal t1.cat c_lident then parse rest (t1.str :: acc)
        else parse rest acc
  in
  parse without_ret []

(** Validates [@param] and [@return] tags for a function or method with known parameter names.
    @param file File path for diagnostics.
    @param line 1-based line number of the function/method.
    @param col 1-based column number of the function/method.
    @param kind_label Construct label (e.g., ["function"] or ["method"]).
    @param name Identifier of the function/method.
    @param params Extracted parameter names.
    @param require_return Whether [@return] is required even if [params] is empty (e.g., methods).
    @param doc Attached docstring text.
    @return List of violations for missing parameter or return documentation. *)
let check_callable_doc ~file ~line ~col ~kind_label ~name ~params
    ~require_return doc =
  let doc_params = extract_doc_params doc in
  let param_errs =
    List.filter_map
      (fun p ->
        let matched =
          List.exists
            (fun dp ->
              String.equal dp p
              || (String.equal p "()" && String.equal dp "unit")
              || (String.starts_with ~prefix:"_" p
                 && String.equal dp (String.sub p 1 (String.length p - 1))))
            doc_params
        in
        if matched then None
        else
          Some
            {
              file;
              line;
              col;
              message =
                Printf.sprintf "Missing '@param %s' in docstring for %s '%s'" p
                  kind_label name;
            })
      params
  in
  let has_params = match params with [] -> false | _ :: _ -> true in
  let ret_errs =
    if (require_return || has_params) && not (has_return_tag doc) then
      [
        {
          file;
          line;
          col;
          message =
            Printf.sprintf "Missing '@return' in docstring for %s '%s'"
              kind_label name;
        };
      ]
    else []
  in
  param_errs @ ret_errs

(** Checks whether an optional docstring contains non-whitespace prose.
    @param doc_opt Optional docstring body.
    @return [true] when [doc_opt] is [Some d] with non-empty trimmed text. *)
let is_non_empty_doc doc_opt =
  match doc_opt with
  | Some d -> not (String.is_empty (String.trim d))
  | None -> false

(** Shifts trailing docstrings at the end of [`and`]-separated slices onto the following declaration.
    @param leading_doc Docstring attached before the first declaration.
    @param slices Declarations split on top-level [and].
    @return List of [(doc_opt, clean_tokens)] pairs. *)
let pair_and_docs leading_doc slices =
  let rec loop prev_doc bs acc =
    match bs with
    | [] -> List.rev acc
    | b :: rest_b ->
        let has_more = match rest_b with [] -> false | _ :: _ -> true in
        let next_doc, clean_rev =
          match List.rev b with
          | [] -> (None, [])
          | last_t :: rem ->
              if has_more && Int.equal last_t.cat c_doc then
                (Some last_t.str, rem)
              else (None, List.rev b)
        in
        loop next_doc rest_b ((prev_doc, List.rev clean_rev) :: acc)
  in
  loop leading_doc slices []

(** Recursively checks structure or signature items inside a file or module block.
    @param file File path for diagnostics.
    @param toks Token stream of the structure/signature body.
    @return List of documentation coverage violations. *)
let rec check_items ~file toks =
  let items = split_items toks in
  List.concat_map (check_single_item ~file) items

(** Checks a single top-level or module-level item and any nested blocks.
    @param file File path for diagnostics.
    @param leading_doc Triple [(leading_doc, first_tok, rest)] for the item.
    @return List of violations for the item. *)
and check_single_item ~file (leading_doc, first_tok, rest) =
  let item_toks = first_tok :: rest in
  if is_lident "open" first_tok then []
  else if is_lident "include" first_tok then
    if is_non_empty_doc leading_doc then []
    else
      [
        {
          file;
          line = first_tok.tk_line;
          col = first_tok.tk_col;
          message = "Missing docstring for 'include' declaration";
        };
      ]
  else if is_lident "exception" first_tok then
    let ename =
      match List.find_opt (fun h -> Int.equal h.cat c_uident) rest with
      | Some h -> h.str
      | None -> "<exception>"
    in
    if is_non_empty_doc leading_doc then []
    else
      [
        {
          file;
          line = first_tok.tk_line;
          col = first_tok.tk_col;
          message = Printf.sprintf "Missing docstring for exception '%s'" ename;
        };
      ]
  else if is_lident "module" first_tok then
    let mname =
      match List.find_opt (fun h -> Int.equal h.cat c_uident) rest with
      | Some h -> h.str
      | None -> "<module>"
    in
    let head_err =
      if is_non_empty_doc leading_doc then []
      else
        [
          {
            file;
            line = first_tok.tk_line;
            col = first_tok.tk_col;
            message = Printf.sprintf "Missing docstring for module '%s'" mname;
          };
        ]
    in
    let rec check_nested ts acc =
      match ts with
      | [] -> acc
      | t :: rem ->
          if is_lident "struct" t || is_lident "sig" t then
            let rec grab rs d inner =
              match rs with
              | [] -> (List.rev inner, [])
              | x :: tail ->
                  if is_lident "end" x && Int.equal d 0 then
                    (List.rev inner, tail)
                  else grab tail (step_b_depth d x) (x :: inner)
            in
            let body, tail = grab rem 0 [] in
            check_nested tail (acc @ check_items ~file body)
          else check_nested rem acc
    in
    head_err @ check_nested rest []
  else if is_lident "type" first_tok then
    let raw_decls = split_top_level (is_lident "and") item_toks in
    let decls = pair_and_docs leading_doc raw_decls in
    List.concat_map
      (fun (doc_opt, decl) ->
        let anchor = match decl with [] -> first_tok | h :: _ -> h in
        let before_eq, after_eq =
          split_first_top_level (is_punct "=") decl
        in
        let tname =
          let names =
            List.filter_map
              (fun t ->
                if
                  Int.equal t.cat c_lident
                  && not (List.mem t.str [ "type"; "nonrec"; "and" ])
                then Some t.str
                else None)
              before_eq
          in
          match List.rev names with [] -> "<type>" | n :: _ -> n
        in
        let head_err =
          if is_non_empty_doc doc_opt then []
          else
            [
              {
                file;
                line = anchor.tk_line;
                col = anchor.tk_col;
                message = Printf.sprintf "Missing docstring for type '%s'" tname;
              };
            ]
        in
        let rhs_clean =
          match after_eq with
          | [] -> []
          | h :: r -> if is_lident "private" h then r else after_eq
        in
        let rhs_non_doc =
          List.filter (fun t -> not (Int.equal t.cat c_doc)) rhs_clean
        in
        let body_errs =
          match rhs_non_doc with
          | [] -> []
          | rh :: rr ->
              if is_punct "{" rh then
                let _, after_brace =
                  split_first_top_level (is_punct "{") rhs_clean
                in
                check_record_fields ~file ~type_name:tname
                  (collect_until_close_brace after_brace)
              else if is_punct "|" rh then
                check_variant_ctors ~file ~type_name:tname rhs_clean
              else if Int.equal rh.cat c_uident then
                let is_qual_alias =
                  match rr with nxt :: _ -> is_punct "." nxt | [] -> false
                in
                if is_qual_alias then []
                else check_variant_ctors ~file ~type_name:tname rhs_clean
              else []
        in
        head_err @ body_errs)
      decls
  else if is_lident "val" first_tok || is_lident "external" first_tok then
    let rec find_colon ts name_acc =
      match ts with
      | [] -> (name_acc, [])
      | t :: r ->
          if is_punct ":" t then (name_acc, r)
          else if
            String.equal name_acc "<val>"
            && (Int.equal t.cat c_lident
               || ((Int.equal t.cat c_punct || Int.equal t.cat c_bop)
                  && not (List.mem t.str [ "("; ")" ])))
          then find_colon r t.str
          else find_colon r name_acc
    in
    let vname, after_colon = find_colon rest "<val>" in
    let before_eq, _ = split_first_top_level (is_punct "=") after_colon in
    let sig_toks =
      let rec find_quant_dot xs =
        match xs with
        | [] -> before_eq
        | x :: xr ->
            if is_punct "." x then xr
            else if
              Int.equal x.cat c_tyvar || is_lident "type" x
              || Int.equal x.cat c_lident
            then find_quant_dot xr
            else before_eq
      in
      match before_eq with
      | [] -> []
      | t :: _ ->
          if Int.equal t.cat c_tyvar || is_lident "type" t then
            find_quant_dot before_eq
          else before_eq
    in
    let arrow_parts = split_top_level (is_punct "->") sig_toks in
    if not (is_non_empty_doc leading_doc) then
      [
        {
          file;
          line = first_tok.tk_line;
          col = first_tok.tk_col;
          message = Printf.sprintf "Missing docstring for val '%s'" vname;
        };
      ]
    else
      let d = Option.value ~default:"" leading_doc in
      let n_arrows = List.length arrow_parts - 1 in
      if n_arrows <= 0 then []
      else
        let param_slots =
          List.filteri (fun idx _ -> idx < n_arrows) arrow_parts
        in
        let doc_params = extract_doc_params d in
        let count_err =
          if List.length doc_params < n_arrows then
            [
              {
                file;
                line = first_tok.tk_line;
                col = first_tok.tk_col;
                message =
                  Printf.sprintf
                    "Val '%s' has %d parameter(s) in signature but only %d '@param' tag(s)"
                    vname n_arrows (List.length doc_params);
              };
            ]
          else []
        in
        let label_errs =
          List.filter_map
            (fun slot ->
              match slot with
              | [] -> None
              | st :: _ ->
                  let clean_lbl =
                    if String.ends_with ~suffix:":" st.str then
                      String.sub st.str 0 (String.length st.str - 1)
                    else st.str
                  in
                  if
                    Int.equal st.cat c_label
                    && not (List.mem clean_lbl doc_params)
                  then
                    Some
                      {
                        file;
                        line = first_tok.tk_line;
                        col = first_tok.tk_col;
                        message =
                          Printf.sprintf
                            "Missing '@param %s' in docstring for val '%s'"
                            clean_lbl vname;
                      }
                  else None)
            param_slots
        in
        let ret_err =
          if has_return_tag d then []
          else
            [
              {
                file;
                line = first_tok.tk_line;
                col = first_tok.tk_col;
                message =
                  Printf.sprintf "Missing '@return' in docstring for val '%s'"
                    vname;
              };
            ]
        in
        count_err @ label_errs @ ret_err
  else if is_lident "class" first_tok then
    let is_class_type =
      match rest with h :: _ -> is_lident "type" h | [] -> false
    in
    let rec find_cname ts =
      match ts with
      | [] -> ("<class>", [])
      | t :: r ->
          if is_punct "[" t then
            let rec skip_br xs d =
              match xs with
              | [] -> []
              | b :: br ->
                  if is_punct "]" b then
                    if Int.equal d 0 then br else skip_br br (d - 1)
                  else if is_punct "[" b then skip_br br (d + 1)
                  else skip_br br d
            in
            find_cname (skip_br r 0)
          else if
            Int.equal t.cat c_lident
            && not (List.mem t.str [ "type"; "virtual" ])
          then (t.str, r)
          else find_cname r
    in
    let cname, after_name = find_cname rest in
    let before_eq, after_eq =
      split_first_top_level (is_punct "=") after_name
    in
    let cparams = if is_class_type then [] else extract_let_params before_eq in
    let class_head_errs =
      if not (is_non_empty_doc leading_doc) then
        [
          {
            file;
            line = first_tok.tk_line;
            col = first_tok.tk_col;
            message = Printf.sprintf "Missing docstring for class '%s'" cname;
          };
        ]
      else
        let d = Option.value ~default:"" leading_doc in
        let doc_params = extract_doc_params d in
        List.filter_map
          (fun p ->
            if
              List.exists
                (fun dp ->
                  String.equal dp p
                  || (String.equal p "()" && String.equal dp "unit"))
                doc_params
            then None
            else
              Some
                {
                  file;
                  line = first_tok.tk_line;
                  col = first_tok.tk_col;
                  message =
                    Printf.sprintf
                      "Missing '@param %s' in docstring for class '%s'" p cname;
                })
          cparams
    in
    let rec find_obj ts =
      match ts with
      | [] -> []
      | t :: rem ->
          if is_lident "object" t then
            let rec grab rs d acc =
              match rs with
              | [] -> List.rev acc
              | x :: r ->
                  if is_lident "end" x && Int.equal d 0 then List.rev acc
                  else grab r (step_b_depth d x) (x :: acc)
            in
            grab rem 0 []
          else find_obj rem
    in
    let obj_raw =
      find_obj (match after_eq with [] -> before_eq | _ :: _ -> after_eq)
    in
    let obj_toks =
      match obj_raw with
      | [] -> []
      | t1 :: r1 -> if is_punct "(" t1 then skip_until_close_paren r1 else obj_raw
    in
    let rec scan_obj ts cur_doc p_d b_d acc =
      match ts with
      | [] -> List.rev acc
      | t :: r ->
          if Int.equal p_d 0 && Int.equal b_d 0 then
            if Int.equal t.cat c_doc then scan_obj r (Some t.str) 0 0 acc
            else if is_lident "inherit" t || is_lident "initializer" t then
              let err =
                if is_non_empty_doc cur_doc then []
                else
                  [
                    {
                      file;
                      line = t.tk_line;
                      col = t.tk_col;
                      message =
                        Printf.sprintf
                          "Missing docstring for '%s' in class '%s'" t.str cname;
                    };
                  ]
              in
              scan_obj r None 0 0 (List.rev_append err acc)
            else if is_lident "val" t then
              let vname =
                match
                  List.find_opt
                    (fun x ->
                      Int.equal x.cat c_lident
                      && not (String.equal x.str "mutable"))
                    r
                with
                | Some id_t -> id_t.str
                | None -> "<val>"
              in
              let err =
                if is_non_empty_doc cur_doc then []
                else
                  [
                    {
                      file;
                      line = t.tk_line;
                      col = t.tk_col;
                      message =
                        Printf.sprintf
                          "Missing docstring for instance val '%s.%s'" cname
                          vname;
                    };
                  ]
              in
              scan_obj r None 0 0 (List.rev_append err acc)
            else if is_lident "method" t then
              let rec skip_mods xs =
                match xs with
                | [] -> ("<method>", [])
                | m1 :: mr ->
                    if is_lident "private" m1 || is_lident "virtual" m1 then
                      skip_mods mr
                    else if Int.equal m1.cat c_lident then (m1.str, mr)
                    else ("<method>", xs)
              in
              let mname, after_mname = skip_mods r in
              let rec up_to_eq xs d hacc =
                match xs with
                | [] -> List.rev hacc
                | x :: rem ->
                    if
                      Int.equal d 0
                      && (is_punct "=" x
                         || (Int.equal x.cat c_lident
                            && List.mem x.str
                                 [ "method"; "val"; "initializer"; "inherit" ]))
                    then List.rev hacc
                    else up_to_eq rem (step_p_depth d x) (x :: hacc)
              in
              let mheader = up_to_eq after_mname 0 [] in
              let errs =
                if not (is_non_empty_doc cur_doc) then
                  [
                    {
                      file;
                      line = t.tk_line;
                      col = t.tk_col;
                      message =
                        Printf.sprintf "Missing docstring for method '%s#%s'"
                          cname mname;
                    };
                  ]
                else
                  let d = Option.value ~default:"" cur_doc in
                  if is_class_type then
                    let _, mtype_toks =
                      split_first_top_level (is_punct ":") mheader
                    in
                    let n_arr =
                      List.length (split_top_level (is_punct "->") mtype_toks)
                      - 1
                    in
                    let dparams = extract_doc_params d in
                    let cnt_e =
                      if n_arr > 0 && List.length dparams < n_arr then
                        [
                          {
                            file;
                            line = t.tk_line;
                            col = t.tk_col;
                            message =
                              Printf.sprintf
                                "Method '%s#%s' has %d parameter(s) but only %d '@param' tag(s)"
                                cname mname n_arr (List.length dparams);
                          };
                        ]
                      else []
                    in
                    let ret_e =
                      if has_return_tag d then []
                      else
                        [
                          {
                            file;
                            line = t.tk_line;
                            col = t.tk_col;
                            message =
                              Printf.sprintf
                                "Missing '@return' in docstring for method '%s#%s'"
                                cname mname;
                          };
                        ]
                    in
                    cnt_e @ ret_e
                  else
                    check_callable_doc ~file ~line:t.tk_line ~col:t.tk_col
                      ~kind_label:"method" ~name:(cname ^ "#" ^ mname)
                      ~params:(extract_let_params mheader) ~require_return:true
                      d
              in
              scan_obj r None 0 0 (List.rev_append errs acc)
            else scan_obj r cur_doc (step_p_depth p_d t) (step_b_depth b_d t) acc
          else scan_obj r cur_doc (step_p_depth p_d t) (step_b_depth b_d t) acc
    in
    class_head_errs @ scan_obj obj_toks None 0 0 []
  else if is_lident "let" first_tok then
    let rec split_let_bindings ts p_d b_d li_d in_rhs cur acc =
      match ts with
      | [] -> List.rev (List.rev cur :: acc)
      | t :: r ->
          if
            is_lident "and" t && Int.equal p_d 0 && Int.equal b_d 0
            && Int.equal li_d 0 && in_rhs
          then split_let_bindings r 0 0 0 false [ t ] (List.rev cur :: acc)
          else
            let p2 = step_p_depth p_d t in
            let b2 = step_b_depth b_d t in
            let rhs2, li2 =
              if
                is_punct "=" t && Int.equal p_d 0 && Int.equal b_d 0
                && not in_rhs
              then (true, 0)
              else if
                Int.equal b_d 0 && (in_rhs || p_d > 0) && is_local_let_open t r
              then (in_rhs, li_d + 1)
              else if Int.equal b_d 0 && is_lident "in" t && li_d > 0 then
                (in_rhs, li_d - 1)
              else (in_rhs, li_d)
            in
            split_let_bindings r p2 b2 li2 rhs2 (t :: cur) acc
    in
    let raw_bindings = split_let_bindings item_toks 0 0 0 false [] [] in
    let bindings = pair_and_docs leading_doc raw_bindings in
    List.concat_map
      (fun (bdoc, btoks) ->
        let anchor =
          List.fold_left (fun _ x -> x) first_tok (List.rev btoks)
        in
        let before_eq, after_eq = split_first_top_level (is_punct "=") btoks in
        let strip_kw =
          List.filteri
            (fun idx t ->
              not
                (Int.equal idx 0 || (Int.equal idx 1 && is_lident "rec" t)))
            before_eq
        in
        let is_unit_entry, fname, param_header =
          match strip_kw with
          | [] -> (false, "<let>", [])
          | s1 :: srest ->
              if is_punct "(" s1 then
                match srest with
                | [] -> (false, "<let>", [])
                | s2 :: srest2 -> (
                    if is_punct ")" s2 then (true, "()", srest2)
                    else
                      match srest2 with
                      | [] -> (false, "<let>", [])
                      | s3 :: srest3 ->
                          if
                            is_punct ")" s3
                            && (Int.equal s2.cat c_punct
                               || Int.equal s2.cat c_bop)
                          then (false, s2.str, srest3)
                          else (false, "<let>", []))
              else if Int.equal s1.cat c_lident then (false, s1.str, srest)
              else (false, "<let>", [])
        in
        let rhs_fun_params, is_rhs_function =
          match after_eq with
          | [] -> ([], false)
          | a1 :: arest ->
              if is_lident "fun" a1 then
                let fn_hdr, _ = split_first_top_level (is_punct "->") arest in
                (extract_let_params fn_hdr, false)
              else if is_lident "function" a1 then ([], true)
              else ([], false)
        in
        let all_params = extract_let_params param_header @ rhs_fun_params in
        if not (is_non_empty_doc bdoc) then
          [
            {
              file;
              line = anchor.tk_line;
              col = anchor.tk_col;
              message = Printf.sprintf "Missing docstring for let '%s'" fname;
            };
          ]
        else
          let d = Option.value ~default:"" bdoc in
          if is_unit_entry then []
          else if is_rhs_function && Int.equal (List.length all_params) 0 then
            let p_err =
              match extract_doc_params d with
              | [] ->
                  [
                    {
                      file;
                      line = anchor.tk_line;
                      col = anchor.tk_col;
                      message =
                        Printf.sprintf
                          "Missing '@param' in docstring for function '%s'"
                          fname;
                    };
                  ]
              | _ :: _ -> []
            in
            let r_err =
              if has_return_tag d then []
              else
                [
                  {
                    file;
                    line = anchor.tk_line;
                    col = anchor.tk_col;
                    message =
                      Printf.sprintf
                        "Missing '@return' in docstring for function '%s'" fname;
                  };
                ]
            in
            p_err @ r_err
          else
            check_callable_doc ~file ~line:anchor.tk_line ~col:anchor.tk_col
              ~kind_label:"function" ~name:fname ~params:all_params
              ~require_return:false d)
      bindings
  else []

(** Audits a single OCaml source or interface string for 100% documentation coverage.
    @param is_mli Whether the input represents an [.mli] interface file.
    @param file Logical file path used in diagnostic messages.
    @param content Full UTF-8 text of the OCaml file.
    @return Ordered list of [violation] records (empty when 100% compliant). *)
let check_source ~is_mli ~file content =
  let () = ignore is_mli in
  let toks = lex_source content in
  match toks with
  | [] ->
      [
        {
          file;
          line = 1;
          col = 1;
          message = "Empty file missing top-of-file module docstring '(** ... *)'";
        };
      ]
  | first :: rest ->
      if Int.equal first.cat c_doc && not (String.is_empty (String.trim first.str))
      then check_items ~file rest
      else
        {
          file;
          line = first.tk_line;
          col = first.tk_col;
          message = "Missing top-of-file module docstring '(** ... *)'";
        }
        :: check_items ~file toks

(** Recursively collects [.ml] and [.mli] file paths from a file or directory root.
    @param root File or directory path to walk.
    @return Deterministically sorted list of OCaml source/interface paths. *)
let rec collect_ocaml_files root =
  if Sys.is_directory root then
    let base = Filename.basename root in
    if List.mem base [ "_build"; "_opam" ] || String.starts_with ~prefix:"." base
    then []
    else
      let entries =
        Sys.readdir root |> Array.to_list |> List.sort String.compare
      in
      List.concat_map
        (fun entry -> collect_ocaml_files (Filename.concat root entry))
        entries
  else if Filename.check_suffix root ".ml" || Filename.check_suffix root ".mli"
  then [ root ]
  else []

(** Reads the full byte contents of a file safely.
    @param path Filesystem path to read.
    @return [Ok contents] on success or [Error detail] on IO error. *)
let read_file_safe path =
  try
    let ic = open_in_bin path in
    let len = in_channel_length ic in
    let s = really_input_string ic len in
    close_in ic;
    Ok s
  with Sys_error msg -> Error msg

(** Counts unique [(file, line, col)] construct anchors across a violation list.
    @param vs Violation list to deduplicate.
    @return Number of distinct source locations with at least one violation. *)
let count_unique_anchors vs =
  let keys =
    List.map (fun v -> Printf.sprintf "%s:%d:%d" v.file v.line v.col) vs
    |> List.sort_uniq String.compare
  in
  List.length keys

(** Counts all documentable constructs in [content] by auditing a doc-stripped token stream.
    @param file Logical file path.
    @param content Raw OCaml source text.
    @return Total number of documentable constructs (at least [1] for the file header). *)
let count_documentable_items ~file content =
  let toks = lex_source content in
  let stripped = List.filter (fun t -> not (Int.equal t.cat c_doc)) toks in
  let item_vs = check_items ~file stripped in
  1 + count_unique_anchors item_vs

(** Computes documentation coverage statistics across file or directory paths.
    @param paths File or directory paths to scan recursively (defaults to [["lib"; "lib_ctypes"; "bin"; "tools"; "test"]] when empty).
    @return [Ok stats] on success or [Error detail] when a path is missing or unreadable. *)
let compute_stats paths =
  let roots =
    match paths with
    | [] ->
        List.filter Sys.file_exists
          [ "lib"; "lib_ctypes"; "bin"; "tools"; "test" ]
    | _ :: _ -> paths
  in
  let missing_roots =
    List.filter (fun r -> not (Sys.file_exists r)) roots
  in
  match missing_roots with
  | r :: _ -> Error ("Path does not exist: " ^ r)
  | [] ->
      let files = List.concat_map collect_ocaml_files roots in
      let has_files = match files with [] -> false | _ :: _ -> true in
      let rec loop fs total_acc viol_acc =
        match fs with
        | [] ->
            let violations = List.rev viol_acc in
            let has_viols =
              match violations with [] -> false | _ :: _ -> true
            in
            let total_items = Int.max 1 total_acc in
            let bad_items =
              if not has_viols then 0
              else Int.max 1 (Int.min total_items (count_unique_anchors violations))
            in
            let documented_items =
              if not has_files then 1 else Int.max 0 (total_items - bad_items)
            in
            let raw_pct =
              if not has_files then 100.0
              else
                100.0 *. float_of_int documented_items
                /. float_of_int total_items
            in
            let percentage =
              if has_viols then Float.min 99.99 raw_pct else raw_pct
            in
            Ok
              {
                files_checked = List.length files;
                total_items = (if has_files then total_items else 0);
                documented_items = (if has_files then documented_items else 0);
                violations;
                percentage;
              }
        | f :: rest -> (
            match read_file_safe f with
            | Error msg -> Error (f ^ ": " ^ msg)
            | Ok content ->
                let is_mli = Filename.check_suffix f ".mli" in
                let vs = check_source ~is_mli ~file:f content in
                let n_items = count_documentable_items ~file:f content in
                loop rest (total_acc + n_items) (List.rev_append vs viol_acc))
      in
      loop files 0 []

(** Audits a list of file or directory paths and returns an exit code ([0] on success, [1] on violations, [2] on usage/IO error).
    @param paths File or directory paths to scan recursively for [.ml] and [.mli] files.
    @return Process exit code. *)
let run paths =
  match compute_stats paths with
  | Error detail ->
      Printf.eprintf "[DOC-CHECK ERROR] %s\n%!" detail;
      2
  | Ok st -> (
      match st.violations with
      | [] ->
          Printf.printf
            "[DOC-CHECK PASS] 100.00%% doc coverage verified across %d file(s).\n%!"
            st.files_checked;
          0
      | _ :: _ ->
          List.iter
            (fun v ->
              Printf.eprintf "%s:%d:%d: [DOC-COVERAGE] %s\n%!" v.file v.line
                v.col v.message)
            st.violations;
          Printf.eprintf
            "[DOC-CHECK FAILED] %d documentation violation(s) across %d file(s) (%.2f%% doc coverage).\n%!"
            (List.length st.violations) st.files_checked st.percentage;
          1)
