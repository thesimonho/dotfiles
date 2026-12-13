---
agent:
  instruction: Update this README when Nix catalog or host workflows change.
  on-change:
    [
      "nix/lib/**",
      "nix/identities.nix",
      "nix/modules/**",
      "nix/scripts/native-packages.py",
      "nix/scripts/bundle-report*",
      "nix/bootstrap.sh",
      "mise.toml",
      "nix/mise-tasks/**",
    ]
---

# nix config

Cross-platform Home Manager flake. Run `mise tasks` from the repository root or from `nix/` to list the host tasks.

## Layout

```
nix/
  flake.nix                # sharedModules + per-host wiring + cudaCapabilities map
  bootstrap.sh             # 1-click install: prereqs → clone → HM switch → post-setup
  post-setup.sh            # root-owned config and APT fallback
  mise-tasks/              # host task scripts registered by the root mise.toml
  scripts/native-packages.py # Native package reconciliation and ownership receipt
  lib/
    catalog.nix            # typed catalog selection, applicability, and realization
    host-context.nix       # shared host vocabulary for modules and catalogs
    checks.nix             # host evaluations + catalog behavior checks
  hosts/
    desktop.nix            # arch + KDE + CUDA workstation
    laptop.nix             # Fedora-family + KDE laptop
    work-macbook.nix       # aarch64-darwin + metal
  modules/
    system.nix             # my.* identity options surface
    apps/
      default.nix          # catalog engine invocation + Flatpak adapter
      catalog.nix          # bundles, requirements, and contributions
    ai/
      default.nix          # catalog engine invocation
      catalog.nix          # AI packages and module-backed applications
      {claude,llama,shared}.nix
    <tool>.nix             # config for larger tools (git, mise, ssh, …)
    common.nix             # universal HM infrastructure
    onepassword.nix        # native 1Password paths and with-secrets launcher
  identities.nix           # public Git/SSH identity registry
```

## Bootstrap prerequisites

Bootstrap runs as your normal user with sudo available. Linux needs apt-get, dnf, or pacman. It refreshes APT metadata, accepts DNF’s “updates available” result without hiding actual errors, and runs a full `pacman -Syu` on Arch before installing prerequisites. Update failures stop bootstrap. Linux installer prerequisites include curl, CA certificates, tar and xz, plus Fedora’s existing awk/development-tools setup. macOS requires Xcode Command Line Tools to finish installing before bootstrap continues.

Bootstrap reuses an existing Nix install. On Fedora-family Linux with the `nix` and `nix-daemon` RPMs available, it installs them with DNF and starts the daemon. The upstream Linux shell installer is only used when SELinux is inactive. On other SELinux systems, install Nix with a compatible installer before running bootstrap. Bootstrap does not change SELinux mode.

Bootstrap accepts the checkout’s flake settings for its Nix commands, including Home Manager’s child commands. It does not turn on automatic acceptance in the system Nix config. Package and authentication prompts are unchanged.

After Nix setup and repository sync, bootstrap evaluates the requested host and runs its packaged `native-packages check` before Home Manager activation. Existing Homebrew installations are discovered in `/opt/homebrew/bin` or `/usr/local/bin` if needed. Missing Homebrew, an AUR helper, or other backend tools must be installed before retrying; bootstrap does not install new package managers automatically. Native reconciliation uses the packaged command directly, so a fresh shell does not need its newly activated profile on PATH yet.

## Preview bundle contents before switching

From the repository root on the laptop, with Nix and Python 3 available. Mise is not required:

```sh
bash nix/scripts/bundle-report laptop
```

The report groups app and AI catalog entries by enabled bundle and lists explicit host selections separately. It shows excluded and incompatible entries and the direct package targets for the selected ones, including support libraries. No Home Manager activation, installation, or removal is performed.

Native packages are matched by exact package name. Flatpaks are checked separately in the user and default system installations. The current Home Manager profile is checked for references to exact Nix outputs, and store presence alone is not treated as an active installation. The report does not match equivalent apps across package managers or expand transitive dependencies.

