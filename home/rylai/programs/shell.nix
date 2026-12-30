{ ... }:

{
  home.shellAliases = {
    brave-dev = "brave --remote-debugging-address=127.0.0.1 --remote-debugging-port=9222 --user-data-dir=\"$HOME/.config/brave-dev\" &>/dev/null & disown";
    ecc-agy = "/home/rylai/Documents/github-clones/ecc-agy.sh";
    wallust-studio = "$HOME/scripts/wallust-studio.sh";
    colors = "$HOME/scripts/wallust-studio.sh";
    claude-y = "claude --dangerously-skip-permissions";
  };

  programs.bash.enable = true;

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      size = 10000;
      share = true;
    };
  };
}
