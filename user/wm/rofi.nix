{
  pkgs,
  lib,
  systemSettings,
  ...
}:
let
  launcher = "pkill rofi || rofi -show drun";
  dmenu = {
    package = pkgs.rofi;
    command = "rofi -dmenu -i";
    prompt = p: "-p '${p}'";
  };
in
{
  imports = [
    (import ./dmenu.nix {
      inherit
        pkgs
        lib
        systemSettings
        dmenu
        ;
    })
  ];

  # rofi config
  programs.rofi = {
    enable = true;
    settings = {
      modes = [
        "drun"
      ];
      display-drun = "Applications:";
      show-icons = true;
      # different font size than stylix settings
      # font = lib.mkForce "${config.stylix.fonts.monospace.name} 12";
    };
  };

  # window managers and their hotkeys
  wayland.windowManager.sway.config.keybindings = {
    "Mod4+d" = "exec ${launcher}";
  };
  wayland.windowManager.hyprland.extraLuaFiles = {
    "launcher" = {
      content = ''
        hl.bind("SUPER + D", hl.dsp.exec_cmd("${launcher}"))
      '';
      autoLoad = true;
    };
  };
}
