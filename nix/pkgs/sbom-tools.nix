{ pkgs }:

# Upstream release binary: building from source (fat LTO, codegen-units = 1)
# exhausts memory under WSL.
pkgs.stdenv.mkDerivation (finalAttrs: {
  pname = "sbom-tools";
  version = "0.4.0";

  src = pkgs.fetchurl {
    url = "https://github.com/sbom-tool/sbom-tools/releases/download/v${finalAttrs.version}/sbom-tools-linux-x86_64.tar.gz";
    hash = "sha256-lOJEf3BIBZsm8j27yodTfzcR3fKHGr9mjCeCm287hvg=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    pkgs.autoPatchelfHook
    pkgs.installShellFiles
  ];

  buildInputs = [ pkgs.stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall
    install -Dm755 sbom-tools $out/bin/sbom-tools
    runHook postInstall
  '';

  # The hook only patches in fixupPhase; patch now so the binary can run to
  # generate completions and the man page. HOME redirected for its config dir.
  postInstall = ''
    autoPatchelf $out/bin
    export HOME=$TMPDIR
    installShellCompletion --cmd sbom-tools \
      --bash <($out/bin/sbom-tools completions bash) \
      --fish <($out/bin/sbom-tools completions fish) \
      --zsh <($out/bin/sbom-tools completions zsh)
    $out/bin/sbom-tools man > sbom-tools.1
    installManPage sbom-tools.1
  '';

  meta = {
    description = "Semantic SBOM diff, quality scoring and compliance validation for CycloneDX/SPDX";
    homepage = "https://github.com/sbom-tool/sbom-tools";
    license = pkgs.lib.licenses.mit;
    sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "sbom-tools";
  };
})
