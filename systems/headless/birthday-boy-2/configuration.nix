{ config, pkgs, lib, ... }: {

  imports = [ # Include the results of the hardware scan.
    ./birthday-boy-2.nix
  ];

  hardware.raspberry-pi.firmware = {
    enable = true;
    uboot.enable = true;
  };
  
  #boot = {
  #  kernelPackages = pkgs.linuxPackages_latest;
  #  initrd.availableKernelModules = [ "xhci_pci" "usbhid" "usb_storage" ];
  #  loader = {
  #    grub.enable = false;
  #    generic-extlinux-compatible.enable = true;
  #  };
  #};

  boot.kernelParams = [
    "pcie_port_pm=off" # Disable PCIe port power management
    "igc.eee_enable=0" # Disable Energy Efficient Ethernet
  ];

  environment.systemPackages = with pkgs; [
    libraspberrypi
    raspberrypi-eeprom
  ];
  
  networking.hostName = "Birthday-boy-2"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = false;

  # Or disable the firewall altogether.
  networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
