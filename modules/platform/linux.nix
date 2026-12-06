{inputs, ...}: {
  flake.modules.homeManager.linux = {
    config,
    pkgs,
    ...
  }: {
    home.packages = with pkgs; [
      #      bambu-studio
      #      dive
      evince
      gimp
      (config.lib.nixGL.wrap inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default)
      rmpc
      rofi
      rofi-calc
      taglib
      vlc
    ];
    home.sessionVariables = {
      CK_OS = "linux";
    };
    services.picom = {
      enable = true;
      package = config.lib.nixGL.wrap pkgs.picom-pijulius;
      backend = "glx";
      shadow = true;
      settings = {
        corner-radius = 10;
        wintypes = {
          menu = {
            shadow = false;
            blur-background = false;
          };
          dropdown_menu = {
            shadow = false;
            blur-background = false;
          };
          popup_menu = {
            shadow = false;
            blur-background = false;
          };
          utility = {
            shadow = false;
            blur-background = false;
          };
        };
      };
    };
    # non-NixOS: puts ~/.nix-profile/share into XDG_DATA_DIRS so rofi drun sees home-manager .desktop files
    targets.genericLinux.enable = true;
  };
}
