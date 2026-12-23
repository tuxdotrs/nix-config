{config, ...}: {
  flake.modules.nixos.sirius = {
    pkgs,
    hostName,
    userName,
    ...
  } @ innerArgs: {
    imports = with config.flake.modules.nixos; [
      boot
      networking
      desktop
      gaming
      virtualisation
      monitoring
    ];

    tnix = {
      boot = {
        secure-boot.enable = true;

        impermanence = {
          enable = true;

          directories = ["/etc/mullvad-vpn"];

          home = {
            directories = [
              "Distrobox"
              ".steam"
              ".bun"
              ".rustup"
              ".cache/awww"
              ".cache/serpantinum"
              ".cache/vicinae"
              ".config/BraveSoftware"
              ".config/zed"
              ".local/share/discord-phoenix"
              ".local/share/keyrings"
              ".config/sops"
              ".config/nix"
              ".config/coderv2"
              ".config/obs-studio"
              ".config/easyeffects"
              ".config/DankMaterialShell"
              ".config/Mullvad\ VPN"
              ".local/share/Steam"
              ".local/share/lutris"
              ".local/share/net.lutris.Lutris"
              ".local/share/nvim"
              ".local/share/opencode"
              ".local/share/zsh"
              ".local/share/zoxide"
              ".local/share/voxtype"
              ".local/share/vicinae"
              ".local/state/vicinae"
              ".local/state/lazygit"
              ".local/share/TelegramDesktop"
              ".local/share/GalaxyBudsClient"
              ".local/state/serpantinum"
              ".local/share/zed"

              ".agents"
              ".claude"
              ".orca"
              ".config/orca"
              ".zcode"
              ".gemini"
              ".config/ZCode"
              ".pi/agent/sessions"
              ".omp"
            ];

            files = [
              ".wakatime.cfg"
              ".config/lan-mouse/lan-mouse.pem"
              ".claude.json"
              ".config/gh/hosts.yml"
            ];
          };
        };
      };

      networking = {
        openssh.enable = true;
        netbird-client.enable = true;
        mullvad-vpn.enable = true;
      };

      virtualisation = {
        docker.enable = true;
        docker.nvidia.enable = true;
        qemu.enable = true;
        waydroid.enable = true;
        distrobox.enable = true;
      };

      monitoring.alloy = {
        enable = true;
        environmentFile = innerArgs.config.sops.secrets.alloy.path;
      };

      programs.nix-ld.enable = true;
    };

    sops.secrets = {
      tux-password = {
        sopsFile = ./secrets.yaml;
        neededForUsers = true;
      };

      gemini-api-key = {
        sopsFile = ./secrets.yaml;
        owner = userName;
      };

      openrouter-api-key = {
        sopsFile = ./secrets.yaml;
        owner = userName;
      };

      opencode-go-api-key = {
        sopsFile = ./secrets.yaml;
        owner = userName;
      };

      zai-coding-plan-api-key = {
        sopsFile = ./secrets.yaml;
        owner = userName;
      };

      netbird-key = {
        sopsFile = ./secrets.yaml;
        owner = userName;
      };

      vicinae-json = {
        sopsFile = ./secrets.yaml;
        owner = userName;
      };

      alloy = {
        sopsFile = ./secrets.yaml;
      };

      hermes-desktop-token = {
        sopsFile = ./secrets.yaml;
        owner = userName;
      };
    };

    # --- Networking ---
    networking = {
      hostName = hostName;
      networkmanager = {
        enable = true;
        wifi.backend = "iwd";
        wifi.powersave = false;
      };
      wireless.iwd = {
        enable = true;
        settings = {
          General.DisablePMKSA = true;
          Rank.BandModifier5GHz = 2.0;
          Network = {
            EnableIPv6 = true;
          };
          Settings = {
            AutoConnect = true;
          };
        };
      };
      firewall.enable = false;
    };

    environment.systemPackages = with pkgs; [
      lightcraft
      photocraft
      davinci-resolve
      telegram-desktop
      galaxy-buds-client
      impala
      llm-agents.claude-code
      llm-agents.antigravity-cli
      llm-agents.orca
      llm-agents.zcode
      coder
    ];

    # !!! DO NOT CHANGE THIS !!!
    # This should match the version used at initial install.
    system.stateVersion = "26.05";
  };
}
