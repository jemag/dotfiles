-- bootstrap lazy
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "NStefan002/screenkey.nvim",
    cmd = "Screenkey",
    lazy = true,
    version = "*", -- or branch = "main", to use the latest commit
  },
  --[[ #######################
     General
    ####################### ]]
  {
    "kevinhwang91/nvim-bqf",
    config = function()
      require("plugin-configs.bqf")
    end,
  },
  {
    "stevearc/quicker.nvim",
    event = "FileType qf",
    opts = {
      highlight = {
        load_buffers = false,
      },
    },
  },
  -- Scope buffers to their specific tab
  {
    "tiagovla/scope.nvim",
    config = function()
      require("scope").setup()
    end,
  },
  {
    "smjonas/live-command.nvim",
    config = function()
      require("plugin-configs.live-command")
    end,
  },
  {
    "tzachar/highlight-undo.nvim",
    config = function()
      require("plugin-configs.highlight-undo")
    end,
  },
  {
    "ramilito/kubectl.nvim",
    config = function()
      require("plugin-configs.kubectl")
    end,
    version = "*",
    dependencies = "saghen/blink.download",
    lazy = true,
    keys = {
      {
        "<leader>kt",
        '<cmd>lua require("kubectl").toggle({tab = true})<cr>',
        noremap = true,
        silent = true,
        desc = "Toggle kubectl.nvim",
      },
      -- { 'go', '<Plug>(kubectl.view_overview)', ft = 'k8s_*' },
    },
  },
  {
    "cablecreek/tf-docs.nvim",
    config = function()
      require("plugin-configs.tf-docs")
    end,
    dependencies = {
      "folke/snacks.nvim", -- snacks is the default picker
    },
    ft = { "terraform", "tf", "tfvars", "hcl" },
  },
  {
    "Allaman/tf.nvim",
    opts = {},
    ft = { "terraform", "tf", "tfvars", "hcl" },
    keys = {
      { "<localleader>dtC", "<cmd>TerraformDocOpen<cr>", desc = "Cursor terraform docs" },
    },
  },
  {
    "Allaman/kustomize.nvim",
    lazy = true,
    config = function()
      require("plugin-configs.kustomize")
    end,
    keys = {
      { "<leader>kb", "<cmd>KustomizeBuild<cr>", desc = "kustomize build" },
      { "<leader>kk", "<cmd>KustomizeListKinds<cr>", desc = "kustomize kinds" },
      { "<leader>kl", "<cmd>KustomizeListResources<cr>", desc = "kustomize list resources" },
      { "<leader>kp", "<cmd>KustomizePrintResources<cr>", desc = "kustomize print resources" },
      { "<leader>kv", "<cmd>KustomizeValidate<cr>", desc = "kustomize validate" },
      { "<leader>kd", "<cmd>KustomizeDeprecations<cr>", desc = "kustomize deprecations" },
    },
  },
  {
    -- "someone-stole-my-name/yaml-companion.nvim",
    "mosheavni/yaml-companion.nvim",
    lazy = true,
    config = function()
      require("plugin-configs.yaml-companion")
    end,
    ft = { "yaml", "json" },
  },
  {
    "AckslD/nvim-trevJ.lua",
    config = function()
      require("plugin-configs.nvim-trevJ")
    end,
  },
  {
    "mrjones2014/smart-splits.nvim",
    config = function()
      require("plugin-configs.smart-splits")
    end,
  },
  {
    "folke/noice.nvim",
    config = function()
      require("plugin-configs.noice")
    end,
  },
  {
    "phelipetls/jsonpath.nvim",
    ft = { "json" },
  },
  {
    "jemag/nvim-jsonnet",
    lazy = true,
    ft = "jsonnet",
    branch = "local-setup",
    config = function()
      require("plugin-configs.nvim-jsonnet")
    end,
  },
  {
    "svban/YankAssassin.nvim",
    config = function()
      require("YankAssassin").setup({
        auto_normal = true, -- if true, autocmds are used. Whenever y is used in normal mode, the cursor doesn't move to start
        auto_visual = true, -- if true, autocmds are used. Whenever y is used in visual mode, the cursor doesn't move to start
      })
    end,
  },
  {
    "danymat/neogen",
    config = function()
      require("neogen").setup({
        enabled = true,
        snippet_engine = "luasnip",
      })
    end,
    lazy = true,
    keys = {
      { "<localleader>in", "<cmd>Neogen<cr>", mode = { "n", "x" }, desc = "Neogen" },
    },
    dependencies = {
      { "nvim-treesitter/nvim-treesitter" },
      { "L3MON4D3/LuaSnip" },
    },
  },
  -- TODO: Investigate whether we should keep or not, currently conflicts with native `do` keybind
  -- {
  --   "lettertwo/occurrence.nvim",
  --   config = function()
  --     require("plugin-configs.occurrence")
  --   end,
  --   lazy = false,
  --   ---@module "occurrence"
  --   ---@type occurrence.Options
  --   -- opts = {} -- setup is optional; the defaults will work out of the box.
  -- },
  {
    "haya14busa/vim-asterisk",
    config = function()
      require("plugin-configs.vim-asterisk")
    end,
  },
  {
    "MagicDuck/grug-far.nvim",
    config = function()
      require("plugin-configs.grugfar")
    end,
    lazy = true,
    keys = {
      { "<leader>rg", "<cmd>GrugFar<CR>", desc = " GrugFar" },
    },
  },

  {
    "folke/todo-comments.nvim",
    lazy = false,
    config = function()
      require("plugin-configs.todo-comments")
    end,
  },
  {
    "minigian/juan-logs.nvim",
    build = function(plugin)
      local path = plugin.dir .. "/build.lua"
      if vim.fn.filereadable(path) == 1 then
        dofile(path)
      end
    end,
    -- You can use `build = "cargo build --release"` if you have `cargo` in your system
    config = function()
      require("juanlog").setup({
        threshold_size = 1024 * 1024 * 15, -- 15MB trigger
        mode = "dynamic", -- I don't remember the other mode name, but it's useless so don't worry
        lazy = true, -- background indexing. prevents neovim from freezing
        dynamic_chunk_size = 5000, -- lines to load at once
        dynamic_margin = 2000, -- trigger scroll load when this close to the edge
        patterns = { "*.log", "*.txt", "*.csv", "*.json" },
        enable_custom_statuscol = true, -- fakes absolute line numbers
        syntax = false, -- set to true to enable native vim syntax (can be slow)
      })
    end,
  },
  {
    "folke/snacks.nvim",
    priority = 1300,
    lazy = false,
    config = function()
      require("plugin-configs.snacks")
    end,
  },
  {
    "folke/trouble.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.trouble")
    end,
  },
  {
    "woosaaahh/sj.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.sj")
    end,
  },
  {
    "akinsho/bufferline.nvim",
    lazy = false,
    config = function()
      require("plugin-configs.bufferline")
    end,
  },
  {
    "FylerOrg/fyler.nvim",
    lazy = false,
    config = function()
      require("plugin-configs.fyler")
    end,
  },
  {
    -- "tomasky/bookmarks.nvim",
    -- "ten3roberts/bookmarks.nvim",
    "jemag/bookmarks.nvim",
    lazy = true,
    -- branch = "feat-scoped-bookmarks",
    config = function()
      require("plugin-configs.bookmarks")
    end,
  },
  {
    "dstein64/nvim-scrollview",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.scrollview")
    end,
  },
  {
    "hat0uma/csvview.nvim",
    config = function()
      require("plugin-configs.csvview")
    end,
    lazy = true,
    ft = { "csv" },
    cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
    keys = {
      { "<localleader>tC", "<cmd>CsvViewToggle<cr>", desc = "Toggle CSV View" },
    },
  },
  {
    event = "VeryLazy",
    "akinsho/toggleterm.nvim",
    config = function()
      require("plugin-configs.toggleterm")
    end,
  },
  {
    "obsidian-nvim/obsidian.nvim",
    config = function()
      require("plugin-configs.obsidian")
    end,
    version = "*",
    enabled = vim.fn.getenv("OBSIDIAN_VAULT") ~= vim.NIL,
    lazy = true,
    ft = "markdown",
    keys = require("keybindings.lazy-keybinds").obsidian,
  },
  {
    "jake-stewart/multicursor.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.multicursor")
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    build = function()
      vim.cmd([[TSUpdate]])
    end,
    config = function()
      require("plugin-configs.nvim-treesitter")
    end,
    branch = "main",
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    config = function()
      require("plugin-configs.nvim-treesitter-textobjects")
    end,
    branch = "main",
  },
  {
    "HiPhish/rainbow-delimiters.nvim",
    lazy = false,
    config = function()
      require("plugin-configs.rainbow-delimiters")
    end,
  },
  {
    "Owen-Dechow/videre.nvim",
    cmd = "Videre",
    dependencies = {
      "Owen-Dechow/graph_view_yaml_parser", -- Optional: add YAML support
      "Owen-Dechow/graph_view_toml_parser", -- Optional: add TOML support
      "a-usr/xml2lua.nvim", -- Optional | Experimental: add XML support
    },
    opts = {
      box_style = "sharp",
    },
  },
  {
    "nvim-neotest/neotest",
    config = function()
      require("plugin-configs.neotest")
    end,
    lazy = true,
    keys = require("keybindings.lazy-keybinds").neotest,
    dependencies = {
      "sidlatau/neotest-dart",
      "Issafalcon/neotest-dotnet",
      "jfpedroza/neotest-elixir",
      { "fredrikaverpil/neotest-golang", version = "*" },
      "nvim-neotest/nvim-nio",
      "rcasia/neotest-java",
      "nvim-neotest/neotest-jest",
      "olimorris/neotest-phpunit",
      "nvim-neotest/neotest-python",
      "rouge8/neotest-rust",
      "lawrence-laz/neotest-zig",
    },
  },
  {
    "mfussenegger/nvim-dap",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.dap")
    end,
  },
  {
    "sammaji/markdown-preview.nvim",
    ft = { "markdown" },
    keys = {
      { "<localleader>tmp", "<cmd>MarkdownPreview<cr>", desc = "Preview markdown" },
      { "<localleader>tms", "<cmd>MarkdownPreviewStop<cr>", desc = "Stop markdown preview" },
      { "<localleader>tmt", "<cmd>MarkdownPreviewToggle<cr>", desc = "Refresh markdown preview" },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "echasnovski/mini.nvim" }, -- if you use the mini.nvim suite
    config = function()
      require("plugin-configs.render-markdown")
    end,
    lazy = true,
    ft = { "markdown", "rmd", "opencode_output" },
  },
  {
    "jbyuki/one-small-step-for-vimkind",
  },
  {
    "rcarriga/nvim-dap-ui",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.nvim-dap-ui")
    end,
  },
  {
    "theHamsta/nvim-dap-virtual-text",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.nvim-dap-virtual-text")
    end,
  },
  { "mfussenegger/nvim-jdtls", lazy = true, ft = { "java" } },
  { "lambdalisue/suda.vim", event = "VeryLazy" },

  -- Themes
  {
    "loctvl842/monokai-pro.nvim",
    event = "User LoadColorSchemes",
    config = function()
      require("monokai-pro").setup({
        terminal_colors = false,
        background_clear = {
          "floaterm",
          "neo-tree",
          "bufferline",
        },
      })
    end,
  },
  {
    "rebelot/kanagawa.nvim",
    event = "User LoadColorSchemes",
    config = function()
      require("kanagawa").setup({
        colors = {
          theme = {
            all = {
              ui = {
                bg_gutter = "none",
              },
            },
          },
        },
      })
    end,
  },
  {
    "serhez/teide.nvim",
    event = "User LoadColorSchemes",
  },
  {
    "EdenEast/nightfox.nvim",
    event = "User LoadColorSchemes",
  },
  {
    "Shatur95/neovim-ayu",
    priority = 1000,
    config = function()
      require("ayu").setup({
        overrides = function()
          local c = require("ayu.colors")
          return {
            RenderMarkdownCode = { bg = c.selection_inactive },
            RenderMarkdownCodeBorder = { bg = c.selection_bg },
            RenderMarkdownCodeInline = { fg = c.tag, bg = c.selection_inactive },
            ["@markup.heading"] = { fg = c.keyword, bold = true },
            ["@markup.strong"] = { fg = c.keyword, bold = true },
            ["@markup.italic"] = { fg = c.keyword, italic = true },
            ["@markup.list"] = { fg = c.vcs_added },
            ["@markup.raw"] = { fg = c.tag, bg = c.selection_inactive },
            ["@markup.quote"] = { fg = c.constant, italic = true },
          }
        end,
      })
    end,
  },
  {
    "habamax/vim-gruvbit",
    event = "User LoadColorSchemes",
  },

  --[[ #######################
     Interface
    ####################### ]]
  { "nvim-tree/nvim-web-devicons", event = "VeryLazy" },
  {
    "uga-rosa/ccc.nvim",
    config = function()
      require("ccc").setup()
    end,
    lazy = true,
    cmd = { "CccConvert", "CccPick", "CccHighlighterToggle" },
    keys = {
      { "<localleader>to", "<cmd>CccHighlighterToggle<cr>", desc = "Toggle colorizer" },
    },
  },
  {
    "stevearc/resession.nvim",
    config = function()
      require("plugin-configs.resession")
    end,
    dependencies = { "tiagovla/scope.nvim" },
    keys = {
      {
        "<localleader>pq",
        "<cmd>lua require('plugin-configs.resession').quick_save()<cr>",
        desc = "Quick save session (project name)",
      },
      {
        "<localleader>pl",
        "<cmd>lua require('plugin-configs.resession').quick_load()<cr>",
        desc = "Quick load session (project name)",
      },
      { "<localleader>ps", "<cmd>lua require('resession').save()<cr>", desc = "Save session" },
      { "<localleader>pL", "<cmd>lua require('resession').load()<cr>", desc = "Load session" },
      { "<localleader>pd", "<cmd>lua require('resession').delete()<cr>", desc = "Delete session" },
    },
  },
  {
    "junegunn/vim-easy-align",
    lazy = true,
    keys = {
      { "<leader>fe", "<Plug>(EasyAlign)", desc = "Easy align" },
    },
  },
  {
    "mbbill/undotree",
    lazy = true,
    config = function()
      require("plugin-configs.undotree")
    end,
    keys = {
      { "<localleader>tu", "<cmd>UndotreeToggle<cr>", desc = "Undotree" },
    },
  },

  { "tpope/vim-repeat" },
  --[[ #######################
     Search Plugins
    ####################### ]]
  {
    "HakonHarnes/img-clip.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.img-clip")
    end,
  },

  --[[ #######################
     Database
    ####################### ]]
  -- TODO: Check if still needed
  {
    "tpope/vim-dadbod",
    cmd = "DB",
    lazy = true,
  },
  --[[ #######################
     Git
    ####################### ]]
  {
    "aaronhallaert/advanced-git-search.nvim",
    config = function()
      require("plugin-configs.advanced-git-search")
    end,
    dependencies = {
      "folke/snacks.nvim",
    },
  },
  {
    "esmuellert/codediff.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    config = function()
      require("plugin-configs.codediff")
    end,
    lazy = true,
    keys = {
      { "<leader>gdv", "<cmd>CodeDiff<cr>", desc = "CodeDiff" },
      { "<leader>gdV", ":CodeDiff ", desc = "CodeDiff custom" },
    },
  },
  {
    "dlyongemallo/diffview.nvim",
    config = function()
      require("plugin-configs.diffview")
    end,
    event = "VeryLazy",
  },
  {
    "wintermute-cell/gitignore.nvim",
    cmd = "GitIgnore",
    lazy = true,
  },
  {
    "akinsho/git-conflict.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.git-conflict")
    end,
  },
  {
    "pwntester/octo.nvim",
    config = function()
      require("plugin-configs.octo")
    end,
    lazy = true,
    cmd = "Octo",
    keys = {
      { "<leader>go", "<cmd>Octo actions<cr>", desc = "Octo action" },
    },
  },
  {
    "emrearmagan/atlas.nvim",
    branch = "dev",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      require("plugin-configs.atlas")
    end,
    lazy = true,
    cmd = "Atlas",
    keys = {
      { "<leader>gaa", "<cmd>Atlas<cr>", desc = "Atlas commands" },
      { "<leader>gap", "<cmd>Atlas pulls .<cr>", desc = "Atlas PRs (current repo provider)" },
      { "<leader>gai", "<cmd>Atlas issues .<cr>", desc = "Atlas issues (current repo provider)" },
      { "<leader>gar", "<cmd>Atlas review<cr>", desc = "Atlas review PR" },
      { "<leader>ga.", "<cmd>Atlas review .<cr>", desc = "Atlas review current branch PR" },
      { "<leader>gaP", "<cmd>Atlas pipelines .<cr>", desc = "Atlas pipelines" },
      { "<leader>gao", "<cmd>Atlas open .<cr>", desc = "Atlas open" },
    },
  },
  {
    "linrongbin16/gitlinker.nvim",
    config = function()
      require("plugin-configs.gitlinker")
    end,
    lazy = true,
    keys = {
      {
        mode = { "n", "x" },
        "<leader>gly",
        "<cmd>GitLink<cr>",
        silent = true,
        noremap = true,
        desc = "Copy git permlink to clipboard",
      },
      {
        mode = { "n", "x" },
        "<leader>glg",
        "<cmd>GitLink!<cr>",
        silent = true,
        noremap = true,
        desc = "Open git permlink in browser",
      },
      -- blame
      {
        mode = { "n", "x" },
        "<leader>glb",
        "<cmd>GitLink blame<cr>",
        silent = true,
        noremap = true,
        desc = "Copy git blame link to clipboard",
      },
      {
        mode = { "n", "x" },
        "<leader>glB",
        "<cmd>GitLink! blame<cr>",
        silent = true,
        noremap = true,
        desc = "Open git blame link in browser",
      },
    },
  },
  {
    "NeogitOrg/neogit",
    config = function()
      require("plugin-configs.neogit")
    end,
    lazy = true,
    keys = {
      {
        "<localleader>tn",
        "<cmd>Neogit<cr>",
        desc = "Neogit",
      },
      {
        "<leader>gc",
        "<cmd>Neogit commit<cr>",
        desc = "Neogit commit",
      },
      {
        "<leader>gP",
        "<cmd>Neogit push<cr>",
        desc = "Neogit push",
      },
      {
        "<leader>gp",
        "<cmd>Neogit pull<cr>",
        desc = "Neogit pull",
      },
    },
  },
  {
    "afonsofrancof/worktrees.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.worktree")
    end,
  },
  {
    "lewis6991/gitsigns.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.gitsigns")
    end,
  },

  --[[ #######################
     Language
    ####################### ]]
  {
    "neovim/nvim-lspconfig",
    config = function()
      require("lsp")
    end,
  },
  -- TODO: replace with something not deprecated
  {
    "utilyre/barbecue.nvim",
    name = "barbecue",
    config = function()
      -- nvim-navic builds the documentSymbol URI from the current buffer rather than
      -- the buffer being updated, which crashes nu-lsp. Run it in the target buffer.
      -- see issue: https://github.com/SmiteshP/nvim-navic/issues/174 for the navic side,
      -- fix PR: https://github.com/SmiteshP/nvim-navic/pull/175
      -- awaiting fix to remove current workaround
      local navic_lib = require("nvim-navic.lib")
      local request_symbol = navic_lib.request_symbol
      navic_lib.request_symbol = function(for_buf, ...)
        if not vim.api.nvim_buf_is_loaded(for_buf) then
          return
        end
        local args = { ... }
        vim.api.nvim_buf_call(for_buf, function()
          request_symbol(for_buf, unpack(args, 1, 4))
        end)
      end

      require("barbecue").setup({
        show_modified = true,
        -- Attach navic ourselves so we can skip otter-ls: it only knows the embedded
        -- code blocks, and its raft is torn down on :bdelete while navic keeps the
        -- client in its BufEnter closure -> otter/lsp/init.lua indexes a nil raft.
        attach_navic = false,
        -- barbecue registers BufModifiedSet when show_modified is on; 0.13 removed that event
        -- and nvim_create_autocmd now rejects it, aborting setup(). Register the updater ourselves.
        create_autocmd = false,
      })

      vim.api.nvim_create_autocmd({
        -- barbecue's own updater events (barbecue/autocmd.lua create_updater)
        "WinResized",
        "BufWinEnter",
        "CursorMoved",
        "InsertLeave",
        -- Stand-ins for BufModifiedSet so the [+] indicator follows the modified state.
        -- OptionSet with pattern "modified" (suggested by news-0.13) doesn't fire on 0.13.0.
        "TextChanged",
        "BufWritePost",
      }, {
        group = vim.api.nvim_create_augroup("barbecue.updater", { clear = true }),
        callback = function()
          require("barbecue.ui").update()
        end,
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user.navic_attacher", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if
            client
            and not vim.startswith(client.name, "otter-ls")
            and client:supports_method("textDocument/documentSymbol")
          then
            require("nvim-navic").attach(client, args.buf)
          end
        end,
      })
    end,
    dependencies = {
      "SmiteshP/nvim-navic",
      "nvim-tree/nvim-web-devicons", -- optional dependency
    },
  },
  {
    "jmbuhr/otter.nvim",
    lazy = true, -- loaded on demand by after/ftplugin/yaml.lua
    config = function()
      require("plugin-configs.otter")
    end,
  },
  {
    "b0o/schemastore.nvim",
    event = "VeryLazy",
  },
  {
    "mfussenegger/nvim-treehopper",
    config = function()
      require("plugin-configs.treehopper")
    end,
    dependencies = {
      { "nvim-treesitter/nvim-treesitter" },
    },
  },
  {
    "szymonwilczek/vim-be-better",
    lazy = true,
    cmd = { "VimBeBetter" },
  },
  {
    "jellydn/hurl.nvim",
    config = function()
      require("plugin-configs.hurl")
    end,
    ft = "hurl",
  },
  {
    "zbirenbaum/copilot.lua",
    dependencies = {
      "copilotlsp-nvim/copilot-lsp", -- (optional) for NES functionality
    },
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("plugin-configs.copilot-lua")
    end,
    enabled = false,
    -- enabled = vim.fn.getenv("WSL_INTEROP") ~= vim.NIL,
  },
  {
    "rodolfo-arg/neotype",
    lazy = true,
    opts = {},
    cmd = { "NeoTypeStart" },
  },
  {
    "coder/claudecode.nvim",
    enabled = vim.fn.getenv("WSL_INTEROP") ~= vim.NIL,
    dependencies = { "folke/snacks.nvim" },
    config = function()
      require("plugin-configs.claude")
    end,
    event = "VeryLazy",
    -- `cmd` lets lazy.nvim create command stubs that load the plugin on first use,
    -- so `:ClaudeCode` and friends work on a fresh start. Without it, a keys-only
    -- spec defers loading until a <leader>a* mapping is pressed and the commands
    -- would not exist yet.
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeSelectModel",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeTreeAdd",
      "ClaudeCodeStatus",
      "ClaudeCodeStart",
      "ClaudeCodeStop",
      "ClaudeCodeOpen",
      "ClaudeCodeClose",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
      "ClaudeCodeCloseAllDiffs",
    },
    keys = {
      { "<localleader>a", nil, desc = "AI/Claude Code" },
      { "<F10>", "<cmd>ClaudeCode<cr>", mode = { "n", "t" }, desc = "Toggle Claude" },
      { "<localleader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<localleader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
      { "<localleader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
      { "<localleader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
      { "<localleader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
      { "<localleader>as", "<cmd>ClaudeCodeSend<cr>", mode = "x", desc = "Send to Claude" },
      {
        "<localleader>as",
        "<cmd>ClaudeCodeTreeAdd<cr>",
        desc = "Add file",
        ft = { "NvimTree", "neo-tree", "oil", "minifiles", "netrw", "snacks_picker_list" },
      },
      -- Diff management
      { "<localleader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept diff" },
      { "<localleader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny diff" },
    },
  },
  {
    "georgeguimaraes/review.nvim",
    version = "*",
    dependencies = {
      "esmuellert/codediff.nvim",
      "MunifTanjim/nui.nvim",
    },
    event = "VeryLazy",
    keys = {
      { "<localleader>rr", "<cmd>Review<cr>", desc = "Review working tree" },
      { "<localleader>rc", "<cmd>Review commits<cr>", desc = "Review commits" },
      { "<localleader>rb", "<cmd>Review branch<cr>", desc = "Review branch" },
      { "<localleader>rn", ":Review note<cr>", mode = { "n", "v" }, desc = "Review: note here" },
      { "<localleader>re", "<cmd>Review edit<cr>", desc = "Review: edit comment" },
      { "<localleader>rd", "<cmd>Review delete<cr>", desc = "Review: delete comment" },
      { "<localleader>rx", "<cmd>Review export<cr>", desc = "Review: export" },
    },
    opts = {},
  },
  {
    "sudo-tee/opencode.nvim",
    config = function()
      require("plugin-configs.sudo-opencode")
    end,
  },
  {
    "ravitemer/mcphub.nvim",
    lazy = true,
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    build = "bundled_build.lua", -- Bundles `mcp-hub` binary along with the Neovim plugin
    config = function()
      require("plugin-configs.mcphub")
    end,
    keys = {
      { "<localleader>tH", "<cmd>MCPHub<cr>", desc = "McpHub" },
    },
  },
  {
    "andrewferrier/debugprint.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.debugprint")
    end,
  },
  {
    "ThePrimeagen/refactoring.nvim",
    lazy = true,
    config = function()
      require("plugin-configs.refactoring")
    end,
    keys = require("keybindings.lazy-keybinds").refactoring,
    dependencies = {
      { "lewis6991/async.nvim" },
    },
  },
  {
    "stevearc/conform.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.conform")
    end,
  },
  {
    "mfussenegger/nvim-lint",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.nvim-lint")
    end,
  },
  {
    "gbprod/stay-in-place.nvim",
    config = function()
      require("stay-in-place").setup({})
    end,
  },
  {
    "folke/lazydev.nvim",
    event = "VeryLazy",
    ft = "lua", -- only load on lua files
    opts = {
      library = {
        -- See the configuration section for more details
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { plugins = { "nvim-dap-ui" }, types = true },
        { path = "snacks.nvim", words = { "Snacks" } },
        { path = "lazy.nvim", words = { "LazyNvim" } },
      },
    },
  },
  {
    "L3MON4D3/LuaSnip",
    event = "InsertEnter",
    config = function()
      require("plugin-configs.luasnip")
    end,
    dependencies = {
      { "rafamadriz/friendly-snippets" },
    },
  },
  {
    "evesdropper/luasnip-latex-snippets.nvim",
    lazy = true,
    dependencies = {
      { "L3MON4D3/LuaSnip" },
    },
    ft = { "latex", "tex", "plaintex" },
  },
  {
    "supermaven-inc/supermaven-nvim",
    event = "VeryLazy",
    config = function()
      require("supermaven-nvim").setup({
        keymaps = {
          accept_suggestion = "<C-f>",
          clear_suggestion = "<C-]>",
          accept_word = "<C-e>",
        },
      })
      vim.keymap.set("n", "<localleader>tA", "<cmd>SupermavenToggle<cr>", { desc = "Toggle Ai completion" })
      pcall(vim.cmd, "SupermavenStop")
    end,
    enabled = vim.fn.getenv("WSL_INTEROP") == vim.NIL,
  },
  {
    "Saghen/blink.cmp",
    config = function()
      require("plugin-configs.blink")
    end,
    version = "*",
  },
  {
    "mustache/vim-mustache-handlebars",
    ft = { "mustache" },
  },
  {
    "https://tangled.org/cuducos.me/yaml.nvim",
    opts = {
      ft = { "yaml", "yaml.helm-values" },
    },
    ft = { "yaml", "yaml.helm-values" }, -- optional
    keys = require("keybindings.lazy-keybinds").yaml_nvim,
    dependencies = {
      { "nvim-treesitter/nvim-treesitter" },
      { "folke/snacks.nvim" }, -- optional
    },
  },
  -- TODO: investigate if we still want this plugin
  {
    "olexsmir/gopher.nvim",
    lazy = true,
    config = function()
      require("plugin-configs.gopher")
    end,
    ft = { "go" },
    dependencies = { -- dependencies
      { "nvim-lua/plenary.nvim" },
      { "nvim-treesitter/nvim-treesitter" },
    },
  },
  {
    "fredrikaverpil/godoc.nvim",
    version = "*",
    dependencies = {
      {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        build = ":TSUpdate godoc go", -- install/update parsers
      },
      { "fredrikaverpil/tree-sitter-godoc" },
    },
    cmd = { "GoDoc" },
    ft = "godoc",
    keys = {
      { "<localleader>dd", "<cmd>GoDoc<cr>", desc = "GoDoc" },
    },
    config = function()
      require("plugin-configs.godoc")
    end,
  },
  {
    "maskudo/devdocs.nvim",
    lazy = true,
    config = function()
      require("plugin-configs.devdocs")
    end,
    keys = {
      { "<localleader>dg", "<cmd>DevDocs get<cr>", desc = "Devdocs get" },
      { "<localleader>di", "<cmd>DevDocs install<cr>", desc = "Devdocs install" },
    },
  },
  {
    "yousefhadder/markdown-plus.nvim",
    config = function()
      require("plugin-configs.markdown-plus")
    end,
    ft = { "markdown", "text", "txt" },
  },
  {
    "Myzel394/easytables.nvim",
    ft = { "markdown", "pandoc.markdown" },
    config = function()
      require("plugin-configs.easytables")
    end,
  },
  {
    "stevearc/stickybuf.nvim",
    lazy = false,
    config = function()
      require("plugin-configs.stickybuf")
    end,
  },
  {
    "stevearc/aerial.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.aerial")
    end,
  },
  --[[ #######################
     Coding
    ####################### ]]
  {
    "LudoPinelli/comment-box.nvim",
    lazy = true,
    keys = {
      { "<localleader>ibl", "<cmd>CBlcbox<cr>", desc = "Left aligned box" },
      { "<localleader>ibc", "<cmd>CBccbox<cr>", desc = "Centered box" },
      { "<localleader>ibr", "<cmd>CBrcbox<cr>", desc = "Right aligned box" },
      { "<localleader>ibd", "<cmd>CBd<cr>", desc = "Delete box" },
      { "<localleader>il", "<cmd>CBcline<cr>", desc = "Centered line" },
    },
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    lazy = true,
    config = function()
      require("plugin-configs.indent-blankline")
    end,
    keys = {
      { "<localleader>ti", "<cmd>IBLToggle<CR>", noremap = true, silent = true, desc = "Toggle indentblankline" },
    },
  },
  {
    "liuchengxu/vista.vim",
    lazy = true,
    config = function()
      require("plugin-configs.vista")
    end,
    keys = {
      { "<localleader>tv", "<cmd>Vista!!<cr>", desc = "Vista bar" },
      { "<localleader>sv", "<cmd>Vista finder<cr>", desc = "Vista finder" },
    },
  },
  {
    "towolf/vim-helm",
    ft = { "helm" },
  },
  {
    "fei6409/log-highlight.nvim",
    ft = "log",
    config = function()
      require("log-highlight").setup({})
    end,
  },

  --[[ #######################
        Writing
        ####################### ]]
  {
    "reedes/vim-pencil",
    ft = { "markdown", "text", "tex" },
  },
  {
    "chomosuke/typst-preview.nvim",
    version = "1.*",
    ft = { "typst" },
    opts = {
      dependencies_bin = {
        ["tinymist"] = "/home/jemag/.nix-profile/bin/tinymist",
      },
    },
  },
  {
    "folke/zen-mode.nvim",
    lazy = true,
    config = function()
      require("plugin-configs.zen-mode")
    end,
    keys = {
      { "<localleader>tz", "<cmd>ZenMode<cr>", desc = "Zen mode" },
    },
  },
  {
    "junegunn/Limelight.vim",
    lazy = true,
    config = function()
      require("plugin-configs.limelight")
    end,
    keys = {
      { "<localleader>tL", "<cmd>Limelight!!<cr>", desc = "Limelight" },
    },
  },
  {
    "gbprod/substitute.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.substitute")
    end,
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.which-key")
    end,
  },
  {
    "echasnovski/mini.nvim",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.indentscope")
      require("plugin-configs.operators")
      require("plugin-configs.mini-ai")
      require("plugin-configs.bracketed")
      require("plugin-configs.trailspace")
    end,
  },
  {
    "kylechui/nvim-surround",
    event = "VeryLazy",
    config = function()
      require("plugin-configs.nvim-surround")
    end,
  },
}, {
  readme = {
    enabled = false,
  },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "netrwPlugin",
        "tarPlugin",
        "tutor",
        "zipPlugin",
        "rplugin",
      },
    },
  },
})
