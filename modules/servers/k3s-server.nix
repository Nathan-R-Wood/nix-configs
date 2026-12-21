{ config, pkgs, ... }: {

  services.k3s = {
    enable = true;
    role = "server";
    clusterInit = true;
    extraFlags = [
      "--tls-san blaidd.lan"
      "--flannel-backend=wireguard-native"
    ];
  };

}
