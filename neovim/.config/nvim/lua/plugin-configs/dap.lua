vim.fn.sign_define("DapBreakpoint", { text = "", texthl = "DiagnosticSignError", linehl = "", numhl = "" })
vim.fn.sign_define("DapBreakpointRejected", { text = "", texthl = "DiagnosticSignError", linehl = "", numhl = "" })
vim.fn.sign_define("DapStopped", { text = "", texthl = "DiagnosticSignWarn", linehl = "Visual", numhl = "DiagnosticSignWarn" })
local dap = require("dap")
dap.adapters.nlua = function(callback, config)
  callback({ type = "server", host = config.host or "127.0.0.1", port = config.port or 8086 })
end
dap.configurations["lua"] = {
  {
    type = "nlua",
    request = "attach",
    name = "Attach to running Neovim instance",
  },
}
vim.keymap.set({ "n" }, "<leader>dal", function()
  require("osv").launch({ port = 8086 })
end, { desc = "Launch lua adapter" })
vim.keymap.set({ "n" }, "<leader>das", function()
  require("osv").stop()
end, { desc = "Stop lua adapter" })

local widgets = require("dap.ui.widgets")
vim.keymap.set("n", "<leader>dc", dap.continue, { desc = "Continue" })
vim.keymap.set("n", "<leader>dE", widgets.hover, { desc = "Eval expression" })
-- settings.lua drops "_" from 'iskeyword', which truncates <cexpr>: on `my_long_var`
-- it yields only `long`. Restore "_" while reading the expression.
local function cursor_expr()
  local saved = vim.bo.iskeyword
  vim.bo.iskeyword = saved .. ",_"
  local expr = vim.fn.expand("<cexpr>")
  vim.bo.iskeyword = saved
  return expr
end
vim.keymap.set("n", "<leader>de", function()
  require("dap-view").hover(cursor_expr())
end, { desc = "Dap view eval" })
vim.keymap.set("x", "<leader>de", function()
  require("dap-view").hover()
end, { desc = "Dap view eval selection" })
vim.keymap.set("n", "<leader>dw", function()
  require("dap-view").add_expr(cursor_expr())
end, { desc = "Watch expression" })
vim.keymap.set("n", "<leader>dt", function()
  require("dap-view").toggle(true)
end, { desc = "Toggle dap view" })
vim.keymap.set("n", "<leader>dv", function()
  widgets.centered_float(widgets.scopes)
end, { desc = "Scope variables widget" })
vim.keymap.set("n", "<leader>do", dap.step_over, { desc = "Step over" })
vim.keymap.set("n", "<leader>di", dap.step_into, { desc = "Step into" })
vim.keymap.set("n", "<leader>dO", dap.step_out, { desc = "Step out" })
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<leader>dB", function()
  dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "Conditional breakpoint" })
vim.keymap.set("n", "<leader>dp", function()
  dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
end, { desc = "Breakpoint with log" })
vim.keymap.set("n", "<leader>dr", function()
  require("dap-view").open()
  require("dap-view").jump_to_view("repl")
end, { desc = "Focus repl" })
vim.keymap.set("n", "<leader>dl", dap.run_last, { desc = "Run last debug configuration" })

-- Go adapter + configurations (formerly provided by leoluz/nvim-dap-go).
require("plugin-configs.dap-go")

-- Zig adapter + configurations (lldb-dap).
require("plugin-configs.dap-zig")

-- Disable, remove and search breakpoints.
require("plugin-configs.dap-breakpoints")
