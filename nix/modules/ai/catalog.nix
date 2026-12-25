{
  inputs,
  pkgsUnstable,
  pkgs ? pkgsUnstable,
  os,
  system,
  symlinkConfig,
}:

let
  # https://github.com/numtide/llm-agents.nix
  llmAgents = inputs.llm-agents.packages.${system};
  linuxSystems = [
    "aarch64-linux"
    "x86_64-linux"
  ];
  codexFeatureConfig = pkgs.writeText "codex-features.json" (
    builtins.toJSON {
      enabled = [
        "automation-extensions"
        "computer-use-linux"
        "directory-only-working-tree-watch"
        "filesystem-root-follow-ups"
        "global-dictation"
        "node-repl-reaper"
        "persistent-status-panel"
        "preferred-editor-file-links"
        "project-group-last-updated-sort"
        "project-task-sort"
        "remote-control-ui"
        "remote-mobile-control"
        "tray-usage"
        "wayland-global-shortcuts"
      ];
    }
  );
  codexNativeBuild = pkgs.writeShellScript "codex-desktop-native-build" ''
    export CODEX_LINUX_FEATURES_CONFIG=${codexFeatureConfig}
    exec ${pkgs.python3}/bin/python3 ${./scripts/build-codex-desktop.py} "$@"
  '';
in
{
  bundleNames = [
    "cli"
    "agents"
    "skills"
  ];

  applications = {
    typesafe = {
      secrets.provides.TYPESAFE_API_KEY = "op://Personal/TypeSafe API/api_token";
      bundles = [ "cli" ];
    };
    anthropic = {
      secrets.provides.ANTHROPIC_API_KEY = "op://Personal/Claude API/API Key";
      bundles = [ "cli" ];
    };
    wrangler = {
      command = "${pkgs.wrangler}/bin/wrangler";
      contributions.packages = [ pkgs.wrangler ];
      secrets.provides.CLOUDFLARE_API_TOKEN = "op://Personal/Cloudflare Wrangler CLI/token";
      bundles = [ "cli" ];
    };
    claude-code = {
      command = "${llmAgents.claude-code}/bin/claude";
      secrets.requires = [
        "vault.models"
        "vault.developer-tools"
      ];
      contributions.packages = [ llmAgents.claude-code ];
      bundles = [ "agents" ];
    };
    claude-desktop = {
      secrets.requires = [
        "vault.models"
        "vault.developer-tools"
      ];
      contributions.desktopEntries =
        if os == "darwin" then
          { }
        else
          { "com.anthropic.Claude" = ./launchers/com.anthropic.Claude.desktop; };
      contributions.nativePackages = {
        # Repackages upstream's prebuilt, checksum-pinned release tarball.
        arch.aur = [ "claude-desktop-extra" ];
        darwin.homebrew.casks = [ "claude" ];
        fedora.dnf = {
          packages = [ "claude-desktop-extra" ];
          repositories.claude-desktop = {
            baseurl = "https://patrickjaja.github.io/claude-desktop-extra/rpm/";
            gpgkey = "https://patrickjaja.github.io/claude-desktop-extra/gpg-key.asc";
            repoGpgCheck = true;
          };
        };
      };
      requirements = {
        systems = linuxSystems ++ [ "aarch64-darwin" ];
        operatingSystems = [
          "arch"
          "darwin"
          "fedora"
        ];
        hasDesktop = true;
      };
      bundles = [ "agents" ];
    };
    codex = {
      command = "${llmAgents.codex}/bin/codex";
      secrets.provides.OPENAI_API_KEY = "op://Personal/OpenAI API/API Key";
      secrets.requires = [
        "vault.models"
        "vault.developer-tools"
      ];
      contributions.packages = [ llmAgents.codex ];
      bundles = [ "agents" ];
    };
    chatgpt = {
      secrets.requires = [
        "vault.models"
        "vault.developer-tools"
      ];
      contributions.desktopEntries =
        if os == "fedora" then
          { chatgpt = ./launchers/chatgpt.desktop; }
        else
          { codex-desktop = ./launchers/codex-desktop.desktop; };
      contributions.nativePackages = {
        arch.aur = [ "codex-desktop-git" ];
        arch.aurBuilds.codex-desktop-git = "${codexNativeBuild}";
        darwin.homebrew.casks = [ "chatgpt" ];
        fedora.dnf = {
          packages = [ "chatgpt" ];
          repositories.chatgpt = {
            baseurl = "https://persistent.oaistatic.com/codex-app-prod/linux/rpm/$basearch";
            gpgkey = "https://persistent.oaistatic.com/codex-app-prod/linux/repository-signing-key.gpg";
            repoGpgCheck = true;
            bootstrapPackage = "chatgpt";
          };
        };
      };
      requirements = {
        systems = linuxSystems ++ [ "aarch64-darwin" ];
        operatingSystems = [
          "arch"
          "darwin"
          "fedora"
        ];
        hasDesktop = true;
      };
      bundles = [ "agents" ];
    };
    pi = {
      contributions.packages = [ llmAgents.pi ];
      bundles = [ "agents" ];
    };
    opencode = {
      contributions.packages = [ llmAgents.opencode ];
      bundles = [ "agents" ];
    };
    agent-browser = {
      contributions.packages = [ llmAgents.agent-browser ];
      bundles = [ "skills" ];
    };
    herdr = {
      contributions.packages = [ llmAgents.herdr ];
      contributions.xdgConfigFiles."herdr" = symlinkConfig "herdr";
      bundles = [
        "cli"
        "agents"
      ];
    };
    huggingface-hub = {
      command = "${pkgsUnstable.python3Packages.huggingface-hub}/bin/hf";
      secrets.provides.HF_TOKEN = "op://Personal/Hugging Face CLI/user access token";
      contributions.packages = [ pkgsUnstable.python3Packages.huggingface-hub ];
      bundles = [ "cli" ];
    };
    zoetrope = {
      contributions.packages = [
        (pkgs.rustPlatform.buildRustPackage {
          pname = "zoetrope";
          version = "0.2.0";
          src = inputs.zoetrope-src;
          cargoLock.lockFile = "${inputs.zoetrope-src}/Cargo.lock";
          doCheck = false;
          meta.mainProgram = "zoe";
        })
      ];
      bundles = [ "cli" ];
    };
  };

  support = {
    claude-code-acp = {
      contributions.packages = [ llmAgents.claude-agent-acp ];
      bundles = [ "agents" ];
    };
    codex-acp = {
      contributions.packages = [ llmAgents.codex-acp ];
      bundles = [ "agents" ];
    };
  };
}