Add `--catalog-only` to inspect the target without checking local inventory. `mise run bundle-report laptop` is shorthand for the same report. For a preview of changes to the machine, use `mise run switch laptop --dry-run`.

## Authentication

1Password holds active SSH keys and local API credentials. Git uses the native SSH signer and signs commits and tags automatically. Public identity selection lives in `identities.nix`; private keys and account credentials never enter Nix output.

After installation:

1. Sign in to 1Password and enable its own **start at login** setting.
2. Enable the **SSH agent** and **CLI integration** under Developer settings, and desktop integration in the browser extension. Configure system authentication if desired.
3. On Arch, run `mise run onepassword-check`. It checks native CLI/MCP integration and attempts authentication without printing vault contents. See `scripts/README.md` for package-upgrade troubleshooting.

SSH approvals and CLI approvals are separate. CLI authorization is terminal-session scoped; new sessions and MCP server restarts can prompt again. Vault locking can interrupt both. Already-running processes retain injected credentials until they exit. See the [CLI authorization model](https://www.1password.dev/cli/app-integration-security) and [SSH agent settings](https://www.1password.dev/ssh/agent/security).

Arch SSH authentication, signing and runtime injection have been checked live. Fedora and macOS are configured but runtime-unverified. The diagnostic does not establish offline access, recovery, or unattended approval handling; check those workflows before relying on them.

## Runtime secrets

Catalog entries own `secrets.provides` maps of variable names to `op://` references. Their effective credentials are their own definitions plus providers or `vault.NAME` groups listed in `secrets.requires`. `my.onepassword.vaults` defines the `models` and `developer-tools` access groups; these are separate from actual 1Password vaults. See [AI configuration](../AI/README.md) for lifecycle and nesting behavior.

An absolute `command` on a catalog item generates a wrapper under the executable's normal name. Linux desktop entries and actions use the same application-specific launcher. No shell plugins are loaded. Already inherited values are reused; only missing variables cause a 1Password lookup. Manual commands can prompt separately, while agent children reuse their parent's credentials. Native macOS Dock/Finder launch injection is not implemented.

`with-secrets COMMAND [ARG...]` explicitly supplies the combined configured vaults when needed. Agents should use normal commands. There is no handwritten env file and no Environment-ID argument. For unrelated project Environments, use native `op run --environment ID -- COMMAND` explicitly. Keep credentials out of configuration, logs, and command arguments.

Mise manages runtimes, shims and project `.env` loading. Project mounts and CI credential delivery belong to their respective projects.

## Identity model

Each entry in `identities` in `identities.nix` defines `name`, `email`, `sshPublicKey`, a unique `sshHost` alias, its real `sshProxyHost`/`sshPort`, and `remotePatterns`. Select available entries with the host's `my.identities`. Set `my.git.defaultIdentity` to one of those names for unmatched or new repositories. With no default, Git requires a matching rule or an explicit local identity.

For example, a work identity can use `sshHost = "work-github.com"`, `sshProxyHost = "ssh.github.com"`, and `sshPort = 443`. Its patterns would include `git@work-github.com:*/**` and `ssh://git@work-github.com/**`. A remote such as `git@work-github.com:company/project.git` then selects the work name, email and signing key; SSH connects to GitHub using the work public key. The private key must already be available in the selected agent. Keep personal rules scoped to `github.com`. HTTPS rules can select commit metadata but do not use SSH host aliases or the SSH authentication key.

These rules inspect remote **URLs**, not labels such as `origin` or `upstream`. Git reads every configured remote URL. If one repository matches more than one identity, include order can decide which wins; it does not follow the last fetch or push. Set `git config --local user.name`, `user.email`, and `user.signingKey` explicitly in that repository. Local settings also override the fallback and remote rules. Inspect the result with `git config --show-origin --get-regexp '^user\.'` and inspect SSH routing with `ssh -G work-github.com`.
