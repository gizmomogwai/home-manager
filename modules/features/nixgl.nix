{
  config,
  inputs,
  lib,
  ...
}: {
  options.nvidiaVersion = lib.mkOption {
    type = lib.types.str;
    default = "595.112.07";
    description = "Host nvidia driver version nixGL is pinned to (see check-nixgl-version).";
  };
  options.nvidiaHash = lib.mkOption {
    type = lib.types.str;
    # Use nixGL-check.sh --prefetch to get the version and hash together.
    default = "sha256-Gjjs1Tii2mIypzMBhAY69Z6fyUbJCMylVb0HkJhIufA=";
    description = "Hash of the nvidia .run file (pure eval needs it). Update together with nvidiaVersion.";
  };

  config = {
    # lazy attr: only evaluated (and only buildable) on linux hosts that use it
    overlays = [
      (final: prev: {
        nixgl =
          import (prev.applyPatches {
            name = "nixGL-patched";
            src = inputs.nixgl;
            # upstream sets GBM_BACKENDS_PATH only for mesa; webkitgtk then loads mesa's dri_gbm.so
            # nixpkgs removed pcre (2026-10-25); nixGL's checkPhase still used pcregrep
            patches = [../../nixgl-nvidia-gbm.patch ../../nixgl-pcre2.patch];
          }) {
            pkgs = final;
            inherit (config) nvidiaVersion nvidiaHash;
          };
      })
    ];

    flake.modules.homeManager.nixgl-nvidia = {pkgs, ...}: {
      targets.genericLinux.nixGL.packages = pkgs.nixgl;
      targets.genericLinux.nixGL.defaultWrapper = "nvidia";
      home.packages = [
        pkgs.nixgl.nixGLNvidia
        pkgs.nixgl.nixVulkanNvidia
        # auto.nixGLDefault fetches the driver without hash (impure); same `nixGL` binary, pinned
        (pkgs.nixgl.nixGLCommon pkgs.nixgl.nixGLNvidia)
        (pkgs.runCommand "nixVulkan" {} ''
          mkdir -p $out/bin
          cp ${pkgs.nixgl.nixVulkanNvidia}/bin/nixVulkanNvidia-* $out/bin/nixVulkan
          chmod +x $out/bin/nixVulkan
        '')
        pkgs.vulkan-tools
        pkgs.mesa-demos

        (pkgs.writeShellScriptBin "check-nixgl-version" ''
          set -o errexit -o pipefail
          host_version=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | sort --unique)
          pinned_version=${lib.escapeShellArg config.nvidiaVersion}
          echo "Host Nvidia driver : $host_version"
          echo "NixGL pinned for   : $pinned_version"
          if [ "$host_version" = "$pinned_version" ]; then
            echo "OK: versions match"
          else
            echo "MISMATCH: update nvidiaVersion and nvidiaHash in ~/.config/home-manager/modules/features/nixgl.nix"
            exit 1
          fi
        '')
      ];
    };

    flake.modules.homeManager.nixgl-intel = {pkgs, ...}: {
      home.packages = [
        pkgs.nixgl.nixGLIntel
        pkgs.nixgl.nixVulkanIntel
      ];
      targets.genericLinux.nixGL.packages = pkgs.nixgl;
      targets.genericLinux.nixGL.defaultWrapper = "mesa";
    };
  };
}
