{ config, lib, ... }:
let
  cfg = config.services.agy-remote-control;
  args = import ../../modules/agy-remote-control/command.nix { inherit lib cfg; };
  configuredHome = config.users.users.${cfg.user}.home or null;
  home =
    cfg.environment.HOME
      or (if configuredHome == null then "/Users/${cfg.user}" else toString configuredHome);
in
{
  imports = [ ../../modules/agy-remote-control/options.nix ];

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.user == config.system.primaryUser;
        message = "services.agy-remote-control.user must match system.primaryUser on macOS because nix-darwin installs the LaunchAgent for that user.";
      }
    ];

    launchd.user.agents.agy-remote-control = {
      managedBy = "services.agy-remote-control.enable";
      script = ''
        exec ${lib.escapeShellArgs args}
      '';
      environment = {
        HOME = home;
        PATH = "/run/current-system/sw/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      }
      // cfg.environment;
      serviceConfig = {
        LimitLoadToSessionType = "Aqua";
        WorkingDirectory = home;
        RunAtLoad = true;
        KeepAlive.SuccessfulExit = false;
        ThrottleInterval = 10;
        Umask = 63;
        ProcessType = "Background";
      };
    };
  };
}
