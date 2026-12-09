{
  config,
  lib,
  pkgs,
  ...
}:

let
  linuxDesktop = pkgs.stdenv.isLinux && config.my.hasDesktop;
  plainNvim = "${pkgs.neovim}/bin/nvim";
  dotfiles = config.my.dotfilesPath;
in
{
  home.packages = [
    pkgs.ninja
    pkgs.lua54Packages.luarocks
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    NVIM_LOG_FILE = "${config.xdg.stateHome}/nvim/nvim.log";
  };

  home.file.".local/bin/nvim-desktop" = lib.mkIf linuxDesktop {
    source = plainNvim;
  };

  xdg.dataFile."applications/nvim.desktop" = lib.mkIf linuxDesktop {
    source = pkgs.substitute {
      src = "${pkgs.neovim}/share/applications/nvim.desktop";
      substitutions = [
        "--replace-fail"
        "Name=Neovim wrapper"
        "Name=Neovim"
        "--replace-fail"
        "Exec=nvim %F"
        "Exec=${plainNvim} %F"
        "--replace-fail"
        "TryExec=nvim"
        "TryExec=${plainNvim}"
      ];
    };
  };

  xdg.configFile."nvim" = {
    source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/nvim";
    force = true;
  };
}
