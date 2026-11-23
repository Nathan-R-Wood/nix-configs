# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs-unstable, pkgs, pkgs-master, lib, ... }:
  # Needed for kernels from anything other than stable now for some reason
  let
    inherit (config.boot.kernelPackages) kernel;
  in {
        system.modulesTree = [
          (lib.getOutput "modules" kernel)
        ];
  imports =
    [ # Include the results of the hardware scan.
      ./malenia.nix
    ];

  # Bootloader.
  boot.kernelPackages = pkgs-unstable.linuxPackages_latest;
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.plymouth.enable = true;

  networking.hostName = "Malenia"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Enable CUPS to print documents.
  services.printing = {
    enable = true;
    drivers = [ pkgs.epson-escpr ];
  };
  services.avahi = { #Enables network discovery for printers
    enable = true;
    nssmdns4 = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  services.power-profiles-daemon.enable = true;
  services.fprintd.enable = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 25565 ];
    allowedUDPPorts = [ 25565 ];
  };

  environment.systemPackages = with pkgs-unstable; [
   nvtopPackages.full
   framework-tool
   fw-ectool
   libinput
   kdePackages.plasma-thunderbolt
   kdePackages.frameworkintegration
  ];

  services.hardware.bolt.enable = true;

  hardware.sensor.iio.enable = false; # The sensor works but there isn't an easy way to use it

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "amdgpu" "nvidia" ];
  hardware.amdgpu.initrd.enable = true;
  
  #hardware.nvidia-container-toolkit.enable = true;
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
    version = "620.70.06";
    sha256_64bit = "sha256-KRGOOr0IwHVZvMo9nHYjjQOUkK8DYqLlvPy+cgSv1LE=";
    sha256_aarch64 = "sha256-P6ZaknHg3eKk5YxJZcOIhaAqOkKszcsm/IF0EGB/PgM=";
    openSha256 = "sha256-dV8vzniUl3UJoG2Q3KdoUJigLRuQeTniUfB670gb1Mw=";
    settingsSha256 = "sha256-CFBRmXFJ9eAf5BRlHMBolahz1Pshr9giI7zcZC29oZ8=";
    persistencedSha256 = "sha256-FpGzhArrvR1nEt8lKDzNEnbvHvGP36gL1dINvpDAkpA=";
  };

  hardware.nvidia = {
    modesetting.enable = false;
    powerManagement.enable = false;
    open = true;
    prime = {
      offload.enable = true; #Offload rendering jobs to nvidia gpu
      allowExternalGpu = true;
      #reverseSync.enable = true; # Does not use the nvidia gpu for rendering, but does use it's display ports
      offload.enableOffloadCmd = true; # Script to offload a program to the nvidia gpu nvidia-offload %command%
      reverseSync.setupCommands.enable = true; # Should let the dsiplay manager control nvidia gpu outputs
      nvidiaBusId = "PCI:@0:5:0:0";
      amdgpuBusId = "PCI:@0:193:0:0";
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?
}
