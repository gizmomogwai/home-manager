{
  flake.modules.homeManager.dlang = {pkgs, ...}: let
    # serve-d reads ldc2.conf next to the ldc2 binary as a single file, but nixpkgs
    # ships a directory of fragments. The real LDC binary stays in the original
    # package, so it never sees this extra file.
    ldc = pkgs.symlinkJoin {
      name = "ldc-with-flat-conf-${pkgs.ldc.version}";
      paths = [pkgs.ldc];
      # serve-d 0.7 cannot parse the append operator `~=`. Plain `=` is enough for its import path lookup.
      postBuild = "cat ${pkgs.ldc}/etc/ldc2.conf/*.conf | sed 's/~=/=/' > $out/bin/ldc2.conf";
    };
  in {
    home.packages = [
      pkgs.dub
      ldc
      pkgs.serve-d
    ];
  };
}
