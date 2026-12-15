{
  inputs,
  self,
  config,
  ...
}:
{
  flake =
    let
      inherit (config.flake) meta;
    in
    {
      meta.hosts.faccun = {
        publicKey = builtins.readFile ./faccun.pub;
        wgPublicKey = "X2GbP/AIKtMFskcVU4bKwGJ5YMStIP4xuH6Vt//HaTE=";
        wgIp = "10.100.0.2";
        wolIface = "enp4s0";
      };
      # Innan kan byta
      # direnv
      # dusnt
      # comma
      nixosConfigurations.faccun = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          self.modules.nixos.faccunConfig
        ];
      };

      modules = {
        nixos.faccunConfig =
          {
            config,
            pkgs,
            ...
          }:
          {
            imports = with self.modules.nixos; [
              steam
              workstation
              faccunHardware
              openssh-server

              wakeonlan

              # wireguard_server
              # wireguard_client

              # firefly
              # actual_budget_vm
              # For home-manager
              homeManager # Activates home-manager options
              {
                home-manager.users.jonathan.imports = [
                  self.modules.homeManager.faccun # Bootstraps the first home-manager module for the system
                ];
              }
            ];
            networking.hostName = "faccun";
            networking.hostId = "354736d9";

            services.xserver.videoDrivers = [ "nvidia" ];

            # makes it so that the speakers do not buzz when there is no audio playing
            boot = {
              binfmt.emulatedSystems = [ "aarch64-linux" ];
              extraModprobeConfig = ''
                options snd_hda_intel power_save=0
              '';
            };

            hardware.graphics = {
              enable = true;
            };

            hardware.nvidia = {
              # Modesetting is required.
              modesetting.enable = true;

              # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
              # Enable this if you have graphical corruption issues or application crashes after waking
              # up from sleep. This fixes it by saving the entire VRAM memory to /tmp/ instead
              # of just the bare essentials.
              powerManagement.enable = false;

              # Fine-grained power management. Turns off GPU when not in use.
              # Experimental and only works on modern Nvidia GPUs (Turing or newer).
              powerManagement.finegrained = false;

              # Use the NVidia open source kernel module (not to be confused with the
              # independent third-party "nouveau" open source driver).
              # Support is limited to the Turing and later architectures. Full list of
              # supported GPUs is at:
              # https://github.com/NVIDIA/open-gpu-kernel-modules#compatible-gpus
              # Only available from driver 515.43.04+
              # Currently alpha-quality/buggy, so false is currently the recommended setting.
              open = false;

              # Enable the Nvidia settings menu,
              # accessible via `nvidia-settings`.
              nvidiaSettings = true;

              # Optionally, you may need to select the appropriate driver version for your specific GPU.
              package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
            };
          };

        homeManager.faccun =
          { pkgs, ... }:
          {
            imports = with self.modules.homeManager; [
              workstation
            ];

            xdg.configFile."test".text = meta.hosts.faccun.publicKey;

            wayland.windowManager.hyprland = {
              extraConfig =
                # lua
                ''
                  require("lua/faccun_monitors")
                '';
            };

            # Thanks mistral
            programs.sioyek.package = pkgs.symlinkJoin {
              name = "sioyek";
              paths = [ pkgs.sioyek ];
              nativeBuildInputs = [ pkgs.makeWrapper ];
              postBuild = ''
                wrapProgram $out/bin/sioyek \
                  --set QT_QPA_PLATFORM xcb
              '';
            };
          };
      };
    };
}
