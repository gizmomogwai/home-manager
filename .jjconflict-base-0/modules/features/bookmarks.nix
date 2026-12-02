{inputs, ...}: {
  flake.modules.homeManager.bookmarks = {
    config,
    pkgs,
    ...
  }: let
    system = pkgs.stdenv.hostPlatform.system;
    extract-bookmarks = inputs.extract-bookmarks-d.packages.${system}.default;
    fuzzed-delay = config.lib.nixGL.wrap inputs.fuzzed-delay.packages.${system}.default;
  in {
    home.packages = with pkgs; [
      extract-bookmarks
      fuzzed-delay
      (writeShellScriptBin "start-bookmark" ''
        # no arguments defaults to fuzzed-delay otherwise the program and parameters from the commandline are used
        [ $# -eq 0 ] && set -- ${fuzzed-delay}/bin/fuzzed-delay
        line=$(${extract-bookmarks}/bin/extract-bookmarks-d | "$@") || exit 0
        # The URL is the last field; pipes inside choice placeholders are not separators.
        [[ $line =~ (^|\|)(([^|{]|\{[^{}]*\}|\{)*)$ ]] || exit 1
        url=''${BASH_REMATCH[2]}
        [[ -n $url ]] || exit 0
        url=$(printf '%s\n' "$url" | ${fuzzed-delay}/bin/fuzzed-bookmark) || {
          bookmark_status=$?
          # fuzzed-bookmark returns 1 when the user cancels.
          [[ $bookmark_status == 1 ]] && exit 0
          exit "$bookmark_status"
        }
        echo "$url"
        ${
          if stdenv.hostPlatform.isDarwin
          then "open"
          else "xdg-open"
        } "$url"
      '')
    ];
  };
}
