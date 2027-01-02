-- Move between and resize splits, by where they are on screen.
--
-- Geometry rather than winnr("l"): winnr() cannot see past non-focusable splits
-- (e.g. DiffBandit's gutters) and reports an edge where there is none.
local M = {}

local RESIZE_STEP = 3

local opposite = { h = "l", l = "h", j = "k", k = "j" }

local function is_split(win)
  local config = vim.api.nvim_win_get_config(win)
  return config.relative == "" and not config.external, config.focusable
end

-- Extents along the axis of travel (near/far) and across it (lo/hi).
local function extents(win, horizontal)
  local row, col = unpack(vim.api.nvim_win_get_position(win))
  local height, width = vim.api.nvim_win_get_height(win), vim.api.nvim_win_get_width(win)
  if horizontal then
    return { near = col, far = col + width, lo = row, hi = row + height }
  end
  return { near = row, far = row + height, lo = col, hi = col + width }
end

-- Screen row (or column) of the cursor in `win`.
local function cursor_line(win, horizontal)
  return vim.api.nvim_win_call(win, function()
    return extents(win, horizontal).lo + (horizontal and vim.fn.winline() or vim.fn.wincol()) - 1
  end)
end

---Nearest split from `from` in direction `dir`, preferring ones level with `cursor`
---like CTRL-W h/j/k/l. With `farthest`, the split at that edge of the screen instead.
---@param from integer
---@param dir "h"|"j"|"k"|"l"
---@param cursor integer
---@param farthest? boolean
---@return integer?
local function find(from, dir, cursor, farthest)
  local horizontal = dir == "h" or dir == "l"
  local backward = dir == "h" or dir == "k"
  local here = extents(from, horizontal)

  local best, best_rank, best_tie
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local split, focusable = is_split(win)
    if win ~= from and split and focusable then
      local there = extents(win, horizontal)
      local gap = backward and here.near - there.far or not backward and there.near - here.far
      if gap >= 0 and there.lo < here.hi and there.hi > here.lo then
        -- `hi` itself is the window's own separator, so it still counts as level.
        local off = math.max(there.lo - cursor, cursor - there.hi, 0)
        local rank, tie = off, gap
        if farthest then
          rank, tie = backward and there.near or -there.far, off
        end
        if not best or rank < best_rank or (rank == best_rank and tie < best_tie) then
          best, best_rank, best_tie = win, rank, tie
        end
      end
    end
  end
  return best
end

-- The previous split if `win` is a float, since floats have no neighbours.
local function underlying_split(win)
  if is_split(win) then
    return win
  end
  local previous = vim.fn.win_getid(vim.fn.winnr("#"))
  return previous ~= 0 and is_split(previous) and previous or nil
end

-- Any split, focusable or not, that shares the left/top border of `win`.
local function before_border(win, horizontal)
  local here = extents(win, horizontal)
  for _, other in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if other ~= win and is_split(other) then
      local there = extents(other, horizontal)
      local gap = here.near - there.far
      if (gap == 0 or gap == 1) and there.lo < here.hi and there.hi > here.lo then
        return other
      end
    end
  end
end

---Focus the split in direction `dir`. Without a count, wraps at the edge.
---@param dir "h"|"j"|"k"|"l"
function M.move(dir)
  if vim.fn.getcmdwintype() ~= "" then
    return
  end
  local current = vim.api.nvim_get_current_win()
  local cursor = cursor_line(current, dir == "h" or dir == "l")
  local target
  if not is_split(current) then
    target = find(current, dir, cursor) or underlying_split(current)
  else
    local count = vim.v.count1
    for _ = 1, count do
      local next_win = find(target or current, dir, cursor)
      if not next_win then
        break
      end
      target = next_win
    end
    if not target and count == 1 then
      target = find(current, opposite[dir], cursor, true)
    end
  end
  if target then
    vim.api.nvim_set_current_win(target)
  end
end

---Move the right/bottom border of `win` by `amount`, or its left/top one with `before`.
---Non-focusable fixed-size splits (gutters) keep their size and move along with it.
---@param win integer
---@param before boolean
---@param amount integer
---@param horizontal boolean
local function move_border(win, before, amount, horizontal)
  local axis = horizontal and "width" or "height"
  local get_size, set_size = vim.api["nvim_win_get_" .. axis], vim.api["nvim_win_set_" .. axis]
  local drag = horizontal and vim.fn.win_move_separator or vim.fn.win_move_statusline

  local border = extents(win, horizontal)[before and "near" or "far"]
  local sizes, gutters = {}, {}
  for _, other in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local split, focusable = is_split(other)
    if split then
      sizes[other] = get_size(other)
      if not focusable and vim.wo[other]["winfix" .. axis] then
        local there = extents(other, horizontal)
        local past = there.near >= border
        table.insert(gutters, {
          win = other,
          past = past,
          distance = past and there.near - border or border - there.far,
        })
      end
    end
  end
  table.sort(gutters, function(a, b)
    return a.distance < b.distance
  end)

  local first = before and before_border(win, horizontal) or win
  drag(first, amount)

  -- Each gutter next to a moved border changed size: move its other border too,
  -- working outwards until a normal split absorbs the difference.
  for _, gutter in ipairs(gutters) do
    local missing = sizes[gutter.win] - get_size(gutter.win)
    if missing ~= 0 then
      if gutter.past then
        drag(gutter.win, missing)
      else
        local previous = before_border(gutter.win, horizontal)
        if previous then
          drag(previous, -missing)
        end
      end
    end
  end

  for _, gutter in ipairs(gutters) do
    if get_size(gutter.win) ~= sizes[gutter.win] then
      -- No room left. Twice, because one size can depend on the next.
      for _ = 1, 2 do
        for other, size in pairs(sizes) do
          set_size(other, size)
        end
      end
      return
    end
  end
end

---Move the current split's right/bottom border, or its left/top one if it is the
---last split, in direction `dir`.
---@param dir "h"|"j"|"k"|"l"
function M.resize(dir)
  local win = vim.fn.getcmdwintype() == "" and underlying_split(vim.api.nvim_get_current_win())
  if not win then
    return
  end
  local horizontal = dir == "h" or dir == "l"
  local cursor = cursor_line(win, horizontal)
  local is_last = not find(win, horizontal and "l" or "j", cursor)
  if is_last and not find(win, horizontal and "h" or "k", cursor) then
    return
  end

  local forward = dir == "l" or dir == "j"
  local step = RESIZE_STEP * vim.v.count1
  if forward == is_last then
    -- Shrinking: stop at the minimum size instead of pushing the far border along.
    local size = horizontal and vim.api.nvim_win_get_width(win) or vim.api.nvim_win_get_height(win)
    step = math.min(step, size - math.max(horizontal and vim.o.winminwidth or vim.o.winminheight, 1))
  end
  move_border(win, is_last, forward and step or -step, horizontal)
end

return M
