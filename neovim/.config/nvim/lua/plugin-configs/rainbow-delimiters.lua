local rainbow_delimiters = require("rainbow-delimiters")

vim.g.rainbow_delimiters = {
  strategy = {
    [""] = rainbow_delimiters.strategy["global"],
  },
  query = {
    [""] = "rainbow-delimiters",
    lua = "rainbow-blocks",
  },
  highlight = {
    "RainbowDelimiterRed",
    "RainbowDelimiterYellow",
    "RainbowDelimiterBlue",
    "RainbowDelimiterOrange",
    "RainbowDelimiterGreen",
    "RainbowDelimiterViolet",
    "RainbowDelimiterCyan",
  },
  -- opencode output is markdown with many injected code blocks that are re-highlighted on every
  -- streamed chunk (global strategy refreshes the whole injected block per change).
  -- Not `blacklist`: that matches treesitter languages, and opencode_output resolves to markdown.
  condition = function(bufnr)
    return vim.bo[bufnr].filetype ~= "opencode_output"
      -- the initial pass queries the whole buffer synchronously: ~50 ms per 1000 lines
      and vim.api.nvim_buf_line_count(bufnr) <= 2000
  end,
}
