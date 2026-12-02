{
  flake.modules.homeManager.desktop-apps = {
    config,
    pkgs,
    ...
  }: let
    openGLApps = with pkgs; [
      firefox
      google-chrome
      slack
    ];
  in {
    home.packages =
      map config.lib.nixGL.wrap openGLApps
      ++ (with pkgs; [
        openscad
        meld
        spotify
        vscode
        zeal
      ]);
  };
}
