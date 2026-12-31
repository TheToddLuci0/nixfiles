{
  inputs,
  den,
  ...
}: {
  flake-file.inputs.noctalia = {
    url = "github:noctalia-dev/noctalia";
    inputs.nixpkgs.follows = "nixpkgs"; # this line is optional, prevents downloading two versions of nixpkgs but disables cache
  };

  den.aspects.niri = {
    nixos = {pkgs, ...}: {
      nix.settings = {
        # This won't help much since we follow nixpkgs, but maybe it'll save a couple of seconds here and there
        extra-substituters = ["https://noctalia.cachix.org"];
        extra-trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
      };
      imports = [(inputs.noctalia.nixosModules.default)];
      programs.niri.enable = true;
      systemd.user.services.niri.enableDefaultPath = false;
      security.polkit.enable = true;
      services.gnome.gnome-keyring.enable = true; # secret service
      security.pam.services.swaylock = {};

      # programs.waybar.enable = true; # top bar
      # environment.systemPackages = with pkgs; [
      #   waybar
      #   kitty
      #   fuzzel
      #   swaylock
      #   mako
      #   swayidle
      #   xwayland-satellite # xwayland support
      # ];

      programs.noctalia = {
        enable = true;
        # systemd.enable = true;

        # Enables NetworkManager, Bluetooth, UPower, and a power profile service.
        recommendedServices.enable = true;
      };

      services.displayManager.noctalia-greeter = {
        enable = true;
        # settings = {
        #   cursor.size = 24;
        #   keyboard.layout = "us";
        # };
        cursorTheme = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Ice";
        };
      };
    };

    homeManager = {pkgs, lib, ...}: {
      imports = [
        inputs.noctalia.homeModules.default
      ];
      wayland.windowManager.niri.enable = true;
      xdg.configFile."niri/config.kdl".source = ../../assets/configs/niri.kdl;

      # Electron (there fore Signal) doesn't handle "atypical" window managers well.
      # Rather than checking if libsecret is available, it has a switch to check the WM name
      # and load based on that. This creates a desktop entry that tells it to use libsecret.
      xdg.desktopEntries = {
        signal = {
          name = "signal";
          genericName = "Signal";
          exec = "${lib.getExe pkgs.signal-desktop} --password-store=gnome-libsecret %U";
          type = "Application";
          terminal = false;
          icon = "signal-desktop";
          comment = "Private messaging from your desktop";
          mimeType = [
            "x-scheme-handler/sgnl"
            "x-scheme-handler/signalcaptcha"
          ];
          categories = [
            "Network"
            "InstantMessaging"
            "Chat"
          ];
          # The default desktop item from pkgs sets this, but HM doesn't support in attrs,
          # and it breaks if put here. It doesn't seem to be necessary?
          # settings = 
          #   startupWMClass = "signal";
          # };
        };
      };

      programs.fuzzel.enable = true;
      services.mako = {
        enable = true;
        settings = {
          default-timeout = 1500;
        };
      };
      programs.kitty.enable = true;
      # services.polkit-gnome.enable = true;
      # programs.waybar.enable = true;
      # programs.waybar.systemd.enable = false;

      # Explicit enable so stylix theming get's pulled.
      # A couple places pull it in via pkgs, but that doesn't
      # write the conf
      programs.rofi.enable = true;
      services.gpg-agent.pinentry.package = pkgs.pinentry-rofi;
      programs.noctalia = {
        enable = true;
        systemd.enable = true;
        # Because Stylix uses nix attrs, trying to use a file path or string breaks things.
        # `importTOML` converts the file to an attrset we can merge. 
        settings = lib.importTOML ../../assets/configs/noctalia.toml;
      };
      home.packages = [
        pkgs.xwayland-satellite # xwayland support
      ];
    };
  };
}
