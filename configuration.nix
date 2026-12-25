{
  config,
  pkgs,
  pkgs-unstable,
  pkgs-cuda,
  system,
  inputs,
  functions,
  ...
}: {
  imports =
    [
      inputs.steam-presence.nixosModules.steam-presence
    ]
    ++ functions.ifExists ./device-specific/configuration.nix;

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
  };

  nix.gc = {
    automatic = true;
    options = "-d";
  };

  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [];

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
    device = "nodev";
  };

  networking.hostName = "nixos";

  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [47984 47989 47990 48010];
    allowedUDPPortRanges = [
      {
        from = 47998;
        to = 48000;
      }
      {
        from = 8000;
        to = 8010;
      }
    ];
  };

  time.timeZone = "Asia/Taipei";

  i18n.defaultLocale = "zh_TW.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "zh_TW.UTF-8";
    LC_IDENTIFICATION = "zh_TW.UTF-8";
    LC_MEASUREMENT = "zh_TW.UTF-8";
    LC_MONETARY = "zh_TW.UTF-8";
    LC_NAME = "zh_TW.UTF-8";
    LC_NUMERIC = "zh_TW.UTF-8";
    LC_PAPER = "zh_TW.UTF-8";
    LC_TELEPHONE = "zh_TW.UTF-8";
    LC_TIME = "zh_TW.UTF-8";
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      qt6Packages.fcitx5-chinese-addons
      fcitx5-mcbopomofo
      fcitx5-table-extra
      fcitx5-anthy
      fcitx5-gtk
    ];
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
      cascadia-code
    ];

    fontconfig = {
      defaultFonts = {
        serif = ["NotoSerifCJKTC" "NotoSerifCJKJP" "NotoSerifCJKKR" "NotoSerifCJKSC"];
        sansSerif = ["NotoSansCJKTC" "NotoSansCJKJP" "NotoSansCJKKR" "NotoSansCJKSC"];
        monospace = ["JetBrainsMonoNLNerdFontMono"];
      };
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  hardware.opentabletdriver.enable = true;

  hardware.uinput.enable = true;

  services.xserver.enable = true;

  services.desktopManager.gnome = {
    enable = true;
    # extraGSettingsOverridePackages = [pkgs.mutter];
  };

  services.displayManager.gdm = {
    enable = true;
  };

  services.xserver.xkb = {
    layout = "tw";
    variant = "";
  };

  hardware.printers = {
    ensurePrinters = [
      {
        name = "Brother_HL-1210W";
        deviceUri = "http://192.168.1.114";
        model = "brother-HL1210W-cups-en.ppd";
        ppdOptions = {
          PageSize = "A4";
        };
      }
    ];

    ensureDefaultPrinter = "Brother_HL-1210W";
  };

  services.printing = {
    enable = true;
    drivers = [pkgs.cups-brother-hl1210w];
  };

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
  };

  services.tailscale = {
    enable = true;
  };

  services.pulseaudio.enable = false;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
  };

  security.rtkit.enable = true;

  services.udev.packages = with pkgs; [
    platformio-core
    platformio-core.udev
    openocd
  ];

  services.envfs.enable = true;
  services.flatpak.enable = true;
  services.fwupd.enable = true;

  virtualisation.spiceUSBRedirection.enable = true;
  virtualisation.docker.enable = true;

  users.users.elepot = {
    isNormalUser = true;
    description = "ELEPOT";
    extraGroups = ["networkmanager" "wheel" "dialout" "audio" "uinput" "docker"];
  };

  users.users.guest = {
    isNormalUser = true;
    description = "guest";
    extraGroups = ["networkmanager" "wheel" "dialout" "audio" "uinput" "docker"];
  };

  users.groups.libvirtd.members = ["elepot"];

  programs.virt-manager.enable = true;

  programs.nix-ld.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;

    presence = {
      enable = true;
      steamApiKeyFile = "/run/secrets/steam_api_key";
      userIds = ["elepot404"];
    };
  };

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "alacritty";
  };

  environment.systemPackages = with pkgs; [
    # cli tools
    wev # keytester
    xdg-terminal-exec
    libnotify
    fontconfig

    rsync # better cp
    ripgrep
    tree
    gt5

    zip
    unzip
    file
    wget
    progress
    toybox

    ntfs3g # ntfs disk fixer
    libguestfs-with-appliance # mount vhdx
    exfatprogs
    #cdrkit
    #libaacs
    pkgs-unstable.makemkv

    nmap

    ffmpeg
    yt-dlp
    libheif

    htop
    fastfetch
    hotspot

    lm_sensors
    lshw
    pciutils
    iw

    alsa-utils
    qpwgraph
    pavucontrol

    steam-run

    git
    jujutsu
    vim
    docker
    gdtoolkit_4

    alejandra # .nix formatter
    nix-ld

    qemu

    # tui
    opencode

    # gui
    inputs.zen-browser.packages.${stdenv.hostPlatform.system}.default
    obsidian
    libreoffice
    discord
    swayimg
    xeyes
    chromium
    prismlauncher
    anki-bin
    appeditor
    proton-vpn
    jetbrains-toolbox
    vscode
    codeblocks
    gparted
    openutau
    reaper
    vital
    godot
    krita
    osu-lazer-bin
    eyedropper
    pkgs-cuda.blender
    inkscape
    moonlight
    qbittorrent

    gnome-tweaks
    adw-gtk3
    wl-clipboard
    # gnome extensions
    gnomeExtensions.kimpanel
    gnomeExtensions.workspaces-indicator-by-open-apps
    gnomeExtensions.paperwm
    #faudio
    #alsa-lib
    #mission-center
  ];

  environment.variables = {
    EDITOR = "nvim";
    SYSTEMD_EDITOR = "nvim";
    VISUAL = "nvim";
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    ELECTRON_OZONE_PLATFORM_HINT = "";
    COGL_ATLAS_DEFAULT_BLIT_MODE = "framebuffer";
    GSK_RENDERER = "ngl";
    GSETTINGS_SCHEMA_DIR = "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}/glib-2.0/schemas";
  };

  system.stateVersion = "25.11"; # Did you read the comment?
}
