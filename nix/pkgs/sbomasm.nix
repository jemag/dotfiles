{ pkgs }:

pkgs.buildGoModule rec {
  pname = "sbomasm";
  version = "2.1.3";

  src = pkgs.fetchFromGitHub {
    owner = "interlynk-io";
    repo = "sbomasm";
    rev = "v${version}";
    hash = "sha256-CPcdHdObBmE11aBLXuoTxt0OdQB8yXOc50A0hLMYczc=";
  };

  vendorHash = "sha256-Zkdw9i3qWptM8cL7xv0SOKCLXj2KCt0ts6P0AIBU+kM=";

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X sigs.k8s.io/release-utils/version.gitVersion=v${version}"
    "-X sigs.k8s.io/release-utils/version.gitTreeState=clean"
  ];

  # e2e golden file expects the unstamped "sbomasm-devel" tool string,
  # which no longer matches once gitVersion is set via ldflags.
  checkFlags = [ "-skip=^TestSbomasmEdit$" ];

  nativeBuildInputs = [ pkgs.installShellFiles ];

  postInstall = ''
    installShellCompletion --cmd sbomasm \
      --bash <($out/bin/sbomasm completion bash) \
      --fish <($out/bin/sbomasm completion fish) \
      --zsh <($out/bin/sbomasm completion zsh)
  '';

  meta = {
    description = "SBOM assembler - a tool for editing and assembling SBOMs";
    homepage = "https://github.com/interlynk-io/sbomasm";
    license = pkgs.lib.licenses.asl20;
    mainProgram = "sbomasm";
  };
}
