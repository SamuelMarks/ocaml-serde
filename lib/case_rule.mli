(** Deterministic `@serde` identifier and wire-name case transformation rules. *)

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
val to_c_tag : t -> int32

(** Maps an integer `ocaml_serde_case_rule_t` C enumerator tag into {!t}.
    @param tag C integer tag.
    @return [Ok rule] or [Error Invalid_argument]. *)
val of_c_tag : int32 -> (t, Error.t) result

(** Parses a `@serde` case-rule string (["snake_case"], ["camelCase"], ["PascalCase"], etc.) via `cdd-c`.
    @param s Case-rule name string.
    @return [Ok rule] or [Error Invalid_argument]. *)
val of_string : string -> (t, Error.t) result

(** Returns the canonical `@serde` spelling of [rule] via `cdd-c`.
    @param rule Case transformation rule.
    @return Canonical rule name string. *)
val to_string : t -> string

(** Transforms [ident] according to [rule] via `cdd_serde_transform_case`.
    @param rule Case transformation rule.
    @param ident Input identifier string.
    @return [Ok transformed] or [Error Invalid_argument] / [Error Memory]. *)
val apply : t -> string -> (string, Error.t) result

(** Replaces every non-overlapping occurrence of non-empty [sub] with [by] in [input]
    using OCaml 5.5 [String.replace_all] and `cdd_serde_replace_str`.
    @param sub Non-empty substring pattern to match.
    @param by Replacement string.
    @param input Source string.
    @return [Ok rewritten] or [Error Invalid_argument] when [sub = ""]. *)
val replace_all : sub:string -> by:string -> string -> (string, Error.t) result

(** Tests equality of two {!t} rules.
    @param a First case rule.
    @param b Second case rule.
    @return [true] when identical. *)
val equal : t -> t -> bool

(** Pretty-prints [rule] onto [fmt].
    @param fmt Destination [Format.formatter].
    @param rule Case rule to print.
    @return [()]. *)
val pp : Format.formatter -> t -> unit
