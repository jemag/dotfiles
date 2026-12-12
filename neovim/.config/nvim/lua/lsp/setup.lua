local function configure_diagnostics()
  vim.diagnostic.config({
    virtual_text = false,
    update_in_insert = false,
    underline = true,
    severity_sort = true,
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = "",
        [vim.diagnostic.severity.WARN] = "",
        [vim.diagnostic.severity.INFO] = "🛈",
        [vim.diagnostic.severity.HINT] = "!",
      },
    },
    float = {
      focusable = true,
      style = "minimal",
      source = true,
      header = "",
    },
  })
end

-- https://github.com/jmbuhr/otter.nvim/issues/303 (draft fix: PR #304)
-- otter-ls (jmbuhr/otter.nvim) is an in-process server whose request() returns nothing,
-- so Client:request reports every request as failed (aerial: "Error requesting document
-- symbols"). It also never calls notify_reply_callback and passes params.context where
-- the request id belongs. Give it the RPC contract: return `true, id`, and complete the
-- request when otter answers.
--
-- otter also forwards each request to *every* client on the embedded-language buffer
-- (e.g. nushell + nu_lint) and answers once per client, but Neovim expects one reply per
-- request (buf_request_all would fire early, often with nu_lint's empty hover). Collapse
-- them: the first non-empty answer wins, else the last one. Remove once fixed upstream.

-- How many clients otter will forward this request to: mirrors otter/lsp/init.lua (language
-- at params.position, else the cursor -> that language's otter buffer -> its clients).
local function otter_responder_count(method, params)
  local ok, keeper = pcall(require, "otter.keeper")
  local uri = type(params) == "table" and params.textDocument and params.textDocument.uri
  if not ok or not uri then
    return 1
  end
  local main_nr = vim.uri_to_bufnr(uri)
  local raft = keeper.rafts[main_nr]
  if not raft then
    return 1
  end
  local pos = params.position and { params.position.line + 1, params.position.character }
  local lang = params.otter and params.otter.lang or keeper.get_current_language_context(main_nr, pos)
  local otter_nr = lang and raft.buffers[lang]
  if not otter_nr then
    return 1
  end
  return math.max(1, #vim.lsp.get_clients({ bufnr = otter_nr, method = method }))
end

local function is_empty_result(err, result)
  return err ~= nil or result == nil or (type(result) == "table" and vim.tbl_isempty(result))
end

local function fix_otter_request_result(client)
  if client._otter_request_fixed or not vim.startswith(client.name, "otter-ls") then
    return
  end
  client._otter_request_fixed = true
  local rpc_request = client.rpc.request
  local next_id = 0
  client.rpc.request = function(method, params, callback, notify_reply_callback)
    next_id = next_id + 1
    local id = next_id
    local remaining = otter_responder_count(method, params)
    local done = false
    local function finish(err, result)
      done = true
      if notify_reply_callback then
        notify_reply_callback(id)
      end
      callback(err, result, id)
    end
    rpc_request(method, params, function(err, result)
      if done then
        return
      end
      remaining = remaining - 1
      if remaining <= 0 or not is_empty_result(err, result) then
        finish(err, result)
      end
    end, notify_reply_callback)
    return true, id
  end
end

local function setup_default_lsp_config()
  local function on_init(client)
    if client.config.settings then
      client:notify("workspace/didChangeConfiguration", { settings = client.config.settings })
    end
  end

  vim.lsp.config("*", {
    capabilities = require("lsp.handlers").capabilities,
    on_init = on_init,
  })

  -- Shared buffer setup runs from LspAttach rather than the "*" on_attach: configs merge by
  -- replacement, so any server whose lspconfig defines on_attach (terraformls, clangd,
  -- rust_analyzer, ts_ls, tinymist) would otherwise lose our keymaps.
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if client then
        fix_otter_request_result(client)
        require("lsp.handlers").on_attach(client, args.buf)
        -- zls answers the first semanticTokens request before it has analysed imports
        -- (everything comes back as `variable`, hiding treesitter's type/member colours)
        -- and never sends a refresh request, so re-request once it has had time to settle.
        if client.name == "zls" then
          for _, delay in ipairs({ 500, 3000 }) do
            vim.defer_fn(function()
              if vim.api.nvim_buf_is_valid(args.buf) then
                vim.lsp.semantic_tokens.force_refresh(args.buf)
              end
            end, delay)
          end
        end
      end
    end,
  })
end

local function enable_lsp_servers()
  vim.lsp.enable({
    "angularls",
    "ansiblels",
    "azure_pipelines_ls",
    "bashls",
    "bicep",
    "clangd",
    "dockerls",
    "emmylua_ls",
    "golangci_lint_ls",
    "gopls",
    "helm_ls",
    "html",
    "jsonls",
    "jsonnet_ls",
    "marksman",
    "nixd",
    "nu_lint",
    "nushell",
    "rust_analyzer",
    "solargraph",
    "terraformls",
    "terragrunt_ls",
    "tinymist",
    "ts_ls",
    "vimls",
    -- "yamlls",
    "zls",
  })

  vim.keymap.set("n", "<leader>lH", function()
    local clients = vim.lsp.get_clients({ name = "harper_ls" })
    if #clients > 0 then
      vim.lsp.enable("harper_ls", false)
      for _, client in ipairs(clients) do
        client:stop()
      end
      vim.notify("Harper disabled")
    else
      vim.lsp.enable("harper_ls")
      vim.notify("Harper enabled")
    end
  end, { desc = "Toggle Harper LSP" })
end

local function init()
  configure_diagnostics()
  setup_default_lsp_config()
  enable_lsp_servers()
  -- vim.lsp.set_log_level(0)
end

init()
