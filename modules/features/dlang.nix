{
  flake.modules.homeManager.dlang = {pkgs, ...}: let
    release =
      {
        aarch64-darwin = {
          platform = "osx-arm64";
          hash = "sha256-Hpc42K1Hgat5f3hz1SWhlVDLBs+15nkdNixN9oK25cY=";
        };
        x86_64-linux = {
          platform = "linux-x86_64";
          hash = "sha256-t7xal7jq0xOmg3SmX5zlKfUe1dNzyetMYv7FImA9las=";
        };
      }
      .${pkgs.stdenv.hostPlatform.system};
    # Use the upstream release until nixpkgs ships a version that handles split LDC configs.
    serve-d = pkgs.stdenvNoCC.mkDerivation (final: {
      pname = "serve-d";
      version = "0.9.1";
      src = pkgs.fetchurl {
        url = "https://github.com/Pure-D/serve-d/releases/download/v${final.version}/serve-d_${final.version}-${release.platform}.tar.gz";
        inherit (release) hash;
      };

      nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [pkgs.autoPatchelfHook];
      buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [pkgs.stdenv.cc.cc.lib];
      sourceRoot = ".";
      dontBuild = true;
      dontStrip = true;
      installPhase = ''
        runHook preInstall
        mkdir --parents "$out/bin"
        install --mode=755 serve-d "$out/bin/serve-d"
        runHook postInstall
      '';
    });
  in {
    home.packages = [
      pkgs.dub
      pkgs.ldc
      serve-d
    ];
  };
}
