{config, ...}: {
  flake.modules.nixos.arcturus = {
    pkgs,
    hostName,
    userName,
    ...
  } @ innerArgs: {
    imports = with config.flake.modules.nixos; [
      boot
      networking
      virtualisation
      services
      monitoring
    ];

    tnix = {
      boot = {
        secure-boot.enable = true;

        impermanence = {
          enable = true;

          home = {
            directories = [
              "Distrobox"
              ".bun"
              ".rustup"
              ".config/sops"
              ".config/nix"
              ".local/share/nvim"
              ".local/share/opencode"
              ".local/share/zsh"
              ".local/share/zoxide"
              ".local/state/lazygit"

              ".agents"
              ".claude"
              ".orca"
              ".config/orca"
              ".gemini"
              ".pi/agent/sessions"
              ".omp"
              ".hermes"
            ];

            files = [
              ".wakatime.cfg"
              ".claude.json"
              ".config/gh/hosts.yml"
            ];
          };
        };
      };

      networking = {
        openssh.enable = true;
        netbird-client.enable = true;
        newt = {
          enable = true;
          environmentFile = innerArgs.config.sops.secrets.newt.path;
        };
      };

      services = {
        hermes-agent = {
          enable = true;
          environmentFiles = [innerArgs.config.sops.secrets.hermes.path];
          backend = {
            mode = "serve";
            waitFor = "interface";
            interfaceName = innerArgs.config.services.netbird.clients.${hostName}.interface;
          };
        };

        cyber-tux = {
          enable = true;
          environmentFile = innerArgs.config.sops.secrets.discord-token.path;
        };

        vaultwarden = {
          enable = true;
          domain = "bw.tux.rs";
          configurePangolin = true;
        };

        copyparty = {
          enable = true;
          domain = "files.tux.rs";
          accounts.${userName}.passwordFile = innerArgs.config.sops.secrets.copyparty.path;
          volumes = {
            "/" = {
              path = "/var/lib/copyparty/data";
              access = {
                r = "*";
                rwmdgGha = [userName];
              };
            };
          };
          configurePangolin = true;
        };

        coder = {
          enable = true;
          domain = "coder.tux.rs";
          configurePangolin = true;
        };

        orca-server = {
          enable = true;
          user = userName;
          group = "users";
          home = "/home/tux";
          pairingAddress = "100.64.0.3";
        };

        glance = {
          enable = true;
          domain = "home.tux.rs";
          configurePangolin = true;
        };

        dbx = {
          enable = true;
          domain = "dbx.tux.rs";
          configurePangolin = true;
        };
      };

      virtualisation = {
        docker.enable = true;
        distrobox.enable = true;
      };

      monitoring.alloy = {
        enable = true;
        environmentFile = innerArgs.config.sops.secrets.alloy.path;
      };
    };

    sops.secrets = {
      tux-password = {
        sopsFile = ./secrets.yaml;
        neededForUsers = true;
      };

      discord-token = {
        sopsFile = ./secrets.yaml;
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

      newt = {
        sopsFile = ./secrets.yaml;
        owner = userName;
      };

      copyparty = {
        sopsFile = ./secrets.yaml;
        owner = innerArgs.config.services.copyparty.user;
      };

      hermes = {
        sopsFile = ./secrets.yaml;
      };

      alloy = {
        sopsFile = ./secrets.yaml;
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
      impala
      llm-agents.claude-code
      llm-agents.antigravity-cli
      llm-agents.orca
    ];

    system.stateVersion = "26.05";
  };
}
