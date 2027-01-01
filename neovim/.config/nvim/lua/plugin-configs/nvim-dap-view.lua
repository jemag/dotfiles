require("dap-view").setup({
  winbar = {
    sections = { "scopes", "watches", "threads", "breakpoints", "exceptions", "repl" },
    default_section = "scopes",
  },
  windows = {
    size = 0.3,
    position = "below",
  },
  -- Open on launch/attach, close when the last session ends.
  auto_toggle = true,
})

-- A failed launch (e.g. a Go build error) still opens the UI, but on the default
-- section. The adapter's error output is in the REPL, so go there.
local dap = require("dap")
for _, request in ipairs({ "launch", "attach" }) do
  dap.listeners.after[request]["dapview_config"] = function(_, err)
    if err then
      require("dap-view").jump_to_view("repl")
    end
  end
end
