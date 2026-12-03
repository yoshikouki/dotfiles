{ pkgs, ... }:
let
  # Both release channels predate the Ruby options in the shared mise lockfile.
  mise = pkgs.callPackage ../packages/mise.nix { };
in
{
  home.packages = with pkgs; [
    gh ghq jq tree coreutils
    direnv bat eza fd fzf ripgrep zoxide
    delta difftastic lazygit neovim tree-sitter tmux yazi
    turso-cli
    mise
    curl
  ];
}
