{ pkgs, ... }:

{
  imports = [ ];

  networking.hostName = "zenyx-vps";
  networking.useDHCP = false;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  networking.nameservers = [ "1.1.1.1" "8.8.8.8" ];

  systemd.network.enable = true;
  systemd.network.networks."10-ens18" = {
    matchConfig.Name = "ens18";
    address = [ "103.102.135.28/24" ];
    routes = [ { Gateway = "103.102.135.1"; } ];
    networkConfig = {
      DHCP = "no";
      IPv6AcceptRA = true;
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 80 443 ];
    allowedUDPPorts = [ 41641 ];
    interfaces.tailscale0.allowedTCPPorts = [ 22 ];
  };

  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      AllowAgentForwarding = false;
      AllowTcpForwarding = false;
      AllowUsers = [ "adrian" "deploy" ];
      AuthenticationMethods = "publickey";
      KbdInteractiveAuthentication = false;
      LoginGraceTime = "20s";
      MaxAuthTries = 2;
      PasswordAuthentication = false;
      PermitEmptyPasswords = false;
      PermitRootLogin = "no";
      X11Forwarding = false;
    };
  };

  systemd.tmpfiles.rules = [
    "d /var/www 0755 root root -"
    "d /var/www/observability-guide 0755 root root -"
  ];

  services.caddy = {
    enable = true;
    virtualHosts."fullstack.typestrict.dev".extraConfig = ''
      reverse_proxy 127.0.0.1:18080
    '';
    virtualHosts."fullstack.staging.typestrict.dev".extraConfig = ''
      reverse_proxy 127.0.0.1:18081
    '';
    virtualHosts."observability.typestrict.dev".extraConfig = ''
      root * /var/www/observability-guide
      encode zstd gzip
      file_server
    '';
  };

  services.tailscale.enable = true;
  security.sudo.wheelNeedsPassword = false;

  users.users.adrian = {
    isNormalUser = true;
    extraGroups = [ "wheel" "docker" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICakYSDgYh5ml8y3yWOMN/uMeo4Bbw8HJmXndDJDDUZA adrian@zenyx-vps"
    ];
  };

  users.users.deploy = {
    isNormalUser = true;
    extraGroups = [ "docker" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOYAHWhcOjPcgWkurXDA/WKMwA223MVfq9MYKCbZq3GJ github-actions zero-to-fullstack"
    ];
  };

  virtualisation.docker.enable = true;
  environment.systemPackages = [ pkgs.docker-compose pkgs.git ];
  zramSwap.enable = true;

  boot.loader.grub.enable = true;

  time.timeZone = "Europe/Warsaw";
  system.stateVersion = "26.11";
}
