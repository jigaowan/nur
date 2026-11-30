# Antigravity CLI Remote Control

Import `nixosModules.agy-remote-control` or `darwinModules.agy-remote-control`
from the NUR flake. Both platform defaults include the module.

```nix
services.agy-remote-control = {
  enable = true;
  instanceName = "dev-workstation";

  # Existing non-root account. On macOS, use system.primaryUser.
  user = "alice";
};
```

The module defaults to `pkgs.antigravity-cli`. The default NUR modules provide
this package for Intel and Apple Silicon Macs and for x86_64 and aarch64 Linux.
When importing the standalone module, add the NUR `overlays.default` to get
the same package. Set `package` to use a different build of `agy`. Nixpkgs
must allow the unfree `antigravity-cli` license.
Enabling the service also makes its `agy` available in the system profile at
`/run/current-system/sw/bin/agy` on both platforms.

On NixOS, the system service starts at boot as `user`. On macOS, nix-darwin
installs an Aqua LaunchAgent for `system.primaryUser`, which must match `user`.
The agent runs during that account's GUI login session and inherits its
launchd environment, including the system SSH agent's `SSH_AUTH_SOCK`.

The service uses the account's home directory for credentials and as the
working directory. On macOS the home defaults to `/Users/<name>` if
`users.users.<name>.home` is unset. Set `environment.HOME` to override the home
and working directory. `environment` accepts non-secret settings such as proxy
variables and takes precedence over inherited variables. The service runs the
foreground process normally registered by `agy remote-control start`.

Sign in as the service account with `agy` or `agy acp --login`. On macOS,
interactive login can use the login keychain, while `remote-control serve`
uses file-based credentials. Initialize the daemon credentials with the same
CLI package and home directory that the service uses.

```sh
agy remote-control start --session
agy remote-control stop
```

`start` uses the CLI login to prepare the daemon credentials and registers a
temporary upstream job. `stop` unregisters that job, leaving the daemon
credentials available for the Nix-managed service.

Start the Nix-managed service once the credentials are ready. A normal
restart reuses valid daemon credentials. If the service reports
`not signed in`, stop it if it is running, sign in again if needed, and repeat
the initialization above before starting the Nix-managed service.

- On NixOS, check `systemctl status agy-remote-control.service` and
  `journalctl -u agy-remote-control.service`. Restart with
  `sudo systemctl restart agy-remote-control.service`.
- On nix-darwin, check `launchctl print "gui/$(id -u)/org.nixos.agy-remote-control"`
  from the service account's GUI session.
  Startup errors are sent to `<home>/Library/Logs/agy-remote-control.log`,
  where `<home>` is the home used by the service, including any `environment.HOME`
  override. Check this file if the job exits with code 0 and the CLI session log
  is empty. If the file cannot be opened, the service reports the logging error
  to the system log and continues startup.
  Restart with `launchctl kickstart -k "gui/$(id -u)/org.nixos.agy-remote-control"`.
  Both commands assume the default `launchd.labelPrefix`.

Find the machine in the [Antigravity Remote Control dashboard](https://antigravity.google.com/).
