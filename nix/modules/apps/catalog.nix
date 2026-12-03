{
  lib,
  pkgs,
  pkgsUnstable,
  pkgsPinned,
  symlinkConfig,
}:

{
  bundleNames = [
    "cli"
    "desktop"
    "security"
    "fonts"
    "communication"
    "dev"
    "cloud"
    "gamedev"
  ];

  applications = {
    neovim = {
      contributions.packages = [ pkgs.neovim ];
      command = "${pkgs.neovim}/bin/nvim";
      secrets.requires = [
        "vault.models"
        "vault.developer-tools"
      ];
      bundles = [ "cli" ];
    };
    "1password" = {
      bundles = [
        "desktop"
        "security"
      ];
      requirements = {
        systems = [
          "x86_64-linux"
          "x86_64-darwin"
          "aarch64-darwin"
        ];
        operatingSystems = [
          "arch"
          "darwin"
          "fedora"
        ];
        hasDesktop = true;
      };
      contributions = {
        nativePackages.arch.aur = [
          "1password"
          "1password-cli"
        ];
        nativePackages.darwin.homebrew.casks = [
          "1password"
          "1password-cli"
        ];
        nativePackages.fedora.dnf = {
          packages = [
            "1password"
            "1password-cli"
          ];
          repositories."1password" = {
            baseurl = "https://downloads.1password.com/linux/rpm/stable/$basearch";
            gpgkey = "https://downloads.1password.com/linux/keys/1password.asc";
            repoGpgCheck = true;
          };
        };
      };
    };
    android-tools = {
      contributions.nativePackages = {
        arch.pacman = [ "android-tools" ];
        darwin.homebrew.casks = [ "android-platform-tools" ];
        fedora.dnf.packages = [ "android-tools" ];
      };
      bundles = [ ];
    };
    artcraft-launcher = {
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.hasDesktop = true;
      contributions.nativePackages = {
        arch.aur = [ "artcraft-launcher-bin" ];
        fedora.dnf = {
          packages = [ "artcraft-launcher" ];
          repositories.artcraft = {
            baseurl = "https://getartcraft.com/rpm";
            gpgkey = "https://getartcraft.com/keys/artcraft.asc";
            repoGpgCheck = true;
          };
        };
      };
      bundles = [ "desktop" ];
    };
    ast-grep = {
      contributions.packages = [ pkgs.ast-grep ];
      bundles = [ "dev" ];
    };
    awscli2 = {
      contributions.packages = [ pkgs.awscli2 ];
      bundles = [
        "cloud"
      ];
    };
    bat = {
      contributions.programs.bat.enable = true;
      bundles = [ "cli" ];
    };
    betterbird = {
      flatpak = {
        id = "eu.betterbird.Betterbird";
        overrides.Context = {
          filesystems = [
            "xdg-documents:ro"
            "xdg-download"
            "xdg-desktop:ro"
            "xdg-pictures:ro"
            "xdg-videos:ro"
            "xdg-run/gnupg"
            "~/.gnupg"
          ];
          sockets = [ "gpg-agent" ];
        };
      };
      bundles = [ "communication" ];
    };
    blender = {
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.hasDesktop = true;
      flatpak.id = "org.blender.Blender";
      bundles = [ "gamedev" ];
    };
    carapace = {
      contributions.programs.carapace.enable = true;
      bundles = [ "cli" ];
    };
    deskflow = {
      flatpak.id = "org.deskflow.deskflow";
      bundles = [ "desktop" ];
    };
    devcontainer = {
      contributions.packages = [ pkgs.devcontainer ];
      bundles = [ ];
    };
    discord = {
      flatpak = {
        id = "com.discordapp.Discord";
        overrides.Context.filesystems = [
          "home:ro"
          "xdg-documents:ro"
          "xdg-download"
          "xdg-desktop"
          "xdg-pictures:ro"
          "xdg-videos:ro"
        ];
      };
      bundles = [ "communication" ];
    };
    distroshelf = {
      flatpak.id = "com.ranfdev.DistroShelf";
      bundles = [ ];
    };
    dropbox = {
      flatpak.id = "com.dropbox.Client";
      bundles = [ ];
    };
    eza = {
      contributions.programs.eza = {
        enable = true;
        colors = "always";
        icons = "always";
        extraOptions = [
          "--hyperlink"
          "--group-directories-first"
          "--header"
        ];
        theme = {
          filekinds.symlink.is_italic = true;
          symlink_path.is_italic = true;
          broken_symlink_path.is_italic = true;
          broken_path_overlay.is_italic = true;
        };
      };
      bundles = [ "cli" ];
    };
    fd = {
      contributions.programs.fd.enable = true;
      bundles = [ "cli" ];
    };
    ffmpeg = {
      contributions.packages = [
        ((pkgsPinned.ffmpeg-full.override { withUnfree = true; }).overrideAttrs (_: {
          doCheck = false;
        }))
      ];
      bundles = [ ];
    };
    firefox = {
      contributions.nativePackages = {
        arch.pacman = [ "firefox" ];
        darwin.homebrew.casks = [ "firefox" ];
        fedora.dnf.packages = [ "firefox" ];
      };
      bundles = [ ];
    };
    fzf = {
      contributions.programs.fzf.enable = true;
      contributions.xdgConfigFiles."fzf" = symlinkConfig "fzf";
      bundles = [ "cli" ];
    };
    google-chrome = {
      contributions.nativePackages = {
        arch.aur = [ "google-chrome" ];
        darwin.homebrew.casks = [ "google-chrome" ];
        fedora.dnf = {
          packages = [ "google-chrome-stable" ];
          repositories.google-chrome = {
            baseurl = "https://dl.google.com/linux/chrome/rpm/stable/$basearch";
            gpgkey = "https://dl.google.com/linux/linux_signing_key.pub";
          };
        };
      };
      bundles = [ ];
    };
    google-cloud-sdk = {
      contributions.packages = [ pkgs.google-cloud-sdk ];
      bundles = [ "cloud" ];
    };
    godot = {
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.hasDesktop = true;
      flatpak.id = "org.godotengine.GodotSharp";
      bundles = [ "gamedev" ];
      # Run inside Godot's sandbox, launching Blender through the host.
      contributions.homeFiles.".local/share/godot-flatpak/bin/blender" = {
        executable = true;
        text = ''
          #!/bin/sh
          exec flatpak-spawn --host flatpak run org.blender.Blender "$@"
        '';
      };
    };
    gearlever = {
      flatpak.id = "it.mijorus.gearlever";
      bundles = [ ];
    };
    gh = {
      command = "${pkgs.gh}/bin/gh";
      secrets.provides.GH_TOKEN = "op://Personal/GitHub CLI/token";
      contributions.packages = [ pkgs.gh ];
      bundles = [ "dev" ];
    };
    ghostty = {
      requirements.operatingSystems = [
        "arch"
        "darwin"
        "fedora"
      ];
      requirements.hasDesktop = true;
      contributions.nativePackages = {
        arch.pacman = [ "ghostty" ];
        darwin.homebrew.casks = [ "ghostty" ];
        fedora.dnf = {
          packages = [ "ghostty" ];
          repositories.ghostty-copr = {
            baseurl = "https://download.copr.fedorainfracloud.org/results/scottames/ghostty/fedora-$releasever-$basearch/";
            gpgkey = "https://download.copr.fedorainfracloud.org/results/scottames/ghostty/pubkey.gpg";
          };
        };
      };
      bundles = [ "desktop" ];
    };
    gitleaks = {
      contributions.packages = [ pkgs.gitleaks ];
      bundles = [
        "security"
        "dev"
      ];
    };
    glow = {
      contributions.packages = [ pkgs.glow ];
      bundles = [ "cli" ];
    };
    graphviz = {
      contributions.packages = [ pkgs.graphviz ];
      bundles = [ "cli" ];
    };
    gron = {
      contributions.packages = [ pkgs.gron ];
      bundles = [
        "cli"
      ];
    };
    jq = {
      contributions.packages = [ pkgs.jq ];
      bundles = [
        "cli"
      ];
    };
    lazydocker = {
      contributions.packages = [ pkgs.lazydocker ];
      bundles = [
        "cli"
        "dev"
      ];
    };
    lazygit = {
      command = "${pkgs.lazygit}/bin/lazygit";
      secrets.requires = [ "apps.gh" ];
      contributions.packages = [ pkgs.lazygit ];
      contributions.xdgConfigFiles."lazygit" = symlinkConfig "lazygit";
      bundles = [
        "cli"
        "dev"
      ];
    };
    lazyjournal = {
      contributions.packages = [ pkgs.lazyjournal ];
      bundles = [ "cli" ];
    };
    master-pdf-editor = {
      contributions.packages = [ pkgs.masterpdfeditor4 ];
      bundles = [ ];
    };
    nh = {
      contributions.packages = [ pkgs.nh ];
      bundles = [ "cli" ];
    };
    nix-output-monitor = {
      contributions.packages = [ pkgs.nix-output-monitor ];
      bundles = [ "cli" ];
    };
    nixd = {
      contributions.packages = [ pkgs.nixd ];
      bundles = [ "cli" ];
    };
    nixfmt = {
      contributions.packages = [ pkgs.nixfmt ];
      bundles = [ "cli" ];
    };
    nodejs = {
      contributions.packages = [ pkgs.nodejs_24 ];
      bundles = [ "cli" ];
    };
    onlyoffice = {
      flatpak.id = "org.onlyoffice.desktopeditors";
      bundles = [ "desktop" ];
    };
    partitionmanager = {
      bundles = [ "desktop" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "kde" ];
      contributions.nativePackages = {
        arch.pacman = [ "partitionmanager" ];
        fedora.dnf.packages = [ "kde-partitionmanager" ];
      };
    };
    pay-respects = {
      contributions.packages = [ pkgs.pay-respects ];
      bundles = [ "cli" ];
    };
    ripgrep = {
      contributions.programs.ripgrep.enable = true;
      bundles = [ "cli" ];
    };
    semgrep = {
      contributions.packages = [ pkgs.semgrep ];
      bundles = [
        "security"
        "dev"
      ];
    };
    shelly = {
      bundles = [ "desktop" ];
      requirements.hasDesktop = true;
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      contributions.nativePackages = {
        arch.pacman = [ "shelly" ];
        # Discover is Fedora KDE's graphical RPM and Flatpak manager.
        fedora.dnf.packages = [
          "plasma-discover"
          "plasma-discover-flatpak"
          "plasma-discover-packagekit"
        ];
      };
    };
    slack = {
      flatpak = {
        id = "com.slack.Slack";
        overrides.Context.filesystems = [
          "home:ro"
          "xdg-documents:ro"
          "xdg-download"
          "xdg-desktop"
          "xdg-pictures:ro"
          "xdg-videos:ro"
        ];
      };
      bundles = [ ];
    };
    # darwin-only; opt in via my.apps.enabled.
    slack-darwin = {
      contributions.packages = [ pkgs.slack ];
      bundles = [ ];
    };
    starship = {
      contributions.programs.starship.enable = true;
      contributions.xdgConfigFiles."starship.toml" = symlinkConfig "starship.toml";
      bundles = [ "cli" ];
    };
    stripe-cli = {
      contributions.packages = [ pkgs.stripe-cli ];
      bundles = [ "dev" ];
    };
    tealdeer = {
      contributions.programs.tealdeer.enable = true;
      bundles = [ "cli" ];
    };
    terraform = {
      contributions.shellAliases.tf = "terraform";
      bundles = [ "cloud" ];
    };
    trivy = {
      contributions.packages = [ pkgs.trivy ];
      bundles = [
        "security"
        "dev"
      ];
    };
    trufflehog = {
      contributions.packages = [ pkgs.trufflehog ];
      bundles = [
        "security"
        "dev"
      ];
    };
    uv = {
      contributions.packages = [ pkgs.uv ];
      bundles = [
        "cli"
        "dev"
      ];
    };
    unifi-endpoint = {
      requirements = {
        systems = [ "x86_64-linux" ];
        operatingSystems = [
          "arch"
          "fedora"
        ];
        hasDesktop = true;
      };
      contributions.nativePackages = {
        arch.aur = [ "unifi-endpoint" ];
        fedora.dnf = {
          packages = [ "unifi-endpoint" ];
          rpmUrls.unifi-endpoint = "https://fw-update.ui.com/api/v2/firmware-latest/data?filter=eq~~channel~~release&filter=eq~~platform~~linux&filter=eq~~product~~unifi-endpoint-desktop-app-rpm";
        };
      };
      # The app's own autostart runs the GUI directly, bypassing the Arch launcher.
      # Both native packages ship this socket. Leave the unit itself package-owned.
      contributions.xdgConfigFiles."systemd/user/sockets.target.d/unifi-endpoint.conf".text = ''
        [Unit]
        Wants=UniFi-Endpoint-Daemon.socket
      '';
      bundles = [ "security" ];
    };
    unity = {
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.hasDesktop = true;
      flatpak.id = "com.unity.UnityHub";
      bundles = [ "gamedev" ];
    };
    vivaldi = {
      contributions.nativePackages = {
        arch.pacman = [ "vivaldi" ];
        darwin.homebrew.casks = [ "vivaldi" ];
        fedora.dnf = {
          packages = [ "vivaldi-stable" ];
          repositories.vivaldi = {
            baseurl = "https://repo.vivaldi.com/archive/rpm/$basearch";
            gpgkey = "https://repo.vivaldi.com/archive/linux_signing_key.pub";
          };
        };
      };
    };
    vscode = {
      secrets.requires = [
        "vault.models"
        "vault.developer-tools"
      ];
      contributions.desktopEntries = {
        "com.microsoft.VSCode" = ./launchers/com.microsoft.VSCode.desktop;
        "com.microsoft.VSCode.UrlHandler" = ./launchers/com.microsoft.VSCode.UrlHandler.desktop;
      };
      contributions.nativePackages = {
        arch.aur = [ "visual-studio-code-bin" ];
        darwin.homebrew.casks = [ "visual-studio-code" ];
        fedora.dnf = {
          packages = [ "code" ];
          repositories.vscode = {
            baseurl = "https://packages.microsoft.com/yumrepos/vscode";
            gpgkey = "https://packages.microsoft.com/keys/microsoft.asc";
          };
        };
      };
      bundles = [ "dev" ];
    };
    # Linux/Wayland-only; opt in via my.apps.enabled.
    wl-clipboard = {
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      contributions.nativePackages = {
        arch.pacman = [ "wl-clipboard" ];
        fedora.dnf.packages = [ "wl-clipboard" ];
      };
      bundles = [ ];
    };
    yq = {
      contributions.packages = [ pkgs.yq ];
      bundles = [
        "cli"
      ];
    };
    zed = {
      secrets.requires = [
        "vault.models"
        "vault.developer-tools"
      ];
      contributions.desktopEntries."dev.zed.Zed" = ./launchers/dev.zed.Zed.desktop;
      flatpak.id = "dev.zed.Zed";
      bundles = [ "dev" ];
    };
    zoxide = {
      contributions.programs.zoxide.enable = true;
      bundles = [ "cli" ];
    };
  };

  support = {
    gamedev-editor =
      let
        editor = pkgs.writeShellScript "gamedev-nvim" ''
          exec ${pkgs.python3}/bin/python3 ${../../scripts/gamedev-editor.py} "$@"
        '';
        configure = pkgs.writeShellScriptBin "gamedev-configure" ''
          exec ${pkgs.python3}/bin/python3 ${../../scripts/gamedev-configure.py}
        '';
        # Only the Unreal wrapper's PATH sees this `code`; /usr/bin/code stays VS Code.
        unrealCode = pkgs.writeShellScriptBin "code" ''
          exec ${editor} "$@"
        '';
        # Unreal is installed by hand from Epic's Linux zip, not by a package manager.
        unrealEditor = pkgs.writeShellScriptBin "unreal-editor" ''
          export PATH=${unrealCode}/bin:$PATH
          exec "$HOME/.local/share/UnrealEngine/5.8.4/Engine/Binaries/Linux/UnrealEditor" "$@"
        '';
      in
      {
        bundles = [ "gamedev" ];
        requirements.operatingSystems = [
          "arch"
          "fedora"
        ];
        requirements.hasDesktop = true;
        contributions = {
          packages = [
            configure
            unrealEditor
          ];
          homeFiles.".local/share/gamedev/bin/code" = {
            executable = true;
            text = ''
              #!/bin/sh
              exec flatpak-spawn --host ${editor} "$@"
            '';
          };
          homeFiles.".local/share/applications/unreal-editor.desktop".text = ''
            [Desktop Entry]
            Type=Application
            Name=Unreal Editor
            Comment=Unreal Engine 5.8.4 editor
            Exec=${unrealEditor}/bin/unreal-editor %f
            Categories=Development;IDE;
            StartupWMClass=UnrealEditor
          '';
          activation.gamedevEditors = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run ${configure}/bin/gamedev-configure
          '';
        };
      };
    android-udev = {
      requirements.operatingSystems = [ "arch" ];
      contributions.nativePackages.arch.pacman = [ "android-udev" ];
      bundles = [ ];
    };
    dolphin-plugins = {
      bundles = [ "desktop" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "kde" ];
      contributions.nativePackages = {
        arch.pacman = [ "dolphin-plugins" ];
        fedora.dnf.packages = [ "dolphin-plugins" ];
      };
    };
    flatpak-kcm = {
      bundles = [ "desktop" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "kde" ];
      contributions.nativePackages = {
        arch.pacman = [ "flatpak-kcm" ];
        fedora.dnf.packages = [ "flatpak-kcm" ];
      };
    };
    gnome-keyring = {
      bundles = [ "security" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "none" ];
      contributions.nativePackages = {
        arch.pacman = [ "gnome-keyring" ];
        fedora.dnf.packages = [
          "gnome-keyring"
          "gnome-keyring-pam"
        ];
      };
    };
    kde-graphics = {
      bundles = [ "desktop" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "kde" ];
      contributions.nativePackages = {
        arch.pacman = [
          "gwenview"
          "kamera"
        ];
        fedora.dnf.packages = [
          "gwenview"
          "kamera"
        ];
      };
    };
    kde-system-meta = {
      bundles = [ "desktop" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "kde" ];
      contributions.nativePackages = {
        arch.pacman = [ "kde-system-meta" ];
        fedora.dnf.packages = [
          "dolphin"
          "kcron"
          "kde-inotify-survey"
          "kde-partitionmanager"
          "khelpcenter"
          "kio-admin"
          "kjournald"
          "ksystemlog"
        ];
      };
    };
    kio-gdrive = {
      bundles = [ "desktop" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "kde" ];
      contributions.nativePackages = {
        arch.pacman = [ "kio-gdrive" ];
        fedora.dnf.packages = [ "kio-gdrive" ];
      };
    };
    krdc = {
      bundles = [ "desktop" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "kde" ];
      contributions.nativePackages = {
        # Arch makes FreeRDP optional, but it is required for the RDP client.
        arch.pacman = [
          "freerdp"
          "krdc"
        ];
        fedora.dnf.packages = [ "krdc" ];
      };
    };
    krdp = {
      bundles = [ "desktop" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      requirements.desktops = [ "kde" ];
      contributions.nativePackages = {
        arch.pacman = [ "krdp" ];
        fedora.dnf.packages = [ "krdp" ];
      };
    };
    libsecret = {
      bundles = [ "security" ];
      requirements.operatingSystems = [
        "arch"
        "fedora"
      ];
      contributions.nativePackages = {
        arch.pacman = [ "libsecret" ];
        fedora.dnf.packages = [ "libsecret" ];
      };
    };
    nerd-fonts-caskaydia-cove = {
      contributions.packages = [ pkgs.nerd-fonts.caskaydia-cove ];
      bundles = [ "fonts" ];
    };
    nerd-fonts-fira-code = {
      contributions.packages = [ pkgs.nerd-fonts.fira-code ];
      bundles = [ "fonts" ];
    };
    nerd-fonts-jetbrains-mono = {
      contributions.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
      bundles = [ "fonts" ];
    };
    nerd-fonts-symbols-only = {
      contributions.packages = [ pkgs.nerd-fonts.symbols-only ];
      bundles = [ "fonts" ];
    };
  };
}
