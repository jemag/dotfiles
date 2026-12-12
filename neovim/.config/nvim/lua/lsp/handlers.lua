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
  -- local opts = { noremap = true, silent = true }
  local snacks = require("snacks")
  vim.keymap.set("n", "gD", snacks.picker.lsp_declarations, { desc = "Declaration", buffer = bufnr })
  vim.keymap.set("n", "gd", snacks.picker.lsp_definitions, { desc = "Definition", buffer = bufnr })
  vim.keymap.set("n", "K", function()vim.lsp.buf.hover({border = "single"}) end, { desc = "Hover", buffer = bufnr })
  vim.keymap.set("n", "grp", peek_definition, { desc = "Peek definition", buffer = bufnr })
  vim.keymap.set("n", "grr", snacks.picker.lsp_references, { desc = "References", buffer = bufnr })
  vim.keymap.set("n", "<leader>ls", "<cmd>lua vim.lsp.buf.signature_help()<CR>", { desc = "Signature help", buffer = bufnr })
  vim.keymap.set("i", "<C-q>", "<cmd>lua vim.lsp.buf.signature_help()<CR>", { desc = "Signature help", buffer = bufnr, silent = true })
  vim.keymap.set("n", "gri", snacks.picker.lsp_implementations, { desc = "Implementation", buffer = bufnr })
  vim.keymap.set("n", "grt", snacks.picker.lsp_type_definitions, { desc = "Type definition", buffer = bufnr })
  vim.keymap.set("n", "gO", snacks.picker.lsp_symbols, { desc = "Document Symbol", buffer = bufnr })
  vim.keymap.set("n", "<leader>lW", snacks.picker.lsp_workspace_symbols, { desc = "Workspace symbol", buffer = bufnr })
  vim.keymap.set("n", "gra", "<cmd>lua vim.lsp.buf.code_action()<CR>", { desc = "Code action", buffer = bufnr })
  vim.keymap.set("n", "grn", "<cmd>lua vim.lsp.buf.rename()<CR>", { desc = "Rename", buffer = bufnr })
  -- Default keybindg to show diagnostics is now <c-w>d
  vim.keymap.set(
    "n",
    "<leader>lc",
    '<cmd>lua vim.diagnostic.open_float(0, {scope="cursor"})<CR>',
    { desc = "Cursor diagnostics", buffer = bufnr }
  )

  vim.keymap.set("n", "\\I", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }))
  end, { desc = "Toggle inlay hints", silent = true })
  vim.keymap.set("n", "<leader>lq", "<cmd>lua vim.diagnostic.setqflist()<CR>", { desc = "Diagnostic to quickfix", buffer = bufnr })
  vim.keymap.set("n", "<leader>dc", "<cmd>lua require'dap'.continue()<CR>", { desc = "Continue", buffer = bufnr })
  vim.keymap.set("n", "<leader>dE", "<cmd>lua require('dap.ui.widgets').hover()<CR>", { desc = "Eval expression", buffer = bufnr })
  vim.keymap.set("n", "<leader>de", "<cmd>lua require('dapui').eval()<CR>", { desc = "Dap ui eval", buffer = bufnr })
  vim.keymap.set("n", "<leader>dt", "<cmd>lua require('dapui').toggle({reset = true})<CR>", { desc = "Toggle dap ui", buffer = bufnr })
  vim.keymap.set(
    "n",
    "<leader>dv",
    "<cmd>lua local widgets=require'dap.ui.widgets';widgets.centered_float(widgets.scopes)<CR>",
    { desc = "Scope variables widget", buffer = bufnr }
  )
  vim.keymap.set("n", "<leader>do", "<cmd>lua require'dap'.step_over()<CR>", { desc = "Step over", buffer = bufnr })
  vim.keymap.set("n", "<leader>di", "<cmd>lua require'dap'.step_into()<CR>", { desc = "Step into", buffer = bufnr })
  vim.keymap.set("n", "<leader>dO", "<cmd>lua require'dap'.step_out()<CR>", { desc = "Step out", buffer = bufnr })
  vim.keymap.set("n", "<leader>db", "<cmd>lua require'dap'.toggle_breakpoint()<CR>", { desc = "Toggle breakpoint", buffer = bufnr })
  vim.keymap.set(
    "n",
    "<leader>dB",
    "<cmd>lua require'dap'.set_breakpoint(vim.fn.input('Breakpoint condition: '))<CR>",
    { desc = "Conditional breakpoint", buffer = bufnr }
  )
  vim.keymap.set(
    "n",
    "<leader>dp",
    "<cmd>lua require'dap'.set_breakpoint(nil, nil, vim.fn.input('Log point message: '))<CR>",
    { desc = "Breakpoint with log", buffer = bufnr }
  )
  vim.keymap.set("n", "<leader>dr", "<cmd>lua require'dap'.repl.toggle()<CR>", { desc = "Toggle repl", buffer = bufnr })
  vim.keymap.set("n", "<leader>dl", "<cmd>lua require'dap'.repl.run_last()<CR>", { desc = "Repl run last", buffer = bufnr })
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
