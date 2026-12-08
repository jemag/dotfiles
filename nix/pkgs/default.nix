{ pkgs }:
{
  azure-pipelines-language-server = import ./azure-pipelines-language-server { inherit pkgs; };
  chainctl = import ./chainctl.nix { inherit pkgs; };
  drawio-mcp-server = import ./drawio-mcp-server.nix { inherit pkgs; };
  javaLspScript = import ./java-lsp-script.nix { inherit pkgs; };
  leaf = import ./leaf.nix { inherit pkgs; };
  learn-harness = import ./learnharness.nix { inherit pkgs; };
  mcp-whisker-go = import ./mcp-whisker-go.nix { inherit pkgs; };
  network-doctor = import ./network-doctor.nix { inherit pkgs; };
  opencode-model-router = import ./opencode-model-router.nix { inherit pkgs; };
  sbom-tools = import ./sbom-tools.nix { inherit pkgs; };
  sbomasm = import ./sbomasm.nix { inherit pkgs; };
  sbomqs = import ./sbomqs.nix { inherit pkgs; };
  tcping = import ./tcping.nix { inherit pkgs; };
  terraform-ls-terragrunt-shim = import ./terraform-ls-terragrunt-shim.nix { inherit pkgs; };
  terragrunt-ls = import ./terragrunt-ls.nix { inherit pkgs; };
  tuios = import ./tuios.nix { inherit pkgs; };
}
