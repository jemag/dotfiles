{ pkgs }:

let
  version = "0.9.4";
in
pkgs.buildNpmPackage {
  pname = "azure-pipelines-language-server";
  inherit version;

  # npm tarball, not GitHub: it ships the compiled out/server.js, and upstream's lockfile points at
  # a pkgs.dev.azure.com feed. The vendored lock (generated with --registry=https://registry.npmjs.org)
  # must be regenerated when bumping the version:
  #   npm install --package-lock-only --ignore-scripts --registry=https://registry.npmjs.org
  src = pkgs.fetchzip {
    url = "https://registry.npmjs.org/azure-pipelines-language-server/-/azure-pipelines-language-server-${version}.tgz";
    hash = "sha256-sgOEcjoUqWJDNAqv/pX9aExOS5RxhT0fY18qQ5ba1Fo=";
  };

  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-fsZehgqpL5ewsHmZDJQPh6vVfIQlXgaaTNQE6fThniI=";
  dontNpmBuild = true; # already compiled; devDeps are pruned at install

  meta = {
    description = "Language server for Azure DevOps pipeline YAML";
    homepage = "https://github.com/microsoft/azure-pipelines-language-server";
    license = pkgs.lib.licenses.mit;
    mainProgram = "azure-pipelines-language-server";
  };
}
