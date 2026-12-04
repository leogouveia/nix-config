{ ... }:
{
  # VirtualBox com o driver próprio (vboxdrv), rede host-only e bridge.
  # Convive com o KVM/libvirtd instalado, mas não rodar VMs dos dois ao
  # mesmo tempo. Para o kernel 6.12–6.15 o módulo do NixOS já adiciona
  # kvm.enable_virt_at_load=0; a partir do 6.16 não é mais necessário.
  virtualisation.virtualbox.host = {
    enable = true;
    # Extension Pack (USB 2/3, RDP, criptografia de disco). Pacote unfree e
    # força a compilação do VirtualBox localmente; habilitar se precisar.
    # enableExtensionPack = true;
  };

  users.users.leogouveia.extraGroups = [ "vboxusers" ];
}
