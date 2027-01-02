local utils = require("utils")
local filter_windows = utils.filter_windows

for _, key in ipairs({ "i", "a" }) do
  vim.keymap.set("n", key, function()
    return (vim.fn.getline(".") == "" and vim.bo.buftype ~= "terminal") and '"_cc' or key
  end, { expr = true, desc = "Enter insert mode with proper indent" })
end

vim.keymap.set("n", "vil", "^vg_", { desc = "Visual inner line" })

vim.keymap.set("n", "<leader>x", "<cmd>.lua<CR>", { desc = "Execute the current line" })
vim.keymap.set("n", "<leader><leader>x", "<cmd>source %<CR>", { desc = "Execute the current file" })

-- Continuous horizontal scrolling: keep pressing h/l/H/L after the first z<key>
local function horizontal_scroll_mode(c)
  if vim.wo.wrap then
    return
  end
  while vim.tbl_contains({ "h", "l", "H", "L" }, c) do
    vim.cmd("normal! z" .. c)
    vim.cmd.redraw()
    vim.api.nvim_echo({ { "-- Horizontal scrolling mode (h/l/H/L)", "Title" } }, false, {})
    c = vim.fn.getcharstr()
  end
  vim.api.nvim_echo({ { "" } }, false, {})
  vim.cmd.redraw()
end
for key, desc in pairs({
  h = "Left scroll",
  l = "Right scroll",
  H = "Left half-screen scroll",
  L = "Right half-screen scroll",
}) do
  vim.keymap.set("n", "z" .. key, function()
    horizontal_scroll_mode(key)
  end, { desc = desc })
