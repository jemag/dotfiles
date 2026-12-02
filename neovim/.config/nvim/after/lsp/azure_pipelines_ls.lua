local ap = require("lsp.azure_pipelines")

return {
  -- lspconfig default root_markers = { "azure-pipelines.yml" } never matches template repos.
  root_dir = function(bufnr, on_dir)
    if ap.is_pipeline(bufnr) then
      on_dir(ap.root(bufnr))
    end
  end,
  settings = {
    yaml = {
      schemas = {
        -- root_dir already restricts which buffers attach, so match everything it sees.
        ["https://raw.githubusercontent.com/microsoft/azure-pipelines-vscode/master/service-schema.json"] = "/*",
      },
    },
  },
}
