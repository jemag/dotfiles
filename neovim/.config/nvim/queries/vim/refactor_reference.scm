;; TODO: remove this override once rainbow-delimiters.nvim and refactoring.nvim update their
;; vim queries for the newer tree-sitter-vim grammar. Ported from refactoring.nvim@6eb1eaf:
;;   dictionnary_entry -> dictionary_entry, (argument) -> scoped_identifier (a:x),
;;   list_assignment -> let left: (list), for_loop iter: -> iterable:,
;;   unlet/return/echo/echomsg statements -> generic (command) filtered by name.
;; It shadows the plugin's file entirely, so upstream changes are ignored while this exists.
;; Check: grep -r dictionnary ~/.local/share/nvim/lazy/{rainbow-delimiters,refactoring}.nvim/queries/vim

(parameters
  (identifier) @reference.identifier
  (#set! declaration))

(parameters
  (default_parameter
    (identifier) @reference.identifier)
  (#set! declaration))

(let_statement
  (identifier) @reference.identifier
  (#set! reference_type write)
  (#set! declaration))

(let_statement
  [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type write)
  (#set! declaration)
  (#set! field))

(let_statement
  left: (list
    (identifier) @reference.identifier)
  (#set! reference_type write)
  (#set! declaration))

(let_statement
  left: (list
    [
      (scoped_identifier)
    ] @reference.identifier)
  (#set! reference_type write)
  (#set! declaration)
  (#set! field))

(binary_operation
  (identifier) @reference.identifier
  (#set! reference_type read))

(binary_operation
  [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! field))

(unary_operation
  (identifier) @reference.identifier
  (#set! reference_type read))

(unary_operation
  [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! field))

(if_statement
  (identifier) @reference.identifier
  (#set! reference_type read))

(if_statement
  [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! field))

(call_expression
  (identifier) @reference.identifier
  (#set! reference_type read)
  (#set! function_call_identifier))

(call_expression
  [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! function_call_identifier)
  (#set! field))

(field_expression
  value: (identifier) @reference.identifier
  (#set! reference_type read))

(field_expression
  value: [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! field))

(dictionary_entry
  (identifier) @reference.identifier
  (#set! reference_type read))

(dictionary_entry
  [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! field))

(index_expression
  (identifier) @reference.identifier
  (#set! reference_type read))

(index_expression
  [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! field))

(for_loop
  variable: (identifier) @reference.identifier
  (#set! reference_type write)
  (#set! declaration))

(for_loop
  variable: [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type write)
  (#set! declaration)
  (#set! field))

(for_loop
  iterable: (identifier) @reference.identifier
  (#set! reference_type read))

(for_loop
  iterable: [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! field))

(while_loop
  condition: (identifier) @reference.identifier
  (#set! reference_type read))

(while_loop
  condition: [
    (scoped_identifier)
  ] @reference.identifier
  (#set! reference_type read)
  (#set! field))

(function_declaration
  name: (identifier) @reference.identifier
  (#set! declaration))

(function_declaration
  name: [
    (scoped_identifier)
  ] @reference.identifier
  (#set! declaration)
  (#set! field))

; unlet/return/echo/echomsg are generic commands in the new grammar
(command
  name: (command_name) @_cmd
  (identifier) @reference.identifier
  (#any-of? @_cmd "unlet" "unl" "return" "retu" "echo" "ec" "echomsg" "echom")
  (#set! reference_type read))

(command
  name: (command_name) @_cmd
  (scoped_identifier) @reference.identifier
  (#any-of? @_cmd "unlet" "unl" "return" "retu" "echo" "ec" "echomsg" "echom")
  (#set! reference_type read)
  (#set! field))
