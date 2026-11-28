(** Deterministic `@serde` identifier and wire-name case transformation rules. *)

open Result_syntax

(** Closed algebraic sum of all 10 `cdd-c` `@serde(rename_all = ...)` case rules. *)
type t =
  | None_  (** Preserve original identifier verbatim ([none]). *)
  | Lowercase  (** Transform words to [lowercase]. *)
  | Uppercase  (** Transform words to [UPPERCASE]. *)
  | Pascal_case  (** Transform words to [PascalCase]. *)
  | Camel_case  (** Transform words to [camelCase]. *)
  | Snake_case  (** Transform words to [snake_case]. *)
  | Screaming_snake_case  (** Transform words to [SCREAMING_SNAKE_CASE]. *)
  | Kebab_case  (** Transform words to [kebab-case]. *)
  | Screaming_kebab_case  (** Transform words to [SCREAMING-KEBAB-CASE]. *)
  | Train_case  (** Transform words to [Train-Case]. *)

(** Maps {!t} to its integer `ocaml_serde_case_rule_t` C enumerator tag.
    @param rule Case transformation rule.
    @return C integer tag ([0l..9l]). *)
let to_c_tag (rule : t) : int32 =
  let module CR = Raw_ffi.Ocaml_serde_case_rule in
  let n =
    match rule with
    | None_ -> CR.ocaml_serde_case_none
    | Lowercase -> CR.ocaml_serde_case_lowercase
    | Uppercase -> CR.ocaml_serde_case_uppercase
    | Pascal_case -> CR.ocaml_serde_case_pascal_case
    | Camel_case -> CR.ocaml_serde_case_camel_case
    | Snake_case -> CR.ocaml_serde_case_snake_case
    | Screaming_snake_case -> CR.ocaml_serde_case_screaming_snake_case
    | Kebab_case -> CR.ocaml_serde_case_kebab_case
    | Screaming_kebab_case -> CR.ocaml_serde_case_screaming_kebab_case
    | Train_case -> CR.ocaml_serde_case_train_case
  in
  Int32.of_int n

(** Maps an integer `ocaml_serde_case_rule_t` C enumerator tag into {!t}.
    @param tag C integer tag.
    @return [Ok rule] or [Error Invalid_argument]. *)
let of_c_tag (tag : int32) : (t, Error.t) result =
  let module CR = Raw_ffi.Ocaml_serde_case_rule in
  let n = Int32.to_int tag in
  if Int.equal n CR.ocaml_serde_case_none then Ok None_
  else if Int.equal n CR.ocaml_serde_case_lowercase then Ok Lowercase
  else if Int.equal n CR.ocaml_serde_case_uppercase then Ok Uppercase
  else if Int.equal n CR.ocaml_serde_case_pascal_case then Ok Pascal_case
  else if Int.equal n CR.ocaml_serde_case_camel_case then Ok Camel_case
  else if Int.equal n CR.ocaml_serde_case_snake_case then Ok Snake_case
  else if Int.equal n CR.ocaml_serde_case_screaming_snake_case then
    Ok Screaming_snake_case
  else if Int.equal n CR.ocaml_serde_case_kebab_case then Ok Kebab_case
  else if Int.equal n CR.ocaml_serde_case_screaming_kebab_case then
    Ok Screaming_kebab_case
  else if Int.equal n CR.ocaml_serde_case_train_case then Ok Train_case
  else
    Error
      (Error.make Error.Invalid_argument
         ("Out-of-range ocaml_serde_case_rule tag: " ^ Int32.to_string tag))

(** Parses a `@serde` case-rule string (["snake_case"], ["camelCase"], ["PascalCase"], etc.) via `cdd-c`.
    @param s Case-rule name string.
    @return [Ok rule] or [Error Invalid_argument]. *)
let of_string (s : string) : (t, Error.t) result =
  if String.contains s '\x00' then
    Error
      (Error.make Error.Invalid_argument
         "Case rule string contains embedded NUL")
  else
    let* tag =
      Error.lift_ffi ~detail:("Unknown case rule `" ^ s ^ "`")
        (Raw_ffi.ocaml_serde_case_parse s)
    in
    of_c_tag tag

(** Returns the canonical `@serde` spelling of [rule] via `cdd-c`.
    @param rule Case transformation rule.
    @return Canonical rule name string. *)
let to_string (rule : t) : string =
  Result.value ~default:"" (Raw_ffi.ocaml_serde_case_to_string (to_c_tag rule))

(** Transforms [ident] according to [rule] via `cdd_serde_transform_case`.
    @param rule Case transformation rule.
    @param ident Input identifier string.
    @return [Ok transformed] or [Error Invalid_argument] / [Error Memory]. *)
let apply (rule : t) (ident : string) : (string, Error.t) result =
  if String.contains ident '\x00' then
    Error
      (Error.make Error.Invalid_argument
         "Identifier contains embedded NUL byte")
  else
    Error.lift_ffi (Raw_ffi.ocaml_serde_case_transform ident (to_c_tag rule))

(** Replaces every non-overlapping occurrence of non-empty [sub] with [by] in [input]
    using OCaml 5.5 [String.replace_all] and `cdd_serde_replace_str`.
    @param sub Non-empty substring pattern to match.
    @param by Replacement string.
    @param input Source string.
    @return [Ok rewritten] or [Error Invalid_argument] when [sub = ""]. *)
let replace_all ~(sub : string) ~(by : string) (input : string) :
    (string, Error.t) result =
  if Int.equal (String.length sub) 0 then
    Error
      (Error.make Error.Invalid_argument
         "Case_rule.replace_all requires a non-empty `sub` pattern")
  else if
    String.contains sub '\x00'
    || String.contains by '\x00'
    || String.contains input '\x00'
  then Ok (String.replace_all ~sub ~by input)
  else Error.lift_ffi (Raw_ffi.ocaml_serde_str_replace input sub by)

(** Tests equality of two {!t} rules.
    @param a First case rule.
    @param b Second case rule.
    @return [true] when identical. *)
let equal (a : t) (b : t) : bool = Int32.equal (to_c_tag a) (to_c_tag b)

(** Pretty-prints [rule] onto [fmt].
    @param fmt Destination [Format.formatter].
    @param rule Case rule to print.
    @return [()]. *)
let pp (fmt : Format.formatter) (rule : t) : unit =
  Format.pp_print_string fmt (to_string rule)
