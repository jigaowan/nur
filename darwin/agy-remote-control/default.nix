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
    launchd.daemons.agy-remote-control = {
      script = ''
        exec ${lib.escapeShellArgs args}
      '';
      environment = {
        HOME = home;
        PATH = "/run/current-system/sw/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      }
      // cfg.environment;
      serviceConfig = {
        UserName = cfg.user;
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
