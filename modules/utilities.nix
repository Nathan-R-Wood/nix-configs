{ config, pkgs, ... }: {
  # This file is for useful utitilites that every machine will have, so no gui or system specific packages.
  # Enables nix command and flakes.
  nix.settings.experimental-features = ["nix-command" "flakes"];

  # Every machine has podman so it's being moved here.
  virtualisation.containers.enable = true;
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    dockerSocket.enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };
  users.groups.podman.members = [ "allthebeans" ];

  environment.systemPackages = with pkgs; [
    screen # so i have a better way of managing long running commands
    pciutils # lspci
    usbutils # lsusb
    duf # better df -h
    eza # better ls
    fastfetch
    coreutils-full
    util-linux
    lsof # list open files
    bat # pretty cat
    gnutar
    tldr # man with examples
    git
    git-lfs
    tailscale
    nfs-utils
    dive # Container disk explorer
    podman-tui
    nvd # nixos diffs
    nix-output-monitor
    nh # wrapper for nix build that uses nvd
    sysbench
    iperf
    fwts # firmware test suite
    fzf
  ];

  # Lets some things get firmware updates which probably only helps.
  services.fwupd.enable = true;
  #fixes some program compatibiility and doesn't seem to hurt anything.
  boot.kernel.sysctl."vm.max_map_count" = 2147483642;
  # Mounts /tmp on a tmpfs filesystem.
  boot.tmp.useTmpfs = true;

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
    settings.PermitRootLogin = "no";
    settings.KbdInteractiveAuthentication = false;
    settings.UsePAM = true;
    extraConfig = "AllowAgentForwarding yes
                   StreamLocalBindUnlink yes";
    ports = [22];
  };

  security.pam = {
    sshAgentAuth.enable = true;
    services.sudo.sshAgentAuth = true;
  };
  
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  
  environment.variables = {
    SSH_AUTH_SOCK="/run/user/$UID/gnupg/S.gpg-agent.ssh";
  };

  services.tailscale.enable = true;

  networking.firewall = {
    trustedInterfaces = [ "tailscale0" ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };

  # Set your time zone.
  time.timeZone = "America/Boise";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    earlySetup = true;
  };
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # lix since it might build faster
  nixpkgs.overlays = [ (final: prev: {
    inherit (prev.lixPackageSets.stable)
      nixpkgs-review
      nix-eval-jobs
      nix-fast-build
      colmena;
  }) ];
  nix.package = pkgs.lixPackageSets.stable.lix;
  
}
