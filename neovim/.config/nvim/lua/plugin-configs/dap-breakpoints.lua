-- Disable, remove and search breakpoints, including disabled ones.
--
-- nvim-dap cannot disable a breakpoint, only remove it. nvim-dap-view can, but only from
-- its Breakpoints view. Its actions take a line of that view and look it up in
-- `breakpoint_entries_by_line`, so pass the breakpoint through the unused index 0.
-- These are dap-view internals: recheck if an update breaks this.

local dap = require("dap")
local snacks = require("snacks")

local function count_sessions(sessions)
  local count = 0
  for _, session in pairs(sessions) do
    count = count + 1 + count_sessions(session.children)
  end
  return count
end

-- Each change sends `setBreakpoints`, and dap-view forgets any disabled breakpoint that a
-- response still lists. Wait for the responses before the next change, or a late one
-- deletes breakpoints that were disabled in the meantime.
---@param action "toggle"|"remove"
---@param bps table[]
local function apply(action, bps)
  local state = require("dap-view.state")
  local entries = state.breakpoint_entries_by_line
  local responses = 0
  local redrawn = false
  dap.listeners.after.setBreakpoints["apply_breakpoints"] = function()
    responses = responses + 1
  end
  for _, bp in ipairs(bps) do
    -- The adapter does not know about disabled breakpoints, so removing one sends nothing.
    local local_only = action == "remove" and bp.disabled_extmark_id ~= nil
    local expected = responses + (local_only and 0 or count_sessions(dap.sessions()))
    redrawn = redrawn or local_only or not dap.session()
    entries[0] = bp
    require("dap-view.breakpoints.actions")[action](0)
    local answered = vim.wait(2000, function()
      return responses >= expected
    end, 5)
    if not answered then
      vim.notify("Debug adapter did not confirm the breakpoint change", vim.log.levels.WARN, { title = "dap" })
      break
    end
  end
  dap.listeners.after.setBreakpoints["apply_breakpoints"] = nil
  entries[0] = nil
  -- When nothing is sent to an adapter, dap-view draws the breakpoint list whatever the
  -- selected view is. Select the Breakpoints view so the tab matches.
  local is_open = state.winnr and vim.api.nvim_win_is_valid(state.winnr)
  if redrawn and is_open and state.current_section ~= "breakpoints" then
    require("dap-view").show_view("breakpoints")
  end
end

---@return table[] enabled
---@return table[] disabled
local function get_breakpoints()
  local function flat(by_buf)
    return vim.iter(vim.tbl_values(by_buf)):flatten():totable()
  end
  return flat(require("dap.breakpoints").get()), flat(require("dap-view.state").disabled_breakpoint_entries)
end

---@return table[]
local function all_breakpoints()
  local enabled, disabled = get_breakpoints()
  return vim.list_extend(enabled, disabled)
end

local function find_breakpoints()
  local items = {}
  for _, bp in ipairs(all_breakpoints()) do
    local file = vim.api.nvim_buf_get_name(bp.buf)
    local code = vim.trim(vim.api.nvim_buf_get_lines(bp.buf, bp.line - 1, bp.line, false)[1] or "")
    local details = {}
    if bp.condition then
      table.insert(details, "condition: " .. bp.condition)
    end
    if bp.hitCondition then
      table.insert(details, "hits: " .. bp.hitCondition)
    end
    if bp.logMessage then
      table.insert(details, "log: " .. bp.logMessage)
    end
    local comment = table.concat(details, ", ")
    table.insert(items, {
      bp = bp,
      buf = bp.buf,
      file = file,
      pos = { bp.line, 0 },
      line = code,
      comment = comment ~= "" and comment or nil,
      text = table.concat({ file, code, comment }, " "),
    })
  end
  table.sort(items, function(a, b)
    if a.file ~= b.file then
      return a.file < b.file
    end
    return a.pos[1] < b.pos[1]
  end)
  return items
end

local function format_breakpoint(item, picker)
  local disabled = item.bp.disabled_extmark_id ~= nil
  local icon = { disabled and "○ " or "● ", disabled and "Comment" or "DiagnosticSignError" }
  return vim.list_extend({ icon }, snacks.picker.format.file(item, picker))
end

local function on_selected(action)
  return function(picker)
    apply(
      action,
      vim.tbl_map(function(item)
        return item.bp
      end, picker:selected({ fallback = true }))
    )
    picker:refresh()
  end
end

local function search_breakpoints()
  -- <c-i> needs a terminal that reports it separately from <Tab> (Kitty keyboard
  -- protocol). Elsewhere it arrives as <Tab>, which selects the item.
  local keys = {
    ["<c-x>"] = { "breakpoint_remove", mode = { "n", "i" } },
    ["<c-i>"] = { "breakpoint_toggle", mode = { "n", "i" } },
  }
  snacks.picker({
    title = "Breakpoints",
    finder = find_breakpoints,
    format = format_breakpoint,
    actions = {
      breakpoint_remove = on_selected("remove"),
      breakpoint_toggle = on_selected("toggle"),
    },
    win = { input = { keys = keys }, list = { keys = keys } },
  })
end

vim.keymap.set("n", "<leader>dx", function()
  local buf, line = vim.api.nvim_get_current_buf(), vim.api.nvim_win_get_cursor(0)[1]
  apply(
    "toggle",
    vim.tbl_filter(function(bp)
      return bp.buf == buf and bp.line == line
    end, all_breakpoints())
  )
end, { desc = "Disable/enable breakpoint" })
vim.keymap.set("n", "<leader>dX", function()
  local enabled, disabled = get_breakpoints()
  apply("toggle", #enabled > 0 and enabled or disabled)
end, { desc = "Disable/enable all breakpoints" })
vim.keymap.set("n", "<leader>dD", function()
  local bps = all_breakpoints()
  apply("remove", bps)
  vim.notify(("Removed %d breakpoint(s)"):format(#bps), vim.log.levels.INFO, { title = "dap" })
end, { desc = "Remove all breakpoints" })
vim.keymap.set("n", "<leader>ds", search_breakpoints, { desc = "Search breakpoints" })
