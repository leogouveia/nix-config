{
  config,
  inputs,
  lib,
  ...
}:

let
  nixConfig = lib.escapeShellArg config.local.paths.nixConfig;
  homeFile = lib.escapeShellArg "${config.local.paths.nixConfig}/home-manager/home.nix";
  activationDrv = lib.escapeShellArg (
    "${config.local.paths.nixConfig}#homeConfigurations.${config.home.username}.activationPackage.drvPath"
  );
  pinnedNixpkgs = lib.escapeShellArg "path:${inputs.nixpkgs.outPath}";
in
{
  home.shellAliases = {
    # O NixOS usa canais para avaliar e reconstruir a configuração do sistema.
    nixcheck = "sudo nix-instantiate '<nixpkgs/nixos>' -A config.system.build.toplevel.drvPath --eval-only";
    nixbuild = "sudo nixos-rebuild build";
    nixswitch = "sudo nixos-rebuild switch";
    nixboot = "sudo nixos-rebuild boot";
    nixupdate = "sudo nix-channel --update && sudo nixos-rebuild switch";

    # O Home Manager usa o flake definido em local.paths.nixConfig.
    hmsyntax = "nix-instantiate --parse ${homeFile} > /dev/null";
    hmcheck = "nix eval --raw ${activationDrv}";
    hmbuild = "home-manager build --flake ${nixConfig}";
    hmswitch = "home-manager switch --flake ${nixConfig}";
    hmgens = "home-manager generations";
    hmnews = "home-manager news";
    hmsearch = "nix search --quiet ${pinnedNixpkgs}";

    # Compara o build local com o sistema em execução e reúne a manutenção do store.
    nixdiff = "nvd diff /run/current-system result";
    nixgc = "nix-collect-garbage";
    nixgcsys = "sudo nix-collect-garbage";

    # Consulta ou atualiza o flake sem ativar uma geração.
    flakeupdate = "nix flake update --flake ${nixConfig}";
    flakeshow = "nix flake show ${nixConfig}";
    flakemetadata = "nix flake metadata ${nixConfig}";
  };
}
