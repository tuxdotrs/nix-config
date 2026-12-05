{inputs, ...}: {
  flake.modules.homeManager.desktop = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.tnix.desktop.hermes-desktop;
  in {
    options.tnix.desktop.hermes-desktop = {
      enable = lib.mkEnableOption "Hermes Desktop, connected to a remote Hermes backend";

      remoteUrl = lib.mkOption {
        type = lib.types.str;
        default = "http://100.64.0.3:9119";
        description = "URL of the `hermes serve` backend (arcturus over netbird).";
      };

      tokenFile = lib.mkOption {
        type = lib.types.path;
        description = "File holding the backend's session token, read at launch.";
      };
    };

    # Not programs.hermes-agent.desktop: that only points at a backend from
    # services.hermes-agent in the same Home Manager config.
    config = lib.mkIf cfg.enable {
      home.packages = [
        (inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.desktop.override {
          extraEnv.HERMES_DESKTOP_REMOTE_URL = cfg.remoteUrl;
          # Read at runtime so the token stays out of the Nix store.
          extraRun = [
            ''
              HERMES_DESKTOP_REMOTE_TOKEN="$(tr -d '\r\n' < ${lib.escapeShellArg cfg.tokenFile})"
              export HERMES_DESKTOP_REMOTE_TOKEN
            ''
          ];
        })
      ];
    };
  };
}
