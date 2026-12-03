{ config
, pkgs
, stable
, lib
, ...
}:
{
  options.common.alacritty.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Whether to install the nixpkgs alacritty package.

      The nixpkgs build of alacritty needs nixGL to be able to start
      (it cannot find a usable libGL on its own). Hosts that ship their
      own system package (e.g. Fedora Asahi via dnf) should disable this
      and use the system binary instead.
    '';
  };

  options.common.isNixOS = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Whether this host runs NixOS.

      Non-NixOS hosts (e.g. Fedora Asahi) should set this to false so that
      NixOS-oriented packages and desktop integration are not installed via
      Nix. Those hosts are expected to use their distro's native packages
      instead.
    '';
  };

  imports = [
    ./niri.nix
    ./develop.nix
    ./mime.nix
  ];

  config = {
    programs.git = {
      enable = true;
      lfs.enable = true;
      settings.user = {
        name = "Petar Obradovic";
        email = "perazmn@gmail.com";
      };
      includes = [
        {
          condition = "gitdir:~/dmz/";
          path = "~/.gitconfig-decentrala";
        }
      ];
    };

    programs.ghostty = {
      enable = true;
      enableBashIntegration = true;
    };

    programs.starship.enable = true;
    programs.zoxide.enable = true;
    programs.lazygit.enable = true;
    programs.fuzzel.enable = true;
    programs.fzf.enable = true;

    services.cliphist.enable = true;

    programs.btop = {
      enable = true;
      settings = {
        vim_keys = true;
      };
    };

    home.stateVersion = "25.11";

    home.packages =
      (with pkgs; [
        # web
        ungoogled-chromium
        dino
        ferdium

        # Dev tools
        rustup
        go
        lua
        python3
        ripgrep
        fd
        opencode
        stow
        neovim
        # vscode-with-extensions
        vscode

        # System utilities
        wl-clipboard
        wtype
        bluetuith
        fastfetch
        sshfs
        unzip
        zip
        p7zip
        unrar
        jq
        file
        dig
        iperf3
        nmap

        # Files & productivity
        yazi
        man
        dust
        keepassxc
        thunar
        awww
        prettierd
        libreoffice

        # Media
        zathura
        imv
        mpv
        pavucontrol
        crosspipe
        feishin

        nodejs
      ])
      ++ lib.optionals config.common.alacritty.enable [ pkgs.alacritty ]
      ++ lib.optionals config.common.isNixOS (with pkgs; [
        # NixOS-only packages
        kdePackages.okular
        kdePackages.dolphin
        stable.librewolf
        kdePackages.qtsvg
        kdePackages.kio
        kdePackages.kio-fuse
        kdePackages.kio-extras
        qgroundcontrol
      ]);

    dconf.settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
      };
    };
    gtk = lib.mkIf config.common.isNixOS {
      enable = true;
      theme = {
        name = "Adwaita-dark";
        package = pkgs.gnome-themes-extra;
      };
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };
      gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
      gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
      gtk4.theme = config.gtk.theme;
    };

    qt = lib.mkIf config.common.isNixOS {
      enable = true;
      platformTheme.name = "gtk3";
      style = {
        name = "breeze";
        package = pkgs.kdePackages.breeze;
      };
    };

    home.sessionVariables = {
      # EDITOR = "emacs";
    };

    programs.home-manager.enable = true;
  };
}
