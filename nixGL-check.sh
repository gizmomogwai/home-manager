#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

configuration_directory=$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")

case "${*}" in
  --prefetch)
    # Copy the reported version and hash to modules/features/nixgl.nix.
    driver_version=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | sort --unique)
    if [[ ! $driver_version =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
      printf 'Expected one NVIDIA driver version, got: %s\n' "$driver_version" >&2
      exit 1
    fi
    printf 'nvidiaVersion: %s\n' "$driver_version"
    nix store prefetch-file "https://download.nvidia.com/XFree86/Linux-x86_64/$driver_version/NVIDIA-Linux-x86_64-$driver_version.run"
    exit
    ;;
  --build)
    home_path=$(nix build --no-link --print-out-paths \
      "$configuration_directory#homeConfigurations.\"$(id --user --name)@$(hostname)\".config.home.path")
    export PATH="$home_path/bin:$PATH"
    ;;
  --switch)
    home-manager switch --flake "$configuration_directory"
    ;;
  "") ;;
  *)
    printf 'Usage: %s [--prefetch | --build | --switch]\n' "$0" >&2
    exit 2
    ;;
esac

require_renderer() {
  local probe=$1 expected_renderer=$2 output
  shift 2
  output=$("$@")
  printf '%s\n' "$output"
  if [[ $output != *"$expected_renderer"* ]]; then
    printf '%s did not report the NVIDIA driver.\n' "$probe" >&2
    return 1
  fi
}

check-nixgl-version
# glxinfo and eglinfo only offer -B (brief); eglinfo only offers -p (platform).
require_renderer GLX 'OpenGL vendor string: NVIDIA' nixGL glxinfo -B
require_renderer EGL 'EGL vendor string: NVIDIA' nixGL eglinfo -B -p surfaceless
require_renderer Vulkan 'DRIVER_ID_NVIDIA_PROPRIETARY' nixVulkan vulkaninfo --summary
