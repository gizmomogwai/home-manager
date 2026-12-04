{
  flake.modules.homeManager.darwin = {pkgs, ...}: let
    rex-app = pkgs.stdenvNoCC.mkDerivation rec {
      pname = "rex-app";
      version = "1.0.0-2275";

      src = pkgs.fetchurl {
        # Resolve the latest stable release at https://blob.superlogical.com/download/rex-app/stable/latest.dmg.
        url = "https://dl.superlogical.com/public/rex-app/stable/Rex-${version}.dmg";
        hash = "sha256-bDkZ7sG1zKglqY/LvMSTadlmOuCRzz7IHbShTUCkbb0=";
      };

      nativeBuildInputs = [pkgs.undmg];
      sourceRoot = "Rex.app";
      dontConfigure = true;
      dontBuild = true;
      dontFixup = true; # Preserve the signed app bundle.

      installPhase = ''
        runHook preInstall
        mkdir --parents "$out/Applications/Rex.app"
        cp --recursive . "$out/Applications/Rex.app"
        runHook postInstall
      '';

      meta = {
        description = "Native Rex terminal application";
        homepage = "https://www.superlogical.com/rex";
        license = pkgs.lib.licenses.unfree;
        platforms = pkgs.lib.platforms.darwin;
        sourceProvenance = [pkgs.lib.sourceTypes.binaryNativeCode];
      };
    };
  in {
    home.packages = with pkgs; [
      choose-gui
      kanata
      raycast
      rex-app
      vlc-bin
    ];
    home.sessionVariables = {
      CK_OS = "osx";
    };
  };
}
