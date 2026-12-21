{ config, pkgs, ... }: {

  services.k3s = {
    enable = true;
    role = "server";
    clusterInit = true;
    extraFlags = [
      "--tls-san https://blaidd.lan:6443"
      "--flannel-backend=wireguard-native"
    ];
  };

}
