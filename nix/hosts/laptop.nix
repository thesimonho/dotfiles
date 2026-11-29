{ config, ... }:

{
  my = {
    os = "fedora";
    desktop = "kde";
    gpu.backend = "none";
    identities = [
      "personal"
    ];
    git.defaultIdentity = "personal";
    browser.executable = "google-chrome-stable";
    mise.trustedPaths = [ "~/Projects" ];

    apps = {
      bundles = [
        "cli"
        "desktop"
        "security"
        "fonts"
        "communication"
        "dev"
        "gamedev"
      ];
      enabled = [
        "google-chrome"
        "onlyoffice"
        "wl-clipboard"
      ];
      disabled = [ "discord" ];
    };
    ai = {
      bundles = [
        "agents"
        "cli"
        "skills"
      ];
      clients = {
        claude = {
          kind = "claude";
          configDir = ".claude";
        };
        codex = {
          kind = "codex";
          configDir = ".codex";
        };
        pi = {
          kind = "pi";
          configDir = ".pi";
        };
      };
    };
  };

  home = {
    username = "simon";
    homeDirectory = "/home/simon";
    sessionVariables = {
      ANDROID_HOME = "${config.home.homeDirectory}/Android/Sdk";
    };
  };
}
