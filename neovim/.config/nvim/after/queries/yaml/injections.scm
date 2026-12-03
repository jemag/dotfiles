; extends

; Azure DevOps Pipelines
;   - bash: |            (Bash shortcut step)
;   inputs:
;     inlineScript: |    (AzureCLI@2)
; `script:` (Bash@3 inline / `- script:` step) is already handled by nvim-treesitter's query.
(block_mapping_pair
  key: (flow_node) @_key
  (#any-of? @_key "bash" "inlineScript")
  value: (block_node
    (block_scalar) @injection.content
    (#set! injection.language "bash")
    (#offset! @injection.content 0 1 0 0)))

(block_mapping_pair
  key: (flow_node) @_key
  (#any-of? @_key "bash" "inlineScript")
  value: (flow_node
    (plain_scalar
      (string_scalar) @injection.content)
    (#set! injection.language "bash")))
