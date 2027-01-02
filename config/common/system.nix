# modules/system-common.nix
{
  pkgs,
  config,
  hostName,
  ...
}:

let
  user = "andres";
  imagen = ../../assets/profiles/andres.png;
in

{
  networking.hostName = hostName;

  # Bootloader, Red, Reloj, Locales, Fonts, Docker, GNOME, Sonido, etc.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;

  # LOCAL K8s Cluster
  networking.extraHosts = ''
    127.0.0.1 traefik.devops.lab
    127.0.0.1 argocd.devops.lab
    127.0.0.1 epub-to-audiobook.devops.lab 
    127.0.0.1 flower.devops.lab
  '';

  time.timeZone = "America/Puerto_Rico";
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_ES.UTF-8";
    LC_IDENTIFICATION = "es_ES.UTF-8";
    LC_MEASUREMENT = "es_ES.UTF-8";
    LC_MONETARY = "es_ES.UTF-8";
    LC_NAME = "es_ES.UTF-8";
    LC_NUMERIC = "es_ES.UTF-8";
    LC_PAPER = "es_ES.UTF-8";
    LC_TELEPHONE = "es_ES.UTF-8";
    LC_TIME = "es_ES.UTF-8";
  };

  # Habilitar Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        ControllerMode = "dual";
        Experimental = true;
      };
    };
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true; # Esto permite que las apps que usan PulseAudio funcionen con PipeWire

    # Habilitar WirePlumber (el gestor que maneja el Bluetooth inteligentemente)
    wireplumber.enable = true;
  };

  programs.zsh.enable = true;
  # Solo las que usas en Plasma/Kitty/editor (Inter/Kanit en plasma.nix)
  fonts.packages = with pkgs; [
    jetbrains-mono
    nerd-fonts.jetbrains-mono
    inter
    kanit-font
  ];

  # Usuarios base que están en ambos PCs
  users.users.andres = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
    description = "Andrés";
    hashedPasswordFile = config.age.secrets.pass-andres.path;
  };

  virtualisation.docker.enable = true;
  services.xserver.enable = true;

  services.xserver.excludePackages = with pkgs; [ xterm ];
  services.xserver.xkb = {
    layout = "es";
    variant = "";
  };

  console.keyMap = "es";

  services.flatpak.enable = true;
  xdg.portal.enable = true;

  nixpkgs.config.allowUnfree = true;

  # Trezor (trezorctl/trezor-suite)
  nixpkgs.config.permittedInsecurePackages = [
    #"python3.13-ecdsa-0.19.1"
    #"electron-39.8.10"
  ];

  nix.settings.trusted-users = [
    "root"
    "andres"
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  programs.nano.enable = false;
  programs.vim.enable = true;
  environment.variables.EDITOR = "vim";

  system.activationScripts.script.text = ''
    mkdir -p /var/lib/AccountsService/{icons,users}
    cp ${imagen} /var/lib/AccountsService/icons/${user}
    echo -e "[User]\nIcon=/var/lib/AccountsService/icons/${user}" > /var/lib/AccountsService/users/${user}
    chown root:root /var/lib/AccountsService/users/${user}
    chmod 0600 /var/lib/AccountsService/users/${user}
    chown root:root /var/lib/AccountsService/icons/${user}
    chmod 0444 /var/lib/AccountsService/icons/${user}
  '';

  programs.nh = {
    enable = true;
    flake = "/etc/nixos";
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 7d --keep 3";
    };
  };

  environment.shellAliases = {
    nr = "nh os switch -H ${hostName}";
    nhc = "nh clean all --keep 3";
    ld = "lazydocker";
    lg = "lazygit";
    pl = "prismlauncher";
    nixcheck = "nix run nixpkgs#nix-health";
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "breeze";
  };

  services.desktopManager.plasma6.enable = true;
  programs.dconf.enable = true;

  nix.settings.auto-optimise-store = true;
  programs.command-not-found.enable = false;

  # firmware updates
  services.fwupd.enable = true;

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend"; # tapa con batería
    HandleLidSwitchExternalPower = "ignore"; # tapa con corriente
    HandleLidSwitchDocked = "ignore";
    HandlePowerKey = "suspend";
  };

  services.upower = {
    percentageLow = 20;
    percentageCritical = 10;
    percentageAction = 5;
    criticalPowerAction = "Hibernate";
  };

  # El descubrimiento de impresoras 3D por red
  services.avahi = {
    enable = true;
    nssmdns4 = true; # el sistema resuelva nombres .local
    openFirewall = true; # para que NixOS no bloquee el tráfico de la impresora
  };

  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/2017c0df-b719-4f90-bd32-a7e63856e22e";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
    ];
  };

  # Configuración específica de Hardware/Seguridad para casa
  services.trezord.enable = true;
  services.udev.packages = with pkgs; [ trezor-udev-rules ];

}
