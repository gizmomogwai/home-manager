{
  flake.modules.homeManager.herdr = {pkgs, ...}: {
    home.packages = with pkgs; [
      herdr
      herdr-desktop
      herdr-core
    ];

    # Configuration placeholders (check `herdr --help` / https://herdr.dev for the real keys):
    #
    # config file:
    # xdg.configFile."herdr/config.toml".text = ''
    #   # ...
    # '';
    #
    # environment:
    # home.sessionVariables.HERDR_SOMETHING = "...";
    #
    # shell shortcut:
    # programs.fish.shellAliases.h = "herdr";
  };
}
