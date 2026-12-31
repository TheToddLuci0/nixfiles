{den, ...}: {
  den.aspects.notroot = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      (den.batteries.unfree ["obsidian"])
      den.aspects.kitty
      den.aspects.fish
      den.aspects.nvf
      den.aspects.dev
      den.aspects.nix-locate
      den.aspects.proton
    ];

    homeManager = {
      pkgs,
      lib,
      ...
    }: {
      home.uid = lib.mkDefault 1000;
      home.packages = with pkgs; [
        signal-desktop
        ripgrep
        uv
        proton-vpn-cli
        proton-vpn
      ];
      programs.obsidian = {
        enable = true;
        cli.enable = true;
      };
      programs.git = {
        enable = true;
        signing = {
          key = pkgs.lib.mkDefault "E26D48B308C7C1C39CD3C3E686B35D9789EBE4A5";
          signByDefault = true;
          format = "openpgp";
        };
        settings = {
          core.excludesfile = "~/.gitignore_global";
          init.defaultBranch = "main";
          user.name = "E26D48B308C7C1C39CD3C3E686B35D9789EBE4A5";
          user.email = "thetoddluci0@pm.me";
          push.autoSetupRemote = true;
        };
      };
      programs.gpg.enable = true;
      services.gpg-agent.enable = true;

      programs.eza = {
        enable = true;
        git = true;
        icons = "auto";
      };
      home.shellAliases = {
        ll = "eza -lA";
      };
      # home.file.".config/eza/theme.yml".text = pkgs.lib.readFile ../../assets/eza_onedark.yml;
    };

    provides.to-hosts = {
      # 1password needs to be configured at the host level to allow
      # it to do the magic socket / polkit things.
      nixos.programs = {
        _1password.enable = true;
        _1password-gui.enable = true;
        _1password-gui.polkitPolicyOwners = ["notroot"];
      };
    };

    provides.toaster-oven = {
      includes = [den.aspects.niri];
    };

    provides.coffee-machine = {
      includes = [den.aspects.gnome];
      homeManager = {pkgs, ...}: {
        imports = [../_homeManager/coffee-machine_notroot/home.nix];
        home.packages = [
          pkgs.deezer-desktop
          pkgs.vlc
        ];
      };
    };
    provides.work-nixos = {
      includes = [den.aspects.gnome];
      homeManager = {pkgs, ...}: {
        imports = [../_homeManager/work_notroot/home.nix];
      };
    };
    provides.spaghetti-llc = {
      includes = [den.aspects.gnome];
      homeManager = {pkgs, ...}: {
        imports = [../_homeManager/spaghetti-llc_notroot/home.nix];
      };
    };
  };
}
