;; TODO: remove this override once rainbow-delimiters.nvim and refactoring.nvim update their
;; vim queries for the newer tree-sitter-vim grammar (`dictionnary` -> `dictionary`, real
;; `parenthesized_expression` nodes instead of loose "(" ")" tokens, ...).
;; Replaces rainbow-delimiters.nvim@65734f7's query entirely, so upstream changes are
;; ignored while this exists.
;; Check: grep -r dictionnary ~/.local/share/nvim/lazy/{rainbow-delimiters,refactoring}.nvim/queries/vim

(list
  "[" @delimiter
  "]" @delimiter) @container

(dictionary
  "{" @delimiter
  (dictionary_entry
    ":" @delimiter)?
  "}" @delimiter) @container

(literal_dictionary
  "#{" @delimiter
  "}" @delimiter) @container

(call_expression
  "(" @delimiter
  ")" @delimiter) @container

(parenthesized_expression
  "(" @delimiter
  ")" @delimiter) @container
