{
  flake.modules.homeManager.dlang = {pkgs, ...}: let
    dcd = pkgs.stdenv.mkDerivation rec {
      pname = "dcd";
      version = "0.19.4";

      src = pkgs.fetchFromGitHub {
        owner = "dlang-community";
        repo = "DCD";
        rev = "v${version}";
        fetchSubmodules = true;
        hash = "sha256-dPnhwsMLLWBgWxb2wi93BIq1xPGPjqKNC2KYa2fsb3o=";
      };

      nativeBuildInputs = [pkgs.ldc];

      # The makefile reads the version from git, which is not available here.
      buildPhase = ''
        runHook preBuild
        mkdir -p bin
        echo v${version} > bin/githash.txt
        make --old-file=githash ldc
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        install -Dm755 bin/dcd-client bin/dcd-server --target-directory $out/bin
        runHook postInstall
      '';

      meta = {
        description = "D Completion Daemon, an auto-complete program for D";
        homepage = "https://github.com/dlang-community/DCD";
        mainProgram = "dcd-client";
      };
    };
  in {
    home.packages = [dcd];
  };
}
