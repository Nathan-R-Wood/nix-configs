{ config, pkgs, ... }: {
  systemd.services.k3s.after = [ "tailscaled.service" ];
  services.k3s = {
    enable = true;
    role = "agent";
    tokenFile = "/home/allthebeans/.k3s-token";
    serverAddr = "https://blaidd.lan:6443";
    extraFlags = [
    ];
  };
  
}
