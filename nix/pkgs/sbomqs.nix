{ pkgs }:

pkgs.buildGoModule rec {
  pname = "sbomqs";
  version = "2.1.4";

  src = pkgs.fetchFromGitHub {
    owner = "interlynk-io";
    repo = "sbomqs";
    rev = "v${version}";
    hash = "sha256-w/4sGCPc9ItM+swvSOsqCQR75M4q9E7P57fj+NmMSvE=";
  };

  vendorHash = "sha256-3i7A5YJmTpHV4dpb66dZKoVTwmudBpmEc7wq60d34z0=";

  ldflags = [
    "-s"
    "-w"
    "-X sigs.k8s.io/release-utils/version.gitVersion=v${version}"
    "-X sigs.k8s.io/release-utils/version.gitTreeState=clean"
  ];

  nativeBuildInputs = [ pkgs.installShellFiles ];

  postInstall = ''
    installShellCompletion --cmd sbomqs \
      --bash <($out/bin/sbomqs completion bash) \
      --fish <($out/bin/sbomqs completion fish) \
      --zsh <($out/bin/sbomqs completion zsh)
  '';

  meta = {
    description = "SBOM quality score - quality metrics for your SBOMs";
    homepage = "https://github.com/interlynk-io/sbomqs";
    license = pkgs.lib.licenses.asl20;
    mainProgram = "sbomqs";
  };
}
