{
  inputs,
  config,
  ...
}: {
  flake.modules.nixos.canopus = {
    lib,
    pkgs,
    system,
    ...
  } @ innerArgs: {
    imports = with config.flake.modules.nixos;
      [
        hardware
      ]
      ++ [
        inputs.nixos-hardware.nixosModules.asus-zephyrus-ga503
      ];

    boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-x86_64-v3;
    boot.kernelParams = ["nvidia-drm.modeset=1"];
    boot.initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
      "ahci"
      "usbhid"
      "usb_storage"
      "sd_mod"
    ];
    boot.initrd.kernelModules = [];
    boot.kernelModules = ["kvm-amd"];
    boot.extraModulePackages = [];

    hardware = {
      nvidia = {
        modesetting.enable = true;
        open = false;
        nvidiaSettings = true;
      };

      cpu.amd.updateMicrocode = lib.mkDefault innerArgs.config.hardware.enableRedistributableFirmware;
    };

    services = {
      xserver.videoDrivers = ["nvidia"];
      power-profiles-daemon.enable = true;
      upower.enable = true;

      cardwired = {
        enable = true;
        settings = {
          auto_apply_gpu_state = true;
          experimental_nvidia_block = true;
          battery_auto_switch = true;
          battery_auto_switch_mode = "hybrid";
        };
      };

      asusd = {
        enable = true;
        asusdConfig.text = ''
          (
            charge_control_end_threshold: 80,
            disable_nvidia_powerd_on_battery: true,
            ac_command: "",
            bat_command: "",

            platform_profile_linked_epp: true,
            platform_profile_on_battery: Quiet,
            platform_profile_on_ac: Performance,

            change_platform_profile_on_battery: true,
            change_platform_profile_on_ac: true,

            profile_quiet_epp: Power,
            profile_balanced_epp: BalancePower,
            profile_custom_epp: Performance,
            profile_performance_epp: Performance,

            ac_profile_tunings: {},
            dc_profile_tunings: {},
            armoury_settings: {},
          )
        '';
        profileConfig.text = ''
          (
            active_profile: Quiet,
          )
        '';
        fanCurvesConfig.text = ''
          (
            profiles: (
              balanced: [
                (
                  fan: CPU,
                  pwm: (20, 40, 60, 85, 110, 140, 170, 200),
                  temp: (45, 55, 62, 68, 74, 80, 86, 92),
                  enabled: true,
                ),
                (
                  fan: GPU,
                  pwm: (20, 40, 60, 85, 110, 140, 170, 200),
                  temp: (45, 55, 62, 68, 74, 80, 86, 92),
                  enabled: true,
                ),
              ],
              performance: [
                (
                  fan: CPU,
                  pwm: (35, 60, 90, 120, 150, 180, 220, 255),
                  temp: (45, 55, 62, 68, 74, 80, 86, 92),
                  enabled: true,
                ),
                (
                  fan: GPU,
                  pwm: (35, 60, 90, 120, 150, 180, 220, 255),
                  temp: (45, 55, 62, 68, 74, 80, 86, 92),
                  enabled: true,
                ),
              ],
              quiet: [
                (
                  fan: CPU,
                  pwm: (0, 10, 20, 35, 55, 80, 110, 140),
                  temp: (45, 55, 62, 68, 74, 80, 86, 92),
                  enabled: true,
                ),
                (
                  fan: GPU,
                  pwm: (0, 10, 20, 35, 55, 80, 110, 140),
                  temp: (45, 55, 62, 68, 74, 80, 86, 92),
                  enabled: true,
                ),
              ],
              custom: [],
            ),
          )
        '';
      };
    };

    networking.useDHCP = lib.mkDefault true;
    nixpkgs.config.cudaSupport = true;
    nixpkgs.hostPlatform = lib.mkDefault system;

    environment.systemPackages = with pkgs; [
      nvtopPackages.full

      # Windows' Eco mode sets dgpu_disable in firmware, which drops the dGPU off the PCI bus;
      # asusd won't restore GPU attributes, so flip it by hand.
      (writeShellApplication {
        name = "toggle-nvidia-gpu";
        runtimeInputs = [coreutils psmisc pciutils];
        text = ''
          switch=/sys/devices/platform/asus-nb-wmi/dgpu_disable

          nvidia_devices() {
            for dev in /sys/bus/pci/devices/*; do
              [ "$(cat "$dev/vendor")" = 0x10de ] && echo "$dev"
            done
            return 0
          }

          if [ ! -e "$switch" ]; then
            echo "$switch not found" >&2
            exit 1
          fi

          action=''${1:-toggle}
          if [ "$action" = toggle ]; then
            if [ "$(cat "$switch")" = 1 ]; then action=on; else action=off; fi
          fi

          if [ "$action" = status ]; then
            if [ "$(cat "$switch")" = 1 ]; then echo "dGPU: disabled"; else echo "dGPU: enabled"; fi
            lspci -d 10de:
            exit 0
          fi

          if [ "$action" != on ] && [ "$action" != off ]; then
            echo "usage: toggle-nvidia-gpu [on|off|status]" >&2
            exit 1
          fi

          if [ "$(id -u)" -ne 0 ]; then
            exec sudo "$0" "$action"
          fi

          case $action in
            on)
              echo 0 > "$switch"
              for _ in $(seq 20); do
                echo 1 > /sys/bus/pci/rescan
                if [ -n "$(nvidia_devices)" ]; then
                  echo "dGPU enabled:"
                  lspci -d 10de:
                  exit 0
                fi
                sleep 0.5
              done
              echo "dgpu_disable is 0, but the dGPU didn't appear after a rescan; reboot to bring it up" >&2
              exit 1
              ;;
            off)
              if fuser /dev/nvidia* > /dev/null 2>&1; then
                echo "dGPU is in use; close these first:" >&2
                fuser -v /dev/nvidia* >&2 || true
                exit 1
              fi
              # Detach the GPU and its HDMI audio before cutting power, so no driver is left bound.
              for dev in $(nvidia_devices); do
                echo 1 > "$dev/remove"
              done
              echo 1 > "$switch"
              echo "dGPU disabled"
              ;;
          esac
        '';
      })
    ];
  };
}
