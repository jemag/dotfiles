-- This plugin disables the query patterns that set `conceal_lines` (`patterns.markdown.directives`),
-- but nvim still sees the flag and, looking for them, parses injections synchronously one row at a
-- time while scrolling and typing. Works because lazy.nvim loads us (ft) before the highlighter starts.
local query = vim.treesitter.query.get("markdown", "highlights")
if query then
  query.has_conceal_line = false
end

require("render-markdown").setup({
  debounce = 250,
  enabled = true,
  code = {
    -- Turn on / off code block & inline code rendering
    enabled = true,
    -- Turn on / off any sign column related rendering
    sign = true,
    -- Determines how code blocks & inline code are rendered:
    --  none: disables all rendering
    --  normal: adds highlight group to code blocks & inline code, adds padding to code blocks
    --  language: adds language icon to sign column if enabled and icon + name above code blocks
    --  full: normal + language
    style = "full",
    -- Amount of padding to add to the left of code blocks
    left_pad = 1,
    -- Amount of padding to add to the right of code blocks when width is 'block'
    right_pad = 1,
    -- Width of the code block background:
    --  block: width of the code block
    --  full: full width of the window
    width = "block",
    -- Determins how the top / bottom of code block are rendered:
    --  thick: use the same highlight as the code body
    --  thin: when lines are empty overlay the above & below icons
    border = "thin",
  },
  html = {
    comment = {
      -- flashcard markers (see lua/flashcards.lua) render as short labels; other comments stay concealed
      text = function(ctx)
        local text = vim.trim(ctx.text)
        local id = text:match("^<!%-%-%s*card:%s*([%w_-]+)")
        if id then
          return "Q · " .. id
        end
        if text:match("^<!%-%-%s*answer%s*%-%->$") then
          return "A"
        end
      end,
    },
  },
  overrides = {
    buftype = {
      -- LSP hover / signature floats: nvim sizes the window with code-fence lines concealed;
      -- un-hiding them (language label / thin border) pushes the last lines out of view.
      nofile = {
        render_modes = true, -- plugin default for nofile, kept explicit
        sign = { enabled = false }, -- plugin default for nofile, kept explicit
        code = { border = "hide", style = "normal" },
      },
    },
  },
})
vim.keymap.set("n", "<localleader>tmV", require("render-markdown").toggle, { desc = "Toggle markdown render" })
