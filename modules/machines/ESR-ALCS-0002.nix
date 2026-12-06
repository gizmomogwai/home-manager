{
  config,
  inputs,
  ...
}: {
  flake.homeConfigurations."christian-koestlin@ESR-ALCS-0002" = config.mkHome {
    system = "x86_64-linux";
    user = "christian-koestlin";
    homeDirectory = "/home/christian-koestlin";
    modules = with config.flake.modules.homeManager; [
      common
      linux
      nixgl-nvidia
      whisper
      inputs.rex.homeManagerModules.default
      {
        services.rex = {
          enable = true;
          tailscale = {
            enable = true;
            hostname = "rex-esr";
            allowTailnetMembers = true;
          };
        };
      }
    ];
  };
}
