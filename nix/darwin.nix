{
  pkgs,
  nix-darwin,
  user,
  ...
}:

let
  # Claude Code settings as a root-owned managed-settings file: it outranks
  # ~/.claude/settings.json, which CC Switch, setup scripts and /config
  # rewrite at will (one such rewrite silently disabled claude-mem). Lists
  # (hooks, permissions, autoMode rules) merge with the lower scopes, so
  # CC Switch's provider env and per-project settings.local.json still apply.
  # This repo is public: org-specific rules live in each project's
  # .claude/settings.local.json instead.
  claudeManagedSettings = pkgs.writeText "claude-managed-settings.json" (
    builtins.toJSON {
      env = {
        DO_NOT_TRACK = "1";
        CLAUDE_MEM_TELEMETRY = "false";
        CLAUDE_MEM_TELEMETRY_ERRORS = "false";
      };
      attribution = {
        commit = "";
        pr = "";
        sessionUrl = false;
      };
      permissions.allow = [ "mcp__codegraph__*" ];
      hooks =
        let
          notify = state: {
            hooks = [
              {
                type = "command";
                command = "~/.config/tmux/agent-notifier/adapters/claude/hook.sh ${state}";
              }
            ];
          };
        in
        {
          PreToolUse = [
            {
              matcher = "Bash";
              hooks = [
                {
                  type = "command";
                  command = "rtk hook claude";
                }
              ];
            }
            (notify "progress")
          ];
          UserPromptSubmit = [
            (notify "clear")
            {
              hooks = [
                {
                  type = "command";
                  command = "codegraph prompt-hook";
                }
              ];
            }
          ];
          Stop = [ (notify "waiting") ];
          PermissionRequest = [ (notify "permission") ];
          PostToolUse = [ (notify "progress") ];
          SessionEnd = [ (notify "clear") ];
        };
      # Gateway providers (CC Switch sets ANTHROPIC_BASE_URL) serve their own
      # usage line; the official login falls back to the local script.
      statusLine = {
        type = "command";
        command = ''if [ -n "$ANTHROPIC_BASE_URL" ]; then curl -fsS -m 2 -H "Authorization: Bearer $ANTHROPIC_AUTH_TOKEN" "$ANTHROPIC_BASE_URL/client/v1/usage/status-line"; else bash ~/.claude/statusline-command.sh; fi'';
      };
      enabledPlugins = {
        "andrej-karpathy-skills@karpathy-skills" = true;
        "mattpocock-skills@claude-plugins-official" = true;
        "claude-mem@thedotmack" = true;
      };
      extraKnownMarketplaces = {
        karpathy-skills.source = {
          source = "github";
          repo = "forrestchang/andrej-karpathy-skills";
        };
        thedotmack.source = {
          source = "github";
          repo = "thedotmack/claude-mem";
        };
      };
      modelSettings.claude-sonnet-5.effortLevel = "high";
      autoMode.soft_deny = [ "$defaults" ];
      autoCompactWindow = 400000;
      askUserQuestionTimeout = "never";
      autoMemoryEnabled = false;
      theme = "auto";
      switchModelsOnFlag = true;
      tui = "fullscreen";
    }
  );
in
{
  nix.enable = false;

  launchd.daemons.nix-gc = {
    command = "${pkgs.nix}/bin/nix-collect-garbage --delete-older-than 14d";
    serviceConfig = {
      RunAtLoad = false;
      StartCalendarInterval = [
        {
          Weekday = 0;
          Hour = 10;
          Minute = 0;
        }
      ];
    };
  };
  launchd.daemons.nix-optimise = {
    command = "${pkgs.nix}/bin/nix-store --optimise";
    serviceConfig = {
      RunAtLoad = false;
      StartCalendarInterval = [
        {
          Weekday = 0;
          Hour = 10;
          Minute = 30;
        }
      ];
    };
  };

  security.pam.services.sudo_local.touchIdAuth = true;
  # Reattach to the GUI session so Touch ID also works inside tmux
  security.pam.services.sudo_local.reattach = true;

  # Power Nap's maintenance sleep ignores caffeinate and repeatedly sleeps
  # the machine on AC; nix-darwin has no typed option for it.  -c scopes
  # to charger only; || true guards the whole activation (set -e) against
  # pmset failing on hardware that lacks the powernap key.
  system.activationScripts.extraActivation.text = ''
    pmset -c powernap 0 || true
    install -d -m 755 "/Library/Application Support/ClaudeCode"
    install -m 644 ${claudeManagedSettings} "/Library/Application Support/ClaudeCode/managed-settings.json"
  '';

  system.primaryUser = user;

  system.defaults.dock = {
    tilesize = 47;
    autohide = true;
    show-recents = false;
    # Hot corners: 13 = Lock Screen, 1 = Disabled
    wvous-tr-corner = 13;
    wvous-br-corner = 1;
  };

  # The Cmd modifier on the top-right corner (nix-darwin has no typed
  # option for hot corner modifiers).
  system.defaults.CustomUserPreferences."com.apple.dock" = {
    "wvous-tr-modifier" = 1048576;
  };

  system.defaults.trackpad = {
    Clicking = true;
    TrackpadThreeFingerDrag = true;
  };

  system.defaults.NSGlobalDomain.AppleInterfaceStyle = "Dark";

  system.defaults.finder = {
    ShowPathbar = true;
    ShowStatusBar = true;
  };

  users.users.${user}.home = "/Users/${user}";

  environment.systemPackages = [
    nix-darwin.packages.${pkgs.stdenv.hostPlatform.system}.darwin-rebuild
  ];

  system.stateVersion = 6;
}
