{
  flake.modules.homeManager.hyprland-binds =
    { lib, ... }:
    let
      inherit (lib.generators) mkLuaInline toLua;

      mod = "SUPER";
      terminal = "ghostty";
      noctalia = "noctalia msg";

      # Builds an hl.bind call from a key combo, a Lua dispatcher, and optional flags
      bind = key: dsp: {
        _args = [
          key
          (mkLuaInline dsp)
        ];
      };
      bindWith = key: dsp: opts: {
        _args = [
          key
          (mkLuaInline dsp)
          opts
        ];
      };

      exec = cmd: "hl.dsp.exec_cmd(${toLua { } cmd})";
      focus = dir: "hl.dsp.focus({ direction = ${toLua { } dir} })";

      lockedRepeat = {
        locked = true;
        repeating = true;
      };
      locked = {
        locked = true;
      };

      # Keys 1-9 map to workspaces 1-9, and key 0 maps to workspace 10
      workspaceBinds = lib.concatMap (
        i:
        let
          key = toString (lib.mod i 10);
          ws = toString i;
        in
        [
          (bind "${mod} + ${key}" "hl.dsp.focus({ workspace = ${ws} })")
          (bind "${mod} + SHIFT + ${key}" "hl.dsp.window.move({ workspace = ${ws} })")
        ]
      ) (lib.range 1 10);
    in
    {
      wayland.windowManager.hyprland.settings.bind = [
        (bind "${mod} + Return" (exec terminal))
        (bind "${mod} + SHIFT + Q" "hl.dsp.window.close()")
        (bind "${mod} + SHIFT + M" "hl.dsp.exit()")
        (bind "${mod} + V" ''hl.dsp.window.float({ action = "toggle" })'')
        (bind "${mod} + D" (exec "${noctalia} panel-toggle launcher"))
        (bind "${mod} + S" (exec "${noctalia} panel-toggle control-center"))
        (bind "${mod} + SHIFT + V" (exec "${noctalia} panel-toggle clipboard"))
        (bind "${mod} + comma" (exec "${noctalia} settings-toggle"))
        (bind "ALT + Tab" (exec "${noctalia} window-switcher hold"))
        (bind "${mod} + SHIFT + L" (exec "${noctalia} session lock"))
        (bind "${mod} + F" "hl.dsp.window.fullscreen()")
        (bind "${mod} + SHIFT + S" (exec "${noctalia} screenshot-region"))

        (bind "${mod} + h" (focus "left"))
        (bind "${mod} + l" (focus "right"))
        (bind "${mod} + k" (focus "up"))
        (bind "${mod} + j" (focus "down"))

        (bind "${mod} + left" (focus "left"))
        (bind "${mod} + right" (focus "right"))
        (bind "${mod} + up" (focus "up"))
        (bind "${mod} + down" (focus "down"))

        (bindWith "XF86AudioRaiseVolume" (exec "${noctalia} volume-up") lockedRepeat)
        (bindWith "XF86AudioLowerVolume" (exec "${noctalia} volume-down") lockedRepeat)
        (bindWith "XF86AudioMute" (exec "${noctalia} volume-mute") lockedRepeat)
        (bindWith "XF86AudioMicMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") lockedRepeat)
        (bindWith "XF86MonBrightnessUp" (exec "${noctalia} brightness-up") lockedRepeat)
        (bindWith "XF86MonBrightnessDown" (exec "${noctalia} brightness-down") lockedRepeat)

        (bindWith "XF86AudioNext" (exec "${noctalia} media next") locked)
        (bindWith "XF86AudioPause" (exec "${noctalia} media toggle") locked)
        (bindWith "XF86AudioPlay" (exec "${noctalia} media toggle") locked)
        (bindWith "XF86AudioPrev" (exec "${noctalia} media previous") locked)

        (bindWith "${mod} + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
        (bindWith "${mod} + mouse:273" "hl.dsp.window.resize()" { mouse = true; })
      ]
      ++ workspaceBinds;
    };
}
