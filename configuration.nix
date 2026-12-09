# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, pkgs-unstable, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./modules/virt.nix
      ./modules/desktop.nix
      # ./modules/statusbar.nix   # dwm/slstatus bar scripts (suckless, disabled)
      ./modules/laptop.nix
      ./modules/tailscale.nix
      ./modules/encryption.nix
    ];

  # Bootloader.
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/nvme0n1";
  boot.loader.grub.useOSProber = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };
  hardware.bluetooth.enable = true;
#  services.blueman.enable = true;

  networking.hostName = "nix"; # Define your hostname.
  #networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.networkmanager.ensureProfiles = {
    profiles = {
      eno0-mgmt = {
        connection = {
          id = "eno0-mgmt";
          type = "ethernet";
          interface-name = "eno0";
        };
        ipv4 = {
          method = "manual";
          addresses = "192.168.10.50/24";
          gateway = "192.168.10.1";
          routes = "192.168.20.0/24,192.168.10.1,100 192.168.30.0/24,192.168.10.1,100 192.168.40.0/24,192.168.10.1,100 192.168.50.0/24,192.168.10.1,100";
          dns = "192.168.10.1";
        };
        ipv6 = {
          method = "disabled";
        };
      };
    };
  };
  networking.nameservers = [ "1.1.1.1#one.one.one.one" "1.0.0.1#one.one.one.one" ];

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSSEC = "true";
      Domains = [ "~." ];
      FallbackDNS = [ "1.1.1.1#one.one.one.one" "1.0.0.1#one.one.one.one" ];
      DNSOverTLS = "true";
    };
  };

  # Proton VPN (WireGuard) needs loose reverse-path filtering to work with the NixOS firewall
  networking.firewall.checkReversePath = "loose";

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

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
  
  services.udisks2.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "uk";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.user = {
    isNormalUser = true;
    description = "user";
    extraGroups = [ "networkmanager" "wheel" "input" ]; # input: touchpad gestures
    packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  
  # KDE Plasma 6 (Wayland by default; "Plasma (X11)" is selectable in SDDM)
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.desktopManager.plasma6.enable = true;

  # X server stays on for SDDM / the Plasma X11 session and the xkb layout
  # above; key repeat on Wayland is set in System Settings > Keyboard.
  services.xserver = {
    enable = true;
    autoRepeatDelay = 200;
    autoRepeatInterval = 35;
  };

  # --- suckless (dwm/ly), disabled in favour of KDE ---------------------
  # services.displayManager.ly.enable = true;
  # services.xserver.windowManager.dwm = {
  #   enable = true;
  #   package = pkgs.dwm.overrideAttrs (old: {
  #     src = ./config/dwm;
  #     # swallow patch needs the X-Resource extension (xcb-res) for window PIDs
  #     buildInputs = old.buildInputs ++ [ pkgs.libxcb ];
  #   });
  # };
  #
  # # slstatus with our config.h, defined once here; home-manager uses the same
  # # pkgs (useGlobalPkgs), so home.nix starts exactly this build.
  # nixpkgs.overlays = [
  #   (final: prev: {
  #     slstatus = prev.slstatus.override {
  #       conf = builtins.readFile ./config/slstatus/config.h;
  #     };
  #   })
  # ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget

  # programs.thunar.enable = true;   # Dolphin (Plasma) replaces it

  environment.systemPackages = (with pkgs; [
    
    pavucontrol

    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
   
    gnupg
    wget
    curl
    git
    # st          # suckless terminal, Konsole replaces it

    obsidian

    keepassxc

    librewolf
    firefox

    pkgs-unstable.proton-vpn
    pkgs-unstable.proton-pass

    onlyoffice-desktopeditors
    kdePackages.okular

    mullvad-browser

    # eduroam via DFN easyroam: download the PKCS12 from easyroam.de, then
    # `easyroam-connect file.p12` writes the NetworkManager profile
    (writeShellApplication {
      name = "easyroam-connect";
      runtimeInputs = [ openssl networkmanager gawk gnugrep coreutils ];
      text = builtins.readFile ./scripts/easyroam-connect.sh;
    })

    btop
    # slstatus    # suckless
    nvd
  ]); 
#  ++ 
#  (with pkgs-unstable; [
#
#  ]);

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # keep the 119G disk from filling up with old generations
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings.auto-optimise-store = true;   # hardlink identical store files
  boot.loader.grub.configurationLimit = 10;  # max. entries in the boot menu

  # compressed swap in RAM (no swap partition on this machine)
  zramSwap.enable = true;

  # firmware updates (BIOS/EC/...): `fwupdmgr refresh && fwupdmgr update`
  services.fwupd.enable = true;

  # nh: `nh os switch` rebuilds this flake and shows a diff of what changed
  # (the nrs alias uses it); nvd (in systemPackages) compares generations
  programs.nh = {
    enable = true;
    flake = "/home/user/nixos-dotfiles";
  };

  # the classic command-not-found needs channels; nix-index (home.nix) replaces it
  programs.command-not-found.enable = false;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # gpg-agent with a Qt passphrase dialog (needed for key generation and
  # signing git commits, also from IDEs)
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-qt;
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}
