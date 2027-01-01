-- Zig debugging through lldb-dap (Nix: `lldb` in nix/modules/home-manager/cli.nix).
--
-- Project binaries must be built with `.use_llvm = true` in build.zig. Zig's
-- self-hosted backend (the x86_64 Debug default) tags its debug info as Zig, which
-- stock LLDB has no type system for. The LLVM backend tags it as C99.
--
-- Nearest-test debugging in build.zig projects lives in neotest-zig
-- (`<localleader>nD`), which also uses the `lldb` adapter below.

local dap = require("dap")

-- Zig ships LLDB formatters. Resolved through `zig env` (ZON output) so they match
-- the zig in use. As of 0.17 several are stale and do not match the field names the
-- LLVM backend emits: optionals always show as `null` and error unions as empty, so
-- those are removed in favour of LLDB's raw view. `zig.std` is left disabled because
-- its hash map and MultiArrayList formatters do not work either.
-- The `?` prefix silences a command unless it fails.
local function pretty_printer_commands(cwd)
  local out = vim.system({ "zig", "env" }, { text = true, cwd = cwd }):wait()
  local lib_dir = (out.stdout or ""):match('lib_dir"?%s*[=:]%s*"([^"]+)"')
  if not lib_dir then
    return {}
  end
  local commands = { ('?command script import "%s/lldb/pretty_printers.py"'):format(lib_dir) }
  for _, regex in ipairs({ [[^\?]], "^(error{.*}|anyerror)!" }) do
    for _, kind in ipairs({ "synthetic", "summary" }) do
      table.insert(commands, ("?type %s delete -w zig.lang '%s'"):format(kind, regex))
    end
  end
  return vim.list_extend(commands, {
    -- Upstream only registers the string summary for `[]u8`.
    "?type summary add --category zig.lang --python-function pretty_printers.zig_String_SummaryProvider"
      .. " '[]const u8' '[:0]const u8' '[:0]u8'",
    -- Otherwise a null optional string is indistinguishable from an empty one.
    "?type summary add --category zig.lang --python-script \"return"
      .. " pretty_printers.zig_String_SummaryProvider(valobj)"
      .. " if valobj.GetNonSyntheticValue().GetChildMemberWithName('ptr').unsigned else 'null'\""
      .. " '?[]const u8' '?[:0]const u8' '?[]u8' '?[:0]u8'",
    "?type category enable zig.lang",
  })
end

-- A function so that cwd can be derived from `program`, which nvim-dap has already
-- resolved by now. Building is async, so the current buffer may have changed.
dap.adapters.lldb = function(callback, config)
  local root = config.program and vim.fs.root(config.program, "build.zig")
  config.cwd = config.cwd or root or vim.fn.getcwd()
  -- neotest-zig may already have put `command source ~/.lldbinit` in here.
  config.initCommands = vim.list_extend(pretty_printer_commands(config.cwd), config.initCommands or {})
  callback({ type = "executable", command = "lldb-dap" })
end

-- nvim-dap evaluates `program` in a coroutine, so wait without blocking the UI.
local function run_zig(args, cwd)
  local co = coroutine.running()
  vim.notify("zig " .. args[1] .. "...", vim.log.levels.INFO, { title = "dap-zig" })
  vim.system(
    vim.list_extend({ "zig" }, args),
    { text = true, cwd = cwd },
    vim.schedule_wrap(function(out)
      coroutine.resume(co, out)
    end)
  )
  local out = coroutine.yield()
  if out.code ~= 0 then
    vim.notify(out.stderr, vim.log.levels.ERROR, { title = "dap-zig" })
  end
  return out.code == 0
end

local function build_and_pick()
  local root = vim.fs.root(0, "build.zig")
  if not root then
    vim.notify("No build.zig found", vim.log.levels.ERROR, { title = "dap-zig" })
    return dap.ABORT
  end
  if not run_zig({ "build" }, root) then
    return dap.ABORT
  end
  local bin_dir = vim.fs.joinpath(root, "zig-out", "bin")
  local programs = {}
  for name, kind in vim.fs.dir(bin_dir) do
    if kind == "file" then
      table.insert(programs, vim.fs.joinpath(bin_dir, name))
    end
  end
  if #programs == 0 then
    vim.notify("No executable in " .. bin_dir, vim.log.levels.ERROR, { title = "dap-zig" })
    return dap.ABORT
  end
  return require("dap.ui").pick_if_many(programs, "Debug: ", vim.fs.basename) or dap.ABORT
end

-- For standalone files, which neotest-zig cannot debug. `zig test` knows nothing
-- about build.zig, so named module imports do not resolve.
local function build_file_tests()
  local file = vim.api.nvim_buf_get_name(0)
  local dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "dap-zig")
  vim.fn.mkdir(dir, "p")
  local bin = vim.fs.joinpath(dir, "test")
  local args = { "test", file, "--test-no-exec", "-fllvm", "-femit-bin=" .. bin }
  return run_zig(args, vim.fs.dirname(file)) and bin or dap.ABORT
end

local function prompt_args()
  return require("dap.utils").splitstr(vim.fn.input("Arguments: "))
end

dap.configurations.zig = {
  {
    type = "lldb",
    name = "Debug project",
    request = "launch",
    program = build_and_pick,
  },
  {
    type = "lldb",
    name = "Debug project (args)",
    request = "launch",
    program = build_and_pick,
    args = prompt_args,
  },
  {
    type = "lldb",
    name = "Debug tests in file (standalone)",
    request = "launch",
    program = build_file_tests,
  },
}
