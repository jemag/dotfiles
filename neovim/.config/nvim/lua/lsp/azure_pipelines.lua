-- Decides whether a YAML buffer is an Azure DevOps pipeline/template.
-- Used by both azure_pipelines_ls (attach) and yamlls (skip), so exactly one of them owns the buffer.
local M = {}

local PIPELINE_KEYS = { "steps", "jobs", "stages", "extends", "trigger", "pr", "schedules" }

function M.is_pipeline(bufnr)
  local path = vim.api.nvim_buf_get_name(bufnr)
  if path == "" or path:find("/%.github/") or path:find("%.gitlab%-ci") then
    return false
  end
  if vim.fs.basename(path):match("^azure%-pipelines.*%.ya?ml$") then
    return true
  end
  if not path:find("/pipelines/") then
    return false
  end
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 300, false)
  for _, l in ipairs(lines) do
    if l:match("^apiVersion:") or l:match("^kind:") then
      return false -- Kubernetes/Tekton manifest living in a pipelines/ dir
    end
  end
  for _, l in ipairs(lines) do
    for _, key in ipairs(PIPELINE_KEYS) do
      if l:match("^" .. key .. ":") then
        return true
      end
    end
  end
  return false
end

function M.root(bufnr)
  return vim.fs.root(bufnr, ".git") or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
end

return M
