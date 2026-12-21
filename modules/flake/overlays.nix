{inputs, ...}: {
  flake.overlays = {
    modifications = final: prev: {
      omasnap = prev.callPackage ../../packages/omasnap.nix {};
      # GCC 16 makes strrchr return const char * on const input; project builds with -Werror
      obs-studio-plugins =
        prev.obs-studio-plugins
        // {
          obs-advanced-masks = prev.obs-studio-plugins.obs-advanced-masks.overrideAttrs (_: {
            patches = [../../patches/obs-advanced-masks-gcc16.patch];
          });
        };
      # Upstream's release profile (codegen-units = 1, fat LTO) builds the final crate on one core
      stalwart_1 = (prev.stalwart_1.override {stalwartEnterprise = true;}).overrideAttrs (old: {
        patches = [inputs.nix-secrets.patches.stalwart];
        env =
          old.env
          // {
            CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
            CARGO_PROFILE_RELEASE_LTO = "thin";
          };
      });
      localsend-cli = prev.callPackage ../../packages/localsend-cli.nix {};
      blip = prev.callPackage ../../packages/blip.nix {};
      webmail = prev.callPackage ../../packages/webmail {};
      photocraft = prev.callPackage ../../packages/craft/photocraft.nix {};
      lightcraft = prev.callPackage ../../packages/craft/lightcraft.nix {};
      tnvim = inputs.tnvim.packages.${prev.stdenv.hostPlatform.system}.default;
      tshell = inputs.tshell.packages.${prev.stdenv.hostPlatform.system}.default;
      trok = inputs.trok.packages.${prev.stdenv.hostPlatform.system}.default;
      tfolio = inputs.tfolio.packages.${prev.stdenv.hostPlatform.system}.default;
      cyber-tux = inputs.cyber-tux.packages.${prev.stdenv.hostPlatform.system}.default;
      wezterm-git = inputs.wezterm-flake.packages.${prev.stdenv.hostPlatform.system}.default;
      hyprland-git = inputs.hyprland.packages.${prev.stdenv.hostPlatform.system};
      awww = inputs.awww.packages.${prev.stdenv.hostPlatform.system}.awww;
      vicinae-extensions = inputs.vicinae-extensions.packages.${prev.stdenv.hostPlatform.system};
      voxtype = inputs.voxtype.packages.${prev.stdenv.hostPlatform.system};
      opencode-git = inputs.opencode.packages.${prev.stdenv.hostPlatform.system}.default;
      nix-index-small =
        inputs.nix-index-database.packages.${prev.stdenv.hostPlatform.system}.nix-index-with-small-db;
    };

    stable-packages = final: _prev: {
      stable = import inputs.nixpkgs-stable {
        system = final.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
    };

    cachyos-kernel = inputs.nix-cachyos-kernel.overlays.pinned;
    nur = inputs.nur.overlays.default;
    copyparty = inputs.copyparty.overlays.default;
    llm-agents = inputs.llm-agents.overlays.shared-nixpkgs;
    twm = inputs.twm.overlays.default;
  };

  perSystem = {system, ...}: let
    pkgs = import inputs.nixpkgs {
      inherit system;
      overlays = builtins.attrValues inputs.self.overlays;
    };
  in {
    _module.args.pkgs = pkgs;

    packages.omasnap = pkgs.omasnap;
    packages.localsend-cli = pkgs.localsend-cli;
    packages.blip = pkgs.blip;
    packages.webmail = pkgs.webmail;
    packages.photocraft = pkgs.photocraft;
    packages.lightcraft = pkgs.lightcraft;
  };
}
