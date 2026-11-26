{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf;
  cfg = config.home-config.desktop.wayland;

  lua = lib.generators.mkLuaInline;
  dsp = s: lua "hl.dsp.${s}";
  bind = key: action: {
    _args = [
      key
      action
    ];
  };
in
{
  wayland.windowManager.hyprland.settings = mkIf cfg.hyprland.enable {
    bind =
      let
        brightnessctl = "${pkgs.brightnessctl}/bin/brightnessctl";
        pactl = "${pkgs.pulseaudio}/bin/pactl";
        hyprlock = "${pkgs.hyprlock}/bin/hyprlock";
        swaync-client = "${pkgs.swaynotificationcenter}/bin/swaync-client";
        grimblast = "${pkgs.grimblast}/bin/grimblast";
        terminal = config.home.sessionVariables.TERMINAL;
        killall = "${pkgs.killall}/bin/killall";
      in
      [
        # Brightness
        (bind "XF86MonBrightnessUp" (dsp ''exec_cmd("${brightnessctl} set +5%")''))
        (bind "XF86MonBrightnessDown" (dsp ''exec_cmd("${brightnessctl} set 5%-")''))

        # Volume
        (bind "XF86AudioRaiseVolume" (dsp ''exec_cmd("${pactl} set-sink-volume @DEFAULT_SINK@ +5%")''))
        (bind "XF86AudioLowerVolume" (dsp ''exec_cmd("${pactl} set-sink-volume @DEFAULT_SINK@ -5%")''))
        (bind "SHIFT + XF86AudioRaiseVolume" (
          dsp ''exec_cmd("${pactl} set-sink-volume @DEFAULT_SINK@ +1%")''
        ))
        (bind "SHIFT + XF86AudioLowerVolume" (
          dsp ''exec_cmd("${pactl} set-sink-volume @DEFAULT_SINK@ -1%")''
        ))
        (bind "XF86AudioMute" (dsp ''exec_cmd("${pactl} set-sink-mute @DEFAULT_SINK@ toggle")''))
        (bind "SHIFT + XF86AudioMute" (
          dsp ''exec_cmd("${pactl} set-source-mute @DEFAULT_SOURCE@ toggle")''
        ))
        (bind "XF86AudioMicMute" (dsp ''exec_cmd("${pactl} set-source-mute @DEFAULT_SOURCE@ toggle")''))

        (bind "SUPER + T" (dsp ''exec_cmd("${terminal}")''))

        (bind "SUPER + C" (dsp ''exec_cmd("cliphist list | rofi -dmenu | cliphist decode | wl-copy")'')) # Clipboard manager

        # Screenshotting
        (bind "Print" (dsp ''exec_cmd("${grimblast} --notify copy area")''))
        (bind "ALT + Print" (dsp ''exec_cmd("${grimblast} --notify save area")''))
        (bind "SHIFT + Print" (dsp ''exec_cmd("${grimblast}  --notify copy active")''))
        (bind "CONTROL + Print" (dsp ''exec_cmd("${grimblast} --notify copy screen")''))
        (bind "SUPER + Print" (dsp ''exec_cmd("${grimblast} --notify copy window")''))

        # Launcher
        (bind "SUPER + X" (dsp ''exec_cmd("rofi -show drun -sidebar-mode")''))
        (bind "SUPER + SHIFT + X" (dsp ''exec_cmd("rofi -show run")''))
        (bind "SUPER + tab" (dsp ''exec_cmd("rofi -show window")''))

        # Waybar
        (bind "SUPER + SHIFT + w" (dsp ''exec_cmd("${killall} -SIGUSR1 .waybar-wrapped")''))

        # Wlogout
        (bind "SUPER + SHIFT + a" (dsp ''exec_cmd("pkill -x wlogout || wlogout -b 4")''))

        # Screen lock
        (bind "SUPER + Escape" (dsp ''exec_cmd("${hyprlock}")''))
        (bind "SUPER + l" (dsp ''exec_cmd("${hyprlock}")''))

        # Notification manager
        (bind "SUPER + w" (dsp ''exec_cmd("${swaync-client} -t")'')) # cp closes

        # Bluetooth
        (bind "SUPER + p" (dsp ''exec_cmd("blueman-manage")''))
      ];
  };
}
