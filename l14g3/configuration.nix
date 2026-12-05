# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, agenix, microvm, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      # ../services/uptrust-cache.nix
      agenix.nixosModules.default
      microvm.nixosModules.host
    ];

  # nixpkgs.overlays = lib.singleton (final: prev: {
  #   kdePackages = prev.kdePackages // {
  #     plasma-workspace = let

  #       # the package we want to override
  #       basePkg = prev.kdePackages.plasma-workspace;

  #       # a helper package that merges all the XDG_DATA_DIRS into a single directory
  #       xdgdataPkg = pkgs.stdenv.mkDerivation {
  #         name = "${basePkg.name}-xdgdata";
  #         buildInputs = [ basePkg ];
  #         dontUnpack = true;
  #         dontFixup = true;
  #         dontWrapQtApps = true;
  #         installPhase = ''
  #           mkdir -p $out/share
  #           ( IFS=:
  #             for DIR in $XDG_DATA_DIRS; do
  #               if [[ -d "$DIR" ]]; then
  #                 cp -r $DIR/. $out/share/
  #                 chmod -R u+w $out/share
  #               fi
  #             done
  #           )
  #         '';
  #       };

  #       # undo the XDG_DATA_DIRS injection that is usually done in the qt wrapper
  #       # script and instead inject the path of the above helper package
  #       derivedPkg = basePkg.overrideAttrs {
  #         preFixup = ''
  #           for index in "''${!qtWrapperArgs[@]}"; do
  #             if [[ ''${qtWrapperArgs[$((index+0))]} == "--prefix" ]] && [[ ''${qtWrapperArgs[$((index+1))]} == "XDG_DATA_DIRS" ]]; then
  #               unset -v "qtWrapperArgs[$((index+0))]"
  #               unset -v "qtWrapperArgs[$((index+1))]"
  #               unset -v "qtWrapperArgs[$((index+2))]"
  #               unset -v "qtWrapperArgs[$((index+3))]"
  #             fi
  #           done
  #           qtWrapperArgs=("''${qtWrapperArgs[@]}")
  #           qtWrapperArgs+=(--prefix XDG_DATA_DIRS : "${xdgdataPkg}/share")
  #           qtWrapperArgs+=(--prefix XDG_DATA_DIRS : "$out/share")
  #         '';
  #       };

  #     in derivedPkg;
  #   };
  # });

  # Age
  age.secrets = {
    github-access-token.file = ../secrets/github-access-token.age;
    # uptrust-cache-ip-address.file = ../secrets/uptrust-cache-ip-address.age;
    # uptrust-cache-ed25519-public-key.file = ../secrets/uptrust-cache-ed25519-public-key.age;
    # uptrust-cache-rsa-public-key.file = ../secrets/uptrust-cache-rsa-public-key.age;
    # uptrust-cache-trusted-public-key.file = ../secrets/uptrust-cache-trusted-public-key.age;
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 8;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices."luks-7b4f4406-801b-44e3-a9d3-36035ea12242".device = "/dev/disk/by-uuid/7b4f4406-801b-44e3-a9d3-36035ea12242";
  boot.kernel.sysctl = {
    "vm.swappiness" = 10;
  };
  boot.kernelParams = [ "nmi_watchdog=0" ];
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos-l14g3"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.networkmanager.appendNameservers = ["100.100.100.100"];
  # networking.search = ["tail603c.ts.net"];

  hardware.bluetooth.enable = true;
  hardware.logitech.wireless.enable = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-compute-runtime
      intel-media-driver
      libvdpau-va-gl
      vpl-gpu-rt
    ];
  };
  environment.sessionVariables = { LIBVA_DRIVER_NAME = "iHD"; };

  # Set your time zone.
  # time.timeZone = "America/Chicago";
  time.timeZone = "Australia/Sydney";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_AU.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_AU.UTF-8";
    LC_IDENTIFICATION = "en_AU.UTF-8";
    LC_MEASUREMENT = "en_AU.UTF-8";
    LC_MONETARY = "en_AU.UTF-8";
    LC_NAME = "en_AU.UTF-8";
    LC_NUMERIC = "en_AU.UTF-8";
    LC_PAPER = "en_AU.UTF-8";
    LC_TELEPHONE = "en_AU.UTF-8";
    LC_TIME = "en_AU.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = true;
  services.desktopManager.plasma6.enable = true;
  # services.input-remapper.enable = true;
  services.resolved.enable = true;
  services.speechd.enable = lib.mkForce false;
  systemd.user.services.orca.enable = false;
  systemd.user.services.orca.wantedBy = lib.mkForce [];
  services.tailscale.enable = true;
  services.tailscale.useRoutingFeatures = "client";

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
    options = "ctrl:nocaps";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;
  services.printing.drivers = with pkgs; [ cups-filters cups-browsed brlaser ];

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    # media-session.enable = true;
  };

  services.fwupd.enable = true;
  services.fstrim.enable = true;

  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "atem-udev-rules";
      text = ''SUBSYSTEM=="usb", ATTRS{idVendor}=="1edb", ATTRS{idProduct}=="be56", TAG+="uaccess"'';
      destination = "/etc/udev/rules.d/20-atem.rules";
    })
    pkgs.via
  ];

  security.pam.loginLimits = [
    { domain = "@audio"; type = "-"; item = "rtprio"; value = "95"; }
    # { domain = "@audio"; type = "-"; item = "memlock"; value = "524288"; } # optional
  ];

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.vaibhavsagar = {
    isNormalUser = true;
    description = "Vaibhav Sagar";
    extraGroups = [ "audio" "dialout" "docker" "libvirtd" "kvm" "qemu" "networkmanager" "wheel" ];
  };

  users.groups.libvirtd.members = ["vaibhavsagar"];

  # Install firefox.
  programs.firefox.enable = true;
  programs.bash.blesh.enable = true;
  programs.bash.completion.enable = true;
  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;
  programs.kdeconnect.enable = true;
  programs.kde-pim.enable = false;
  programs.dconf.enable = true;
  programs.virt-manager.enable = true;
  programs.vlc.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.distributedBuilds = true;
  nix.settings.builders-use-substitutes = true;

  nix.buildMachines = [
    {
      hostName = "100.124.243.32";
      sshUser = "vaibhavsagar";
      sshKey = "/home/vaibhavsagar/.ssh/id_ed25519";
      system = pkgs.stdenv.hostPlatform.system;
      supportedFeatures = [ "nixos-test" "big-parallel" "kvm" ];
    }
  ];

  nix.settings = {
    auto-optimise-store = true;
    substituters = [
      "https://cache.nixos.org?priority=1"
      "https://vaibhavsagar.cachix.org?priority=2"
      "https://ihaskell.cachix.org?priority=3"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "ihaskell.cachix.org-1:WoIvex/Ft/++sjYW3ntqPUL3jDGXIKDpX60pC8d5VLM="
      "vaibhavsagar.cachix.org-1:PxFckJ8oAzgF4sdFJ855Fw38yCVbXmzJ98Cc6dGzcE0="
    ];
    build-cores = 10;
    max-jobs = "auto";
    trusted-users = [ "@wheel" ];
  };

  nix.extraOptions = ''
    experimental-features = nix-command flakes
    !include ${config.age.secrets.github-access-token.path}
  '';

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    agenix.packages.x86_64-linux.default
    config.boot.kernelPackages.turbostat
    kdePackages.ark
    atuin
    # beekeeper-studio
    blesh
    cabal-install
    cabal2nix
    dosfstools
    elan
    exfat
    kdePackages.filelight
    # haskellPackages.fourmolu
    gimp
    git
    diff-so-fancy
    gnugrep
    gnumake
    gnupg
    google-chrome
    gparted
    haskellPackages.ghcid
    # hlint
    htop
    jack2
    jq
    kdiskmark
    killall
    krita
    krusader
    lm_sensors
    monitorets
    neovim
    neovim-qt
    nix-prefetch-git
    nix-output-monitor
    ntfs3g
    # (import obelisk { system = "x86_64-linux"; }).command
    obs-studio
    kdePackages.okular
    plover
    powertop
    qjackctl
    ripgrep
    # ruff
    signal-desktop
    slack
    solaar
    # sops
    spek
    spotify
    supercollider-with-sc3-plugins
    tmux
    tree
    # tuxguitar
    unrar
    unzip
    via
    vim-full
    virt-manager
    virt-viewer
    spice
    spice-gtk
    spice-protocol
    virtio-win
    win-spice
    # wineWowPackages.staging
    # winetricks
    wezterm
    wl-clipboard
    zoom-us
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.lxc.enable = true;
  virtualisation.waydroid.enable = true;
  virtualisation.waydroid.package = pkgs.waydroid-nftables;
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      swtpm.enable = true;
    };
  };
  virtualisation.spiceUSBRedirection.enable = true;
  services.spice-vdagentd.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
  networking.firewall = {
    trustedInterfaces = [ "tailscale0" ];
    allowedUDPPorts = [ config.services.tailscale.port ];
    allowedTCPPorts = [ 22 ];
    checkReversePath = "loose";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?

}
