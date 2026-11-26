{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkIf;
  cfg = config.home-config.desktop.wayland;

  lua = lib.generators.mkLuaInline;
in
{
  imports = [
    ./binds.nix
    ./window-bind.nix
    ./decoration.nix
    ./hyprlock
    ./wlogout
  ];

  wayland.windowManager.hyprland = mkIf cfg.hyprland.enable {
    enable = true;
    systemd.enable = false;

    configType = "lua";
    xwayland.enable = true;

    settings = {

      on =
        let
          swaync = lib.getExe' pkgs.swaynotificationcenter "swaync";
          hypridle = lib.getExe pkgs.hypridle;
        in
        [
          {
            _args = [
              "hyprland.start"
              (lua ''
                function()
                  hl.exec_cmd("${hypridle}")
                  hl.exec_cmd("${swaync}")
                end
              '')
            ];
          }
        ];

      env = [
        {
          _args = [
            "ELECTRON_OZONE_PLATFORM_HINT"
            "auto"
          ];
        }
        {
          _args = [
            "NIXOS_OZONE_WL"
            "1"
          ];
        }
        {
          _args = [
            "WLR_NO_HARDWARE_CURSORS"
            "1"
          ];
        }
      ];

      config = {

        input = {
          kb_layout = "fr,us";
          touchpad = {
            disable_while_typing = false;
            natural_scroll = true;
          };
        };

        misc = {
          mouse_move_enables_dpms = true;
          focus_on_activate = true;
        };

        render = {
          cm_auto_hdr = 0;
        };
      };

      gesture = [
        {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        }
      ];

    };
  };
}
