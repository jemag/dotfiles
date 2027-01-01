local neotest_ns = vim.api.nvim_create_namespace("neotest")
vim.diagnostic.config({
  virtual_text = {
    format = function(diagnostic)
      local message = diagnostic.message:gsub("\n", " "):gsub("\t", " "):gsub("%s+", " "):gsub("^%s+", "")
      return message
    end,
  },
}, neotest_ns)
-- neotest-java falls back to a bare `.git` as its project root, so it activates in
-- every git repo. Directory runs (`<localleader>nrp`, `nrd`) go to whichever active
-- adapter neotest finds first, so Java could take over e.g. a Zig project.
-- Only accept roots that contain a Java build file.
local neotest_java = require("neotest-java")({
  ignore_wrapper = false,
})
local find_java_root = neotest_java.root
neotest_java.root = function(dir)
  local root = find_java_root(dir)
  if not root then
    return nil
  end
  for _, name in ipairs({
    "pom.xml",
    "settings.gradle",
    "settings.gradle.kts",
    "build.gradle",
    "build.gradle.kts",
    "mvnw",
    "gradlew",
  }) do
    if vim.uv.fs_stat(vim.fs.joinpath(root, name)) then
      return root
    end
  end
  return nil
end

-- neotest-zig only skips `zig-cache` and `zig-out`. Also skip the dotted cache dir and
-- vendored packages, whose tests are not part of this project's `zig build test`.
-- It must be called: `dap.adapter` stays empty otherwise. `lldb` is defined in dap-zig.lua.
local neotest_zig = require("neotest-zig")({ dap = { adapter = "lldb" } })
local zig_filter_dir = neotest_zig.filter_dir
neotest_zig.filter_dir = function(name, rel_path, root)
  if name == ".zig-cache" or name == "zig-pkg" then
    return false
  end
  return zig_filter_dir(name, rel_path, root)
end

require("neotest").setup({
  adapters = {
    require("neotest-dart"),
    require("neotest-dotnet"),
    require("neotest-elixir"),
    -- `dap_mode = "manual"` is required: the default "dap-go" mode calls
    -- `require("dap-go").setup()` and hard-errors if that plugin is missing.
    -- In manual mode neotest-golang supplies `program` (an absolute package dir)
    -- and appends `-test.run <regex>` itself; we only provide the static fields.
    --
    -- `dap_manual_config` must be a *function*. Upstream does
    -- `table.insert(cfg.args, "-test.run", regex)` on whatever it gets back, so a
    -- plain table (the same object every run) accumulates args without bound --
    -- and debugging a whole package skips that insert, leaving a stale
    -- `-test.run` behind that would silently re-run only the previous test.
    require("neotest-golang")({
      dap_mode = "manual",
      dap_manual_config = function()
        return {
          type = "go",
          name = "Neotest golang",
          request = "launch",
          mode = "test",
          outputMode = "remote",
          args = { "-test.v" },
          -- `setup_debugging()` sets `cwd` on the throwaway table this function
          -- returns, so we set it ourselves. This is the current buffer's package
          -- dir, which matches neotest-golang's own value whenever the run is
          -- triggered from the test file.
          cwd = vim.fn.expand("%:p:h"),
        }
      end,
    }),
    neotest_java,
    require("neotest-jest"),
    -- The default root_files include `.gitignore`, which activates phpunit in almost
    -- every repo and lets it take over directory runs (see neotest-java above).
    require("neotest-phpunit")({
      root_files = { "composer.json", "phpunit.xml", "phpunit.xml.dist" },
    }),
    require("neotest-python"),
    require("neotest-rust"),
    neotest_zig,
  },
})

