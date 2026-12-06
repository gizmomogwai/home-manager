{inputs, ...}: {
  flake.modules.homeManager.cli-tools = {
    lib,
    pkgs,
    ...
  }: let
    diskonaut = pkgs.rustPlatform.buildRustPackage {
      pname = "diskonaut-ng";
      version = "0.13.2";
      src = inputs.diskonaut;
      cargoLock.lockFile = "${inputs.diskonaut}/Cargo.lock";
      meta = {
        description = "Terminal disk space navigator";
        homepage = "https://github.com/neunenak/diskonaut";
        license = lib.licenses.mit;
        mainProgram = "diskonaut";
      };
    };
    sff = pkgs.stdenv.mkDerivation (finalAttributes: {
      pname = "sff";
      version = "1.3";
      src = pkgs.fetchFromGitea {
        domain = "codeberg.org";
        owner = "sylphenix";
        repo = "sff";
        rev = finalAttributes.version;
        hash = "sha256-J45bxHIPJ9mzVpI6DJWoh9cXRUGRsUXiomcNivi6J7Y=";
      };
      nativeBuildInputs = [pkgs.makeWrapper];
      buildInputs = [pkgs.ncurses];
      makeFlags = ["PREFIX=$(out)"];
      postPatch = ''
        substituteInPlace sff.c --replace-fail /usr/local/lib/sff "$out/lib/sff"
      '';
      postInstall = ''
        wrapProgram "$out/bin/sff" --prefix PATH : ${lib.makeBinPath (
          with pkgs;
            [
              bash
              coreutils
              file
              findutils
              gnused
              less
              vim
            ]
            ++ lib.optionals stdenv.hostPlatform.isLinux [xdg-utils]
        )}
      '';
      doInstallCheck = true;
      installCheckPhase = ''
        runHook preInstallCheck
        # -v prints the version; sff has no long option.
        test "$("$out/bin/sff" -v)" = "sff ${finalAttributes.version}"
        test -x "$out/lib/sff/sff-extfunc"
        test -x "$out/lib/sff/plugins/fzf-find"
        runHook postInstallCheck
      '';
      meta = {
        description = "Simple and fast terminal file manager";
        homepage = "https://codeberg.org/sylphenix/sff";
        license = lib.licenses.bsd2;
        mainProgram = "sff";
        platforms = lib.platforms.unix;
      };
    });
  in {
    home.packages = with pkgs; [
      alejandra
      babelfish
      byobu
      devenv
      ditaa
      fastfetch
      fd
      ffmpeg
      fzf
      gdu
      gh
      git
      git-lfs
      git-repo
      htop
      httpie
      jq
      jujutsu
      just
      jj-starship
      lazyjj
      lua
      nix-tree
      nvd
      pandoc
      pi-coding-agent
      poppler-utils
      rclone
      ripgrep
      rsync
      rtk
      sff
      sfm
      tealdeer
      tig
      tree
      diskonaut
    ];
  };
}
