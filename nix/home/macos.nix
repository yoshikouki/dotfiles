{ config, lib, pkgs, ... }:
let
  # Pinned release binaries for host metrics; yoshikouki/agent runs the collector.
  telegraf = pkgs.callPackage ../packages/telegraf.nix { };
  macmon = pkgs.callPackage ../packages/macmon.nix { };
  # mise installs the chrome-devtools CLI (mise/config.toml); its package carries the skill for that version.
  chromeDevtoolsCliSkill = "${config.home.homeDirectory}/.local/share/mise/installs/npm-chrome-devtools-mcp/latest/node_modules/chrome-devtools-mcp/skills/chrome-devtools-cli";
in
{
  imports = [ ./macos-shortcuts.nix ];
  home.packages = [ telegraf macmon ] ++ (with pkgs; [
    # Installing DB tools does not enable database services.
    mysql84 postgresql_17
    # Xcode itself is managed by Apple's tools.
    mas xcodegen xcbeautify swiftformat swiftlint ios-deploy fastlane cocoapods
    (pkgs.callPackage ../packages/xcode-build-server.nix { })
  ]);

  # Agents debug pages through the chrome-devtools CLI. Its daemon and Chrome otherwise run until stopped,
  # and it must launch its own Chrome instead of attaching to the one in daily use.
  # A file an agent or the package wrote there is replaced.
  xdg.configFile."cd4a/config.json" = {
    text = builtins.toJSON { autoConnect = false; idleTimeout = "10m"; };
    force = true;
  };

  # Codex, Claude Code and Antigravity. A link made by hand or by a plugin is replaced.
  home.file = lib.genAttrs [
    ".agents/skills/chrome-devtools-cli"
    ".claude/skills/chrome-devtools-cli"
    ".gemini/config/skills/chrome-devtools-cli"
  ] (_: {
    source = config.lib.file.mkOutOfStoreSymlink chromeDevtoolsCliSkill;
    force = true;
  });
}
