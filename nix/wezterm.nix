{ ... }:

{
  programs.wezterm = {
    enable = true;
    extraConfig = ''
      return {
        color_scheme = 'Catppuccin Frappe',
        scrollback_lines = 50000,
        font_size = 22,
        window_decorations = 'RESIZE',
        hide_tab_bar_if_only_one_tab = true,
        enable_tab_bar = false,
        -- Via login shell: GUI-launched WezTerm lacks the nix PATH (launchd env).
        -- Attaches to the most recently used session (bare attach-session),
        -- so a restarted WezTerm picks up where it left off; main is created
        -- only when the server has no sessions. Loop reattaches after detach
        -- or after a session ends; the window closes once no sessions remain.
        default_prog = { '/bin/zsh', '-l', '-c',
          'while true; do tmux attach-session 2>/dev/null || tmux new-session -s main || { exec zsh; }; tmux has-session 2>/dev/null || break; done' },
        window_padding = { left = 5, right = 5, top = 5, bottom = 5 },
        keys = {
          { key = '/', mods = 'CTRL', action = wezterm.action.SendString("\x1f") },
          { key = 'w', mods = 'CMD', action = wezterm.action.CloseCurrentPane { confirm = false } },
          { key = '8', mods = 'CTRL', action = wezterm.action.PaneSelect },
        },
      }
    '';
  };
}
