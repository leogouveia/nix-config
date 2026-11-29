{ pkgs, ... }:
{
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;

    defaultNetwork.settings = {
      dns_enabled = true;
    };
  };

  virtualisation.containers.containersConf.settings.engine = {
    compose_providers = [ "${pkgs.podman-compose}/bin/podman-compose" ];
    compose_warning_logs = false; # remove o aviso ">>>> Executing external compose provider"
  };

  environment.systemPackages = with pkgs; [
    podman-compose # também disponível direto como "podman-compose"
  ];
}
