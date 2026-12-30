# NOTE: temporary fix for https://github.com/NixOS/nixpkgs/issues/513245
[
  (_: prev: {
    openldap = prev.openldap.overrideAttrs {
      doCheck = !prev.stdenv.hostPlatform.isi686;
    };
  })
  # nixpkgs' strata-cli 0.2.31 reports control 0.1.80; the Qwen4 (q4_lite) engines in Strata's
  # update feed need control >= 0.1.84, so `strata launch` finds "no engine for this computer".
  # Drop this once nixpkgs ships a newer strata-cli.
  (_: prev: {
    strata-cli = prev.strata-cli.overrideAttrs (_: rec {
      version = "0.2.47";
      src = prev.fetchFromGitHub {
        owner = "Niko1221";
        repo = "Strata";
        tag = "v${version}";
        hash = "sha256-g9Fy//E3fYfYg+AY5jNVuidp3RMxwwKBeghtFmauL9w=";
      };
    });
  })
]
