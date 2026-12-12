require("otter").setup({
  -- nu isn't in otter's built-in extension map (nushell heredocs in Azure Pipelines)
  extensions = { nu = "nu" },
})

-- An injection can start mid-line after indentation: tree-sitter-bash starts heredoc_body
-- after the first line's leading whitespace. otter copies that first line without the
-- indentation, so min-indent trimming finds 0 and the other lines keep theirs. Positions on
-- that first line are then shifted by the indentation (hover/definition/diagnostics land in
-- the wrong column). Put the indentation back so the otter buffer matches the main buffer
-- column-for-column. Remove once fixed upstream.
local keeper = require("otter.keeper")
local extract_code_chunks = keeper.extract_code_chunks
keeper.extract_code_chunks = function(main_nr, ...)
  local chunks_by_lang = extract_code_chunks(main_nr, ...)
  for _, chunks in pairs(chunks_by_lang) do
    for _, chunk in ipairs(chunks) do
      local row, col = chunk.range.from[1], chunk.range.from[2]
      if col > 0 and chunk.leading_offset == 0 and #chunk.text > 0 then
        local prefix = (vim.api.nvim_buf_get_lines(main_nr, row, row + 1, false)[1] or ""):sub(1, col)
        if prefix:match("^%s+$") then
          chunk.text[1] = prefix .. chunk.text[1]
          chunk.range.from[2] = 0
        end
      end
    end
  end
  return chunks_by_lang
end

-- otter mirrors an otter buffer's diagnostics into the main buffer from DiagnosticChanged,
-- but uses only that event's diagnostics, i.e. one client's. With two clients on the same
-- otter buffer (nushell + nu_lint), whichever publishes last wipes the other's (usually
-- nushell's empty list erases nu_lint's). Same as otter/diagnostics.lua, except it mirrors
-- every namespace of the otter buffer. Remove once fixed upstream.
-- https://github.com/jmbuhr/otter.nvim/issues/202 (draft fix: PR #203)
require("otter.diagnostics").setup = function(main_nr)
  local raft = keeper.rafts[main_nr]
  local nss = {}
  for lang, bufnr in pairs(raft.buffers) do
    nss[bufnr] = vim.api.nvim_create_namespace("otter-lang-" .. lang)
  end
  raft.diagnostics_namespaces = nss

  local group = vim.api.nvim_create_augroup("OtterDiagnostics" .. main_nr, {})
  raft.diagnostics_group = group
  vim.api.nvim_create_autocmd("DiagnosticChanged", {
    group = group,
    callback = function(args)
      local ns = nss[args.buf]
      if not ns or not vim.api.nvim_buf_is_valid(main_nr) then
        return
      end
      local diags = {}
      for _, diag in ipairs(vim.diagnostic.get(args.buf)) do
        diag = vim.deepcopy(diag)
        diag.namespace, diag.bufnr = nil, nil
        if OtterConfig.handle_leading_whitespace then
          local offset = keeper.get_leading_offset(diag.lnum, main_nr)
          diag.col = diag.col + offset
          diag.end_col = (diag.end_col or diag.col) + offset
        end
        table.insert(diags, diag)
      end
      vim.diagnostic.reset(ns, main_nr)
      vim.diagnostic.set(ns, main_nr, diags, {})
    end,
  })
  vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
    buffer = main_nr,
    group = group,
    callback = function()
      vim.api.nvim_del_augroup_by_id(group)
    end,
  })
  vim.api.nvim_create_autocmd(OtterConfig.lsp.diagnostic_update_events, {
    buffer = main_nr,
    group = group,
    callback = function()
      keeper.sync_raft(main_nr)
    end,
  })
end
