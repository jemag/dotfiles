; extends

; jq programs: every single-quoted argument of `jq`
;   jq -n '...'            jq -c --arg k "$v" '.a // empty' "$f"
((command
  name: (command_name) @_cmd
  argument: (raw_string) @injection.content)
  (#eq? @_cmd "jq")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.language "jq"))

; jq programs kept in a variable, named *_JQ by convention
;   SET_ROOT_JQ='...'      local filter_jq='...'
((variable_assignment
  name: (variable_name) @_name
  value: (raw_string) @injection.content)
  (#lua-match? @_name "[Jj][Qq]$")
  (#offset! @injection.content 0 1 0 -1)
  (#set! injection.language "jq"))
