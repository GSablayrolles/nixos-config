{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkIf;
  cfg = config.home-config.desktop.wayland;

  bezier = name: X0: Y0: X1: Y1: {
    _args = [
      name
      {
        type = "bezier";
        points = [
          [
            X0
            Y0
          ]
          [
            X1
            Y1
          ]
        ];
      }
    ];
  };

  animation =
    leaf: speed: bezier: style:
    {
      inherit leaf speed bezier;
      enabled = true;
    }
    // (if style == null then { } else { inherit style; });
in
{
  wayland.windowManager.hyprland.settings = mkIf cfg.hyprland.enable {

    config = {
      general = {
        gaps_in = 2;
        gaps_out = 4;
        border_size = 2;
        layout = "dwindle";
      };

      decoration = {
        rounding = 6;
        active_opacity = 1.0;
        inactive_opacity = 0.95;
        fullscreen_opacity = 1.0;

        shadow = {
          enabled = false;
        };

        blur = {
          enabled = true;
          size = 5;
          passes = 3;
          new_optimizations = true;
          ignore_opacity = true;
        };
      };
    };

    curve = [
      (bezier "easein" 0.11 0 0.5 0)
      (bezier "easeout" 0.5 1 0.89 1)
      (bezier "easeinback" 0.36 0 0.66 (-0.56))
      (bezier "easeoutback" 0.34 1.56 0.64 1)
      (bezier "easeinoutback" 0.68 (-0.6) 0.32 1.6)
    ];

    animation = [
      (animation "windowsIn" 3 "easeoutback" "slide top")
      (animation "windowsOut" 3 "easeinoutback" "slide bottom")
      (animation "windowsMove" 3 "easeoutback" null)
      (animation "workspaces" 2 "easeoutback" "slide")
      (animation "fadeIn" 3 "easeout" null)
      (animation "fadeOut" 3 "easein" null)
      (animation "fadeSwitch" 3 "easeout" null)
      (animation "fadeShadow" 3 "easeout" null)
      (animation "fadeDim" 3 "easeout" null)
      (animation "border" 3 "easeout" null)
    ];

    layer_rule = [
      {
        match.namespace = "^swaync-control-center$";
        blur = false;
      }
      {
        match.namespace = "^swaync-notification-window$";
        blur = true;
      }
      {
        match.namespace = "^swaync-control-center$";
        ignore_alpha = 0;
      }
      {
        match.namespace = "^swaync-notification-window$";
        ignore_alpha = 0;
      }
      {
        match.namespace = "^swaync-control-center$";
        ignore_alpha = 0.5;
      }
      {
        match.namespace = "^swaync-notification-window$";
        ignore_alpha = 0.5;
      }

    ];

  };
}
