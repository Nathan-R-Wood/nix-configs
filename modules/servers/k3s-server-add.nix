{ config, pkgs, ... }: {
  
  services.k3s = {
    enable = true;
    role = "server";
    tokenFile = "/home/allthebeans/.k3s-token";
    serverAddr = "https://blaidd.lan:6443";
    extraFlags = [
      "--tls-san blaidd.lan:6443"
      "--flannel-backend=wireguard-native"
    ];
  };
  
}
