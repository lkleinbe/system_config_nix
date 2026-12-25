{
  pkgs,
  nixvim,
  lib,
  ...
}:
{
  imports = [
    # /etc/nixos/hardware-configuration.nix
    ./nixvim.nix
    ./alacritty.nix
    ./tmux.nix
    ./motd.nix
  ];

  #just trying suda-vim

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.gc = {
    automatic = true;
    persistent = true;
    dates = "monthly";
  };
  nixpkgs.config = {
    allowUnfree = true;
    # allowImpure = true;
  };

  # Bootloader
  boot.loader.systemd-boot.enable = lib.mkDefault true;
  boot.loader.efi.canTouchEfiVariables = true;

  # boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelParams = [
    "intel_pstate=enable" # intel pstate driver to change gpu frequency
    "intel_idle_max_cstate=1" # intel
    "energy_perf_bias=performance"
    "processor.max_cstate=1" # amd
    "snd_hda_intel.probe_mask=1"
  ];

  # Systemd-resolved for dns resolution
  services.resolved = {
    enable = true;
    settings.Resolve.LLMNR = "true";
    settings.Resolve.MulticastDNS = "no";
    # llmnr = "true";
    # extraConfig = "MulticastDNS=no";
  };

  # Avahi for local domain resolution and printers
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    openFirewall = true;
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
      publish-workstation = true;
    };
  };

  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";
    wifi.powersave = false;
  };
  systemd.network.wait-online.anyInterface = true;

  # openvnp for gnome
  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];

  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Time Zone
  time.timeZone = "Europe/Berlin";

  # Internationalisation properties
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
  i18n.extraLocales = [ "de_DE.UTF-8/UTF-8" ];
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # X11 windowing system & Gnome
  # services.xserver.enable = true;
  # services.displayManager.ly = {
  #   enable = true;
  #   settings.numlock = true;
  # };
  services.displayManager.gdm.enable = true;
  services.displayManager.gdm.autoSuspend = false;
  services.desktopManager.gnome.enable = true;
  services.desktopManager.gnome.sessionPath = [ pkgs.gnome-menus ];

  # X11 keymap
  services.xserver.xkb = {
    layout = "de";
    variant = "";
  };
  #console keymap
  console.keyMap = "de";

  # Enable sound with pipewire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };
  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Jetbrains Mono nerd font
  fonts.packages = with pkgs; [ nerd-fonts.jetbrains-mono ];

  nixpkgs.config.permittedInsecurePackages = [
    "firefox-esr-140-bin-unwrapped-140.17.0esr"
  ];

  environment.systemPackages = with pkgs; [
    sbctl # this is needed for lanzaboote (secure boot)
    wget
    curl
    btop
    unzip
    nettools
    git
    vim
    timg
    lshw
    pciutils
    wl-clipboard
    obsidian
    python315
    zathura
    vscode-extensions.vadimcn.vscode-lldb
    claude-code
    texliveFull
    uv
    arxiv-latex-cleaner
    adwaita-icon-theme
    hicolor-icon-theme
    tomat
    bibtex-tidy
    clang-uml
    plantuml
    graphviz
  ];
  programs.direnv.enable = true;
  programs.firefox.enable = true;
  environment.variables.GIT_ASKPASS = ""; # Disables GUI Password prompt for GIT
  # environment.variables.MESA_GL_VERSION_OVERRIDE =
  #   "3.3"; # NOTE This is a fix for alacritty in virtualbox. When the bug is fixed this might not be necessary
  # environment.variables.MESA_GL_VERSION_OVERRIDE =
  #   "2.1"; # NOTE This is a fix for alacritty in virtualbox. When the bug is fixed this might not be necessary

  programs.git = {
    enable = true;
    lfs.enable = true;
    config = {
      core.editor = "nvim";
      pull.rebase = true;
      push.autoSetupRemote = true;
    };
  };
  services.openssh = {
    enable = true;
    settings.UseDns = true;
    settings.PasswordAuthentication = lib.mkDefault false;
  };

  environment.variables.UV_PYTHON_DOWNLOADS = "never";
  # Allow passwordless sudo if connected via ssh and agent is forwarded
  security.pam.sshAgentAuth.enable = true;
  security.pam.services.sudo.sshAgentAuth = true;
  security.sudo.extraConfig = ''
    Defaults env_keep += "TMUX"
  '';

  xdg.mime.defaultApplications = {
    "text/plain" = "org.gnome.TextEditor.desktop";
  };
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-wlr ];
  };
  xdg.icons.enable = true;
}
