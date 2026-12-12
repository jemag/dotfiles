local M = {}
local function peek_definition()
  local params = vim.lsp.util.make_position_params(0, "utf-8")
  return vim.lsp.buf_request(0, "textDocument/definition", params, function(_, result)
    if result == nil or vim.tbl_isempty(result) then
      return nil
    end
    vim.lsp.util.preview_location(result[1])
  end)
end

local function map_keys(client, bufnr)
  local snacks = require("snacks")
  vim.keymap.set("n", "gD", snacks.picker.lsp_declarations, { desc = "Declaration", buffer = bufnr })
  vim.keymap.set("n", "gd", snacks.picker.lsp_definitions, { desc = "Definition", buffer = bufnr })
  vim.keymap.set("n", "K", function()vim.lsp.buf.hover({border = "single"}) end, { desc = "Hover", buffer = bufnr })
  vim.keymap.set("n", "grp", peek_definition, { desc = "Peek definition", buffer = bufnr })
  vim.keymap.set("n", "grr", snacks.picker.lsp_references, { desc = "References", buffer = bufnr })
  vim.keymap.set("n", "<leader>ls", vim.lsp.buf.signature_help, { desc = "Signature help", buffer = bufnr })
  vim.keymap.set("i", "<C-q>", vim.lsp.buf.signature_help, { desc = "Signature help", buffer = bufnr })
  vim.keymap.set("n", "gri", snacks.picker.lsp_implementations, { desc = "Implementation", buffer = bufnr })
  vim.keymap.set("n", "grt", snacks.picker.lsp_type_definitions, { desc = "Type definition", buffer = bufnr })
  vim.keymap.set("n", "gO", snacks.picker.lsp_symbols, { desc = "Document Symbol", buffer = bufnr })
  vim.keymap.set("n", "<leader>lW", snacks.picker.lsp_workspace_symbols, { desc = "Workspace symbol", buffer = bufnr })
  vim.keymap.set("n", "gra", vim.lsp.buf.code_action, { desc = "Code action", buffer = bufnr })
  vim.keymap.set("n", "grn", vim.lsp.buf.rename, { desc = "Rename", buffer = bufnr })
  -- Default keybind to show diagnostics is now <c-w>d
  vim.keymap.set("n", "<leader>lc", function()
    vim.diagnostic.open_float({ scope = "cursor" })
  end, { desc = "Cursor diagnostics", buffer = bufnr })
  vim.keymap.set("n", "<leader>lq", vim.diagnostic.setqflist, { desc = "Diagnostic to quickfix", buffer = bufnr })
end

M.on_attach = function(client, bufnr)
  map_keys(client, bufnr)
  if client.name == "jdtls" then
    require("jdtls").setup_dap({ hotcodereplace = "auto" })
    require("jdtls").setup.add_commands()
    -- Auto-detect main and setup dap config
    require("jdtls.dap").setup_dap_main_class_configs()
  end
  if client.name == "lua_ls" then
    client.server_capabilities.documentFormattingProvider = false
    client.server_capabilities.documentRangeFormattingProvider = false
  end
  if client.server_capabilities.inlayHintProvider then
    vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
  end
end

local function getCapabilities()
  local capabilities = require("blink.cmp").get_lsp_capabilities(vim.lsp.protocol.make_client_capabilities())
  return capabilities
end

M.capabilities = getCapabilities()

return M