end
vim.keymap.set({ "n", "x" }, "<cr>", "<nop>", { desc = "disable <cr> in normal and visual mode" })
-- centering cursor
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Scroll half down with cursor centered" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Scroll half up with cursor centered" })
vim.keymap.set("n", "<C-f>", "<C-f>zz", { desc = "Scroll full page down with cursor centered" })
vim.keymap.set("n", "<C-b>", "<C-b>zz", { desc = "Scroll full page up with cursor centered" })
vim.keymap.set("n", "<C-t>", "<C-t>zz", { desc = "Scroll full page up with cursor centered" })
vim.keymap.set("n", "n", "nzzzv", { desc = "Next search match centered and unfolded" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search match centered and unfolded" })

vim.keymap.set({ "n", "x" }, "c", '"_c', { desc = "c without yank" })
vim.keymap.set({ "n", "x" }, "C", '"_C', { desc = "C without yank" })
vim.keymap.set({ "n", "x" }, "x", '"_x', { desc = "x without yank" })
vim.keymap.set({ "n", "x" }, "X", '"_X', { desc = "X without yank" })

vim.keymap.set("n", "<c-w>]", function()
  vim.cmd("vsplit")
  vim.lsp.buf.definition()
end, { desc = "Open definition in vsplit" })

vim.keymap.set("n", "gm", function()
  if vim.v.count == 0 then
    vim.api.nvim_feedkeys("^", "n", false)
  else
    vim.api.nvim_feedkeys(vim.v.count * 10 .. "gM", "n", false)
  end
end, { silent = true, desc = "Go to % of current line" })
vim.keymap.set("n", "R", '"_d', { silent = true, desc = "Delete without register" })

local window_nav = require("window-nav")
for key, name in pairs({ h = "Left", j = "Down", k = "Up", l = "Right" }) do
  vim.keymap.set({ "n", "t" }, "<C-" .. key .. ">", function()
    window_nav.move(key)
  end, { desc = name .. " pane" })
  vim.keymap.set("n", "<C-" .. name .. ">", function()
    window_nav.resize(key)
  end, { desc = "Resize " .. name:lower() })
end

-- Stand-in for the default <C-l> (taken by window-nav): clears search hl and multicursors,
-- updates diffs, redraws. Based on CTRL-L-default in vim/_core/defaults.lua. gQ restores cursors.
-- Also clears sj.nvim's extmarks: :nohlsearch can't, and sj strands them if it errors mid-search.
local clear_hl = "nohlsearch"
  .. [[<Bar>call nvim_buf_clear_namespace(0, nvim_create_namespace("nvim.multicursor"), 0, -1)]]
  .. [[<Bar>call nvim_buf_clear_namespace(0, nvim_create_namespace("SJ"), 0, -1)]]
vim.keymap.set(
  "n",
  "<C-x>",
  "<Cmd>" .. clear_hl .. "<Bar>diffupdate<Bar>normal! <C-L><CR>",
  { desc = "Clear hl/multicursors, redraw" }
)
vim.keymap.set("x", "<C-x>", "<Cmd>" .. clear_hl .. "<CR><Esc>", { desc = "Clear hl/multicursors, leave Visual" })
vim.keymap.set("i", "jk", "<esc>", { silent = true, desc = "Escape" })

vim.keymap.set("n", "<c-i>", "<c-i>")

-- frees up <c-a> and <c-x> for other uses
vim.keymap.set({ "n" }, "+", "<C-a>", { desc = "Increment" })
vim.keymap.set({ "n" }, "-", "<C-x>", { desc = "Decrement" })
vim.keymap.set({ "x" }, "+", "<C-a>gv", { desc = "Increment" })
vim.keymap.set({ "x" }, "-", "<C-x>gv", { desc = "Decrement" })

vim.keymap.set("n", "<Right>", "<cmd>lopen<cr>", { silent = true, desc = "Opoen location list" })
vim.keymap.set("n", "<Left>", "<cmd>lclose<cr>", { silent = true, desc = "Close location list" })
vim.keymap.set("n", "<Up>", "<cmd>copen<cr>", { silent = true, desc = "Open quickfix" })
vim.keymap.set("n", "<Down>", "<cmd>cclose<cr>", { silent = true, desc = "Close quickfix" })

vim.keymap.set("i", "<C-u>", "<C-g>u<C-u>", { silent = true, desc = "Delete before cursor" })
vim.keymap.set({ "n", "x" }, "j", [[v:count == 0 ? 'gj' : 'j']], { expr = true, silent = true, desc = "Visual j" })
vim.keymap.set({ "n", "x" }, "k", [[v:count == 0 ? 'gk' : 'k']], { expr = true, silent = true, desc = "Visual k" })
vim.keymap.set({ "n", "x" }, "gj", "j", { silent = true, desc = "Normal j" })
vim.keymap.set({ "n", "x" }, "gk", "k", { silent = true, desc = "Normal k" })

vim.keymap.set("n", "J", "mzJ`z", { desc = "Keep cursor in the same position while joining lines" })
vim.keymap.set("x", "J", ":m '>+1<CR>gv=gv", { desc = "Shift selection down" })
vim.keymap.set("x", "K", ":m '<-2<CR>gv=gv", { desc = "Shift selection up" })

vim.keymap.set("x", "<", "<gv", { silent = true, desc = "Indent and keep selection" })
vim.keymap.set("x", ">", ">gv", { silent = true, desc = "Indent and keep selection" })

vim.keymap.set("n", "<c-g>", "1<c-g>", { silent = true, desc = "Full path to current buffer" })

-- refactoring keybinds
vim.keymap.set("n", "<leader>rc", "<cmd>let @/='\\<'.expand('<cword>').'\\>'<cr>cgn", { desc = "Cgn current word" })
vim.keymap.set("x", "<leader>rc", '"sy:let @/=@s<CR>cgn', { desc = "Cgn current word" })
vim.keymap.set("n", "<leader>rs", ":%s/<c-r><c-w>//<Left>", { desc = "Replace word in file" })
vim.keymap.set("x", "<leader>rs", '"sy:%s/<C-r>s//<Left>', { desc = "Replace word in file" })

vim.keymap.set({ "n", "x" }, "<localleader>yj", ":YamlToJson<cr>", { desc = "Convert YAML to JSON" })
vim.keymap.set({ "n", "x" }, "<localleader>jy", ":JsonToYaml<cr>", { desc = "Convert JSON to YAML" })

-- Neovim 0.13: Q now toggles a multicursor. Replay the last recorded macro with <C-q>.
vim.keymap.set("n", "<C-q>", function()
  local reg = vim.fn.reg_recorded()
  return reg == "" and "" or ("@" .. reg)
end, { expr = true, desc = "Replay last recorded macro" })

-- Apply the last recorded macro to every line of the visual selection.
local function apply_macro_visual()
  local reg = vim.fn.reg_recorded()
  if reg == "" then
    return
  end
  local first = math.min(vim.fn.line("v"), vim.fn.line("."))
  local last = math.max(vim.fn.line("v"), vim.fn.line("."))
  vim.cmd(("%d,%dnormal! @%s"):format(first, last, reg))
end
vim.keymap.set("x", "<C-q>", apply_macro_visual, { desc = "Apply last recorded macro over visual selection" })

vim.keymap.set({ "n", "x" }, ")", "]", { remap = true, desc = "Remap opening parenthesis to bracket" })
vim.keymap.set({ "n", "x" }, "(", "[", { remap = true, desc = "Remap closing parenthesis to bracket" })
--  Reselect latest changed, put, or yanked text
vim.keymap.set("n", "gV", '"`[" . strpart(getregtype(), 0, 1) . "`]"', { expr = true, desc = "Visually select changed text" })
-- Search inside visually highlighted text. Use `silent = false` for it to
-- make effect immediately.
vim.keymap.set("x", "g/", "<esc>/\\%V", { silent = false, desc = "Search inside visual selection" })
-- Search visually selected text (slightly better than builtins in Neovim>=0.8)
vim.keymap.set("x", "*", [[y/\V<C-R>=escape(@", '/\')<CR><CR>]])
vim.keymap.set("x", "#", [[y?\V<C-R>=escape(@", '?\')<CR><CR>]])
vim.keymap.set(
  "n",
  "<cr>o",
  '<cmd>call append(line("."),   repeat([""], v:count1))<CR>',
  { silent = true, desc = "Append line underneath" }
)
vim.keymap.set(
  "n",
  "<cr>O",
  '<cmd>call append(line(".")-1, repeat([""], v:count1))<CR>',
  { silent = true, desc = "Append line above" }
)

vim.keymap.set("n", "<localleader>tM", "<cmd>messages<cr>", { silent = true, desc = "Messages" })

vim.keymap.set("i", "<c-w>", "<c-s-w>")

vim.keymap.set("c", "<esc>", "<c-c>", { desc = "Esc as ctrl-c in command mode" })

vim.keymap.set("n", "<c-w>z", "<c-w>_<c-w>|", { desc = "Zoom current window" })
vim.keymap.set("t", "<c-x>", [[<C-\><C-n><esc><cr>]], { silent = true, desc = "Normal mode" })

vim.keymap.set("x", "<cr>y", '"+y', { silent = true, desc = "Yank +reg" })
vim.keymap.set("n", "<cr>Y", '"+yg_', { silent = true, desc = "Yank end of line +reg" })
vim.keymap.set("n", "<cr>y", '"+y', { silent = true, desc = "Yank +reg" })
vim.keymap.set("n", "<cr>yy", '"+yy', { silent = true, desc = "Yank whole line +reg" })

vim.keymap.set("x", "<cr>c", '"+c', { silent = true, desc = "Change +reg" })
vim.keymap.set("n", "<cr>C", '"+cg_', { silent = true, desc = "Change end of line +reg" })
vim.keymap.set("n", "<cr>c", '"+c', { silent = true, desc = "Change +reg" })
vim.keymap.set("n", "<cr>cc", '"+cc', { silent = true, desc = "Change whole line +reg" })

vim.keymap.set("x", "<cr>d", '"+d', { silent = true, desc = "Delete +reg" })
vim.keymap.set("n", "<cr>D", '"+dg_', { silent = true, desc = "Delete end of line +reg" })
vim.keymap.set("n", "<cr>d", '"+d', { silent = true, desc = "Delete +reg" })
vim.keymap.set("n", "<cr>dd", '"+dd', { silent = true, desc = "Delete whole line +reg" })

vim.keymap.set("n", "<cr>p", '"+p', { silent = true, desc = "Paste after +reg" })
vim.keymap.set("n", "<cr>P", '"+P', { silent = true, desc = "Paste before +reg" })
vim.keymap.set("x", "<cr>p", '"+p', { silent = true, desc = "Paste after +reg" })
vim.keymap.set("x", "<cr>P", '"+P', { silent = true, desc = "Paste before +reg" })

local function copy_path(modifier, label)
  local path = vim.fn.expand(modifier)
  if path == "" then
    vim.notify("Buffer has no file path", vim.log.levels.WARN)
    return
  end
  vim.fn.setreg("+", path)
  vim.notify("Copied " .. label .. " path: " .. path)
end
vim.keymap.set("n", "<leader>bY", function()
  copy_path("%:.", "relative")
end, { desc = "Yank relative path" })
vim.keymap.set("n", "<leader>by", function()
  copy_path("%:p", "absolute")
end, { desc = "Yank absolute path" })

vim.keymap.set({ "n", "x" }, "<localleader>nW", "<cmd>e ~/working-memory.md<cr>", { desc = "Working memory" })

vim.keymap.set({ "n", "x" }, "<leader>1", "<cmd>tabn 1<cr>", { desc = "Tab 1" })
vim.keymap.set({ "n", "x" }, "<leader>2", "<cmd>tabn 2<cr>", { desc = "Tab 2" })
vim.keymap.set({ "n", "x" }, "<leader>3", "<cmd>tabn 3<cr>", { desc = "Tab 3" })
vim.keymap.set({ "n", "x" }, "<leader>4", "<cmd>tabn 4<cr>", { desc = "Tab 4" })
vim.keymap.set({ "n", "x" }, "<leader>5", "<cmd>tabn 5<cr>", { desc = "Tab 5" })
vim.keymap.set({ "n", "x" }, "<leader>6", "<cmd>tabn 6<cr>", { desc = "Tab 6" })
vim.keymap.set({ "n", "x" }, "<leader>7", "<cmd>tabn 7<cr>", { desc = "Tab 7" })
vim.keymap.set({ "n", "x" }, "<leader>8", "<cmd>tabn 8<cr>", { desc = "Tab 8" })
vim.keymap.set({ "n", "x" }, "<leader>9", "<cmd>tabn 9<cr>", { desc = "Tab 9" })
vim.keymap.set({ "n", "x" }, "<leader>0", "<cmd>tabn 10<cr>", { desc = "Tab 10" })

vim.keymap.set({ "n", "x" }, "]t", function()
  vim.cmd.tabnext()
end, { desc = "Next tab" })
vim.keymap.set({ "n", "x" }, "[t", function()
  vim.cmd.tabprevious()
end, { desc = "Previous tab" })
vim.keymap.set("n", "<leader>wt", "<cmd>tabclose<CR>", { desc = "Close tab" })
vim.keymap.set("n", "<leader>wn", "<cmd>tabnew<CR>", { desc = "New tab" })
vim.keymap.set("n", "<localleader>tr", "<cmd>set number! norelativenumber!<cr>", { desc = "Hybrid line numbers" })

-- Toggle options
vim.keymap.set(
  "n",
  "\\b",
  '<Cmd>lua vim.o.bg = vim.o.bg == "dark" and "light" or "dark"; print(vim.o.bg)<CR>',
  { desc = "Toggle 'background'" }
)
vim.keymap.set("n", "\\c", "<Cmd>setlocal cursorline! cursorline?<CR>", { desc = "Toggle 'cursorline'" })
vim.keymap.set("n", "\\C", "<Cmd>setlocal cursorcolumn! cursorcolumn?<CR>", { desc = "Toggle 'cursorcolumn'" })
vim.keymap.set("n", "\\d", function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = "Toggle diagnostic" })
vim.keymap.set("n", "\\t", function()
  vim.o.showtabline = vim.o.showtabline == 0 and 2 or 0
end, { desc = "Toggle tabline" })
vim.keymap.set("n", "\\I", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }))
end, { desc = "Toggle inlay hints" })
vim.keymap.set(
  "n",
  "\\h",
  '<Cmd>let v:hlsearch = 1 - v:hlsearch | echo (v:hlsearch ? "  " : "no") . "hlsearch"<CR>',
  { desc = "Toggle search highlight" }
)
vim.keymap.set("n", "\\i", "<Cmd>setlocal ignorecase! ignorecase?<CR>", { desc = "Toggle 'ignorecase'" })
vim.keymap.set("n", "\\l", "<Cmd>setlocal list! list?<CR>", { desc = "Toggle 'list'" })
vim.keymap.set("n", "\\n", "<Cmd>setlocal number! number?<CR>", { desc = "Toggle 'number'" })
vim.keymap.set("n", "\\r", "<Cmd>setlocal relativenumber! relativenumber?<CR>", { desc = "Toggle 'relativenumber'" })
vim.keymap.set("n", "\\s", "<Cmd>setlocal spell! spell?<CR>", { desc = "Toggle 'spell'" })
vim.keymap.set("n", "\\w", function()
  utils.windo_restore_win("set wrap")
end, { desc = "Set 'wrap'" })
vim.keymap.set("n", "\\W", function()
  utils.windo_restore_win("set nowrap")
end, { desc = "Set 'nowrap'" })

--- Get list of active buffeers from current list of windows
---@param windows number[]
---@return number[]
local function get_shown_buffers(windows)
  local buf_numbers = {}
  for _, win in ipairs(windows) do
    local buf = vim.api.nvim_win_get_buf(win)
    local bufinfo = vim.fn.getbufinfo(buf)[1]
    if bufinfo.hidden == 0 and bufinfo.listed == 1 then
      buf_numbers[#buf_numbers + 1] = buf
    end
  end
  return buf_numbers
end

-- Diffs between current windows
vim.keymap.set("n", "<localleader>md", function()
  local windows = vim.api.nvim_list_wins()
  local buf_numbers = get_shown_buffers(windows)
  if #buf_numbers == 2 then
    vim.cmd.tabnew(vim.fn.getbufinfo(buf_numbers[1])[1].name)
    vim.cmd("vertical diffsplit " .. vim.fn.getbufinfo(buf_numbers[2])[1].name)
    vim.cmd.normal({ args = { "gg" }, bang = true })
  else
    local first_win = require("snacks").picker.util.pick_win({ filter = filter_windows })
    if first_win == nil then
      return
    end
    local second_win = require("snacks").picker.util.pick_win({ filter = filter_windows })
    if second_win == nil then
      return
    end
    local first_bufnumber = vim.api.nvim_win_get_buf(first_win)
    local second_bufnumber = vim.api.nvim_win_get_buf(second_win)
    local first_buf = vim.fn.getbufinfo(first_bufnumber)[1]
    local second_buf = vim.fn.getbufinfo(second_bufnumber)[1]
    vim.cmd.tabnew(first_buf.name)
    vim.cmd("vertical diffsplit " .. second_buf.name)
    vim.cmd.normal({ args = { "gg" }, bang = true })
  end
end, { desc = "Diff between open files" })

vim.keymap.set("x", "<LeftRelease>", '"+ygv', { desc = "Auto-copy mouse selection" })
vim.keymap.set("x", "<2-LeftRelease>", '"+ygv', { desc = "Auto-copy double-click selection" })
vim.keymap.set("x", "<3-LeftRelease>", '"+ygv', { desc = "Auto-copy triple-click selection" })

vim.keymap.set("x", "<localleader>md", function()
  vim.cmd('noau normal! "vy')
  local filetype = vim.bo.filetype
  vim.cmd.tabnew()
  vim.cmd('noau normal! "0P')
  vim.bo.filetype = filetype
  vim.bo.buftype = "nowrite"
  vim.cmd.diffthis()
  vim.cmd.vsplit()
  vim.cmd.ene()
  vim.cmd('noau normal! "vP')
  vim.bo.filetype = filetype
  vim.bo.buftype = "nowrite"
  vim.cmd.diffthis()
end, { desc = "Diff selection with clipboard" })
