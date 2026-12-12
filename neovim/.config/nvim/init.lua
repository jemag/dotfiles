if vim.env.PROF then
  -- example for lazy.nvim
  -- change this to the correct path for your plugin manager
  local snacks = vim.fn.stdpath("data") .. "/lazy/snacks.nvim"
  vim.opt.rtp:append(snacks)
  require("snacks.profiler").startup({
    startup = {
      event = "VimEnter", -- stop profiler on this event. Defaults to `VimEnter`
      -- event = "UIEnter",
      -- event = "VeryLazy",
    },
  })
end
vim.g.mapleader = " "
vim.g.maplocalleader = vim.keycode("<bs>") -- not "\b": that is ^H, not the <BS> key code
require("filetypes")
require("json-yaml")
-- To disable smart_splits multiplexer integration
vim.g.smart_splits_multiplexer_integration = false
require("plugins")
require("keybindings")
require("globals")
require("marks")
require("winclip")
if vim.env.OBSIDIAN_VAULT then
  require("flashcards")
end

vim.opt.exrc = true
vim.opt.secure = true
-- Restore cursor to last position in buffer (replaces archived ethanholz/nvim-lastplace)
local lastplace_ignore_buftype = { "quickfix", "nofile", "help", "terminal" }
local lastplace_ignore_filetype = { "gitcommit", "gitrebase", "svn", "hgcommit", "floaterm" }

local function restore_cursor()
  if vim.tbl_contains(lastplace_ignore_buftype, vim.bo.buftype) then
    return
  end
  if vim.tbl_contains(lastplace_ignore_filetype, vim.bo.filetype) then
    return
  end
  local mark = vim.api.nvim_buf_get_mark(0, '"')
  local line_count = vim.api.nvim_buf_line_count(0)
  if mark[1] > 0 and mark[1] <= line_count then
    pcall(vim.api.nvim_win_set_cursor, 0, mark)
    pcall(function() vim.cmd("normal! zz") end)
  end
end

vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("lastplace", { clear = true }),
  callback = restore_cursor,
})

vim.schedule(function()
  local workspace_path = vim.fn.getcwd()
  local cache_dir = vim.fn.stdpath("data")
  local unique_id = vim.fn.fnamemodify(workspace_path, ":t") .. "_" .. vim.fn.sha256(workspace_path):sub(1, 8) ---@type string
  local shadafile = cache_dir .. "/myshada/" .. unique_id .. ".shada"
  vim.opt.shadafile = shadafile
  pcall(function() vim.cmd("rshada!") end)
  restore_cursor()
end)

require("settings")

vim.api.nvim_create_autocmd("CmdwinEnter", {
  group = vim.api.nvim_create_augroup("cmdwin_maps", { clear = true }),
  callback = function()
    vim.keymap.set("n", "<esc>", "<c-c><c-c>", { buffer = true })
    -- Restore native behaviour of keys remapped globally, which breaks them in the command-line window
    for _, key in ipairs({ "<c-n>", "<c-p>", "<up>", "<down>", "<left>", "<right>", "<cr>" }) do
      vim.keymap.set("n", key, key, { buffer = true })
    end
  end,
  desc = "Command-line window: Esc exits, restore default keys",
})

vim.api.nvim_create_autocmd("FileType", {
  desc = "Automatically split help buffers to the right",
  pattern = { "help", "man" },
  command = "wincmd L",
})
