vim.opt_local.foldmethod = "indent"

-- Bash LSP (bashls/shellcheck) inside Azure Pipelines `bash: |` / `inlineScript: |` blocks,
-- and nushell LSP (nushell, nu_lint) inside `nu ... <<'NU'` heredocs within them.
local bufnr = vim.api.nvim_get_current_buf()
if require("lsp.azure_pipelines").is_pipeline(bufnr) then
  vim.schedule(function()
    if vim.api.nvim_buf_is_valid(bufnr) then
      vim.api.nvim_buf_call(bufnr, function()
        require("otter").activate({ "bash", "nu" }, true, true)
      end)
    end
  end)
end
