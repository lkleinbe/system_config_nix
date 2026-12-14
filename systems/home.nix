{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    ../hardware/hardware-configuration_home.nix
    ../modules/base.nix
    ../modules/dconf/dconf_desktop1.nix
    ../modules/elgato.nix
    ../modules/nas_samba_client.nix
  ];
  networking.hostName = "dumba-home";
  system.stateVersion = "26.11";

  # NOTE: Uncomment this if you want to use secure boot
  # lanzaboote will automatically enroll the keys
  # (you can use bootctl and sbctl status to check the secure boot status)

  boot.loader.systemd-boot.enable = false;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    autoGenerateKeys.enable = true;
    autoEnrollKeys.enable = true;
    autoEnrollKeys.autoReboot = true;
    autoEnrollKeys.includeFirmwareBuiltinKeys = true;
  };

  boot.kernelModules = [ "nct6687" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.nct6687d ];

  #User Configuration
  users.users.dumba = {
    isNormalUser = true;
    description = "dumba";
    extraGroups = [
      "networkmanager"
      "wheel"
      "scanner"
      "lp"
      "docker"
    ];
    # user packages
    packages = with pkgs; [
      #  thunderbird
    ];
    # openssh.authorizedKeys.keyFiles =
    #   [ ../public_ssh_keys/work_windows_ssh.pub ];
  };

  # services.openssh.settings.PasswordAuthentication =
  #   true; # NOTE uncomment this to allow SSH Password authentication

  # Use the local private key of user for authentication in the gitlab for this system flake
  programs.ssh.extraConfig = ''
    Host gitlab.com
    User git
    IdentityFile /home/dumba/.ssh/id_ed25519
  '';

  #printing setup
  services.printing = {
    enable = true;
    drivers = [
      pkgs.epson-escpr2
      pkgs.gutenprint
    ];
  };
  # #TODO: i should not need this anymore
  # services.avahi = {
  #   enable = true;
  #   nssmdns4 = true;
  #   openFirewall = true;
  # };
  services.tailscale.enable = true;

  #scanning setup
  hardware.sane.enable = true;
  hardware.sane.extraBackends = [ pkgs.sane-airscan ];

  virtualisation.docker.enable = true;
  programs.nix-ld.enable = true;
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  programs.coolercontrol.enable = true;
  programs.thunderbird.enable = true;

  # system packages
  environment.systemPackages = lib.mkMerge [
    (with pkgs; [
      godot_4_4
      discord
      # gnuradio #TODO: renable this once pyqtgraph and gnuradio are fixed
      spotify
      beancount
      fava
      beanquery
      zotero
      teams-for-linux
      poppler-utils
      # htop
    ])
  ];
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

}
