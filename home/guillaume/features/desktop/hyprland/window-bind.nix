{
  lib,
  config,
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
  bindOpts = key: action: opts: {
    _args = [
      key
      action
      opts
    ];
  };

  workspaces = (map toString (lib.range 0 9)) ++ (map (n: "F${toString n}") (lib.range 1 12));
  # Map keys to hyprland directions
  directions = rec {
    left = "l";
    right = "r";
    up = "u";
    down = "d";
    h = left;
    l = right;
    k = up;
    j = down;
  };

  # Map numbers to azerty characters
  azerty = {
    "1" = "ampersand";
    "2" = "eacute";
    "3" = "quotedbl";
    "4" = "apostrophe";
    "5" = "parenleft";
    "6" = "minus";
    "7" = "egrave";
    "8" = "underscore";
    "9" = "ccedilla";
    "0" = "agrave";
  };

  toAzerty = n: if (builtins.elem n (lib.attrNames azerty)) then azerty.${n} else n;
in
{
  wayland.windowManager.hyprland.settings = mkIf cfg.hyprland.enable {
    bind = [

      (bindOpts "SUPER + mouse:272" (dsp "window.drag()") {
        mouse = true;
      })

      (bindOpts "SUPER + mouse:273" (dsp "window.resize()") {
        mouse = true;
      })
      (bind "SUPER + SHIFT + Q" (dsp "window.close()"))
      (bind "SUPER + SHIFT + E" (dsp "exit()"))

      (bind "SUPER + F" (dsp ''window.fullscreen({ mode = "fullscreen" })''))
      (bind "SUPER + SHIFT + F" (dsp ''window.fullscreen({ mode = "fullscreen" })''))
      (bind "SUPER + SHIFT + SPACE" (dsp ''window.float({ action = "toggle" })''))

      # (bind "SUPER + G" (dsp "group.toggle()"))
      # "SUPER,b,changegroupactive,f"
      # "SUPER + SHIFT,r,changegroupactive,r"
      (bind "SUPER + U" (dsp ''workspace.toggle_special("U")''))
      (bind "SUPER + SHIFT + U" (dsp ''window.move({ workspace = "special:U", follow = true })''))

      (bind "SUPER + I" (dsp ''workspace.toggle_special("I")''))
      (bind "SUPER + SHIFT + I" (dsp ''window.move({ workspace =   "special:I" , follow = true })''))

    ]
    ++
      # Change workspace
      (map (n: (bind "SUPER + ${toAzerty n}" (dsp "focus({ workspace = ${n} })"))) workspaces)
    ++
      # Move window to workspace
      (map (
        n: (bind "SUPER + SHIFT + ${toAzerty n}" (dsp "window.move({ workspace = ${n}, follow = true })"))
      ) workspaces)
    ++
      # Move focus
      (lib.mapAttrsToList (
        key: direction: (bind "SUPER + ${key}" (dsp "focus({ direction = ${direction} })"))
      ) directions)
    ++
      # Swap windows
      (lib.mapAttrsToList (
        key: direction: (bind "SUPER + SHIFT + ${key}" (dsp "window.swap({ direction = ${direction} })"))
      ) directions)
    ++
      # Move monitor focus
      (lib.mapAttrsToList (
        key: direction: (bind "SUPER + CONTROL + ${key}" (dsp "focus({ monitor = ${direction} })"))
      ) directions)
    ++
      # Move window to other monitor
      (lib.mapAttrsToList (
        key: direction:
        (bind "SUPER + CONTROL +  SHIFT + ${key}" (dsp "window.move({ monitor = ${direction} })"))
      ) directions)
    ++
      # Move workspace to other monitor
      (lib.mapAttrsToList (
        key: direction: (bind "SUPER + ALT + ${key}" (dsp "workspace.move({ monitor = ${direction} })"))
      ) directions);
  };
}
