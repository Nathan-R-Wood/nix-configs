# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }: {

  imports = [ # Include the results of the hardware scan.
    ./blaidd.nix
  ];

  # Bootloader.
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.availableKernelModules = [ "xhci_pci" "usbhid" "usb_storage" ];
    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };
  };

 environment.systemPackages = with pkgs; [
    libraspberrypi
    raspberrypi-eeprom
  ];

  networking.hostName = "Blaidd"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  services.haproxy = {
    enable = true;
    config = ''
           frontend k3s-frontend
                    bind *:6443
                    mode tcp
                    option tcplog
                    default_backend k3s-backend

           backend k3s-backend
                    mode tcp
                    option tcp-check
                    balance roundrobin
                    default-server inter 10s downinter 5s
                    server server-1 jar-bairn.lan:6443 check
                    server server-2 tree-sentinel.lan:6443 check
                    server server-3 birthday-boy.lan:6443 check
           '';
  };  
  
  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.11"; # Did you read the comment?
}
