---
agent:
  instruction: Keep app selection and game editor bridge contracts current.
  on-change: ["nix/modules/apps/**", "nix/scripts/gamedev-*.py"]
---

# Applications

`catalog.nix` declares selectable applications and supporting integrations. `default.nix` resolves host selection and adapts Flatpak declarations. Keep application-specific behavior out of that shared adapter.

On Arch, the desktop bundle installs `artcraft-launcher-bin` through the native-package reconciler. Update it through the normal AUR workflow; use the launcher to install and update individual Craft apps with their native packages. Version `0.20.7-2` and later includes `craft-ai-mcp`; no local override is applied. AppImages are detected before native packages, so remove old copies when changing installation format.

On Fedora, the desktop bundle installs ArtCraft Launcher and Ghostty through DNF. ArtCraft uses the [official signed RPM repository](https://getartcraft.com/rpm/artcraft.repo), so normal DNF upgrades update the launcher without a catalog pin. Ghostty uses the [signed Ghostty COPR](https://ghostty.org/docs/install/binary#fedora).

UniFi Endpoint is opt-in on x86-64 Arch and Fedora desktops and selected on the Fedora laptop. Arch uses the AUR. Fedora uses DNF with the official current-release RPM URL, so there is no filename or version pin to maintain. The RPM does not register a repository. To update it explicitly on the laptop, run `native-packages upgrade-rpm --host laptop --package unifi-endpoint`.

When UniFi Endpoint is selected on Arch or Fedora, Home Manager adds the package's user socket to `sockets.target`. This makes the socket available at login and starts the daemon only when the app connects. The native package owns both units, and the app still controls whether its GUI opens at login. After applying the configuration and installing the package, sign out and back in to check that the socket is listening and that the app no longer warns about the background service.

Fedora KDE uses Discover with PackageKit and Flatpak support in place of Shelly. It installs `flatpak-kcm` directly and declares individual RPMs for the KDE system tools because Fedora installations may ship different defaults. The KDE graphics selection installs only Gwenview and Kamera on Arch and Fedora, without the graphics metapackage.

On Arch and Fedora KDE, the `desktop` bundle installs the KRDC client and KRDP server. On Arch it also installs FreeRDP so KRDC supports RDP even if the server is excluded. The catalog neither enables the server nor opens firewall ports. Enable it on the target machine in Plasma System Settings under **Security & Privacy → Remote Desktop**. For a machine running NetworkManager and firewalld, see [the opt-in local RDP setup script](../../scripts/README.md).

On Fedora, opt in to `android-tools` for ADB and Fastboot. Fedora 45 supplies Android USB access rules through `systemd-udev`. The separate `android-udev` catalog entry is Arch-only.

The `security` bundle selects native 1Password on graphical x86-64 Arch and Fedora hosts and on macOS. Fedora uses 1Password's signed RPM repository for the app and CLI. Its desktop RPM is not available for ARM; see [1Password's Linux installation options](https://support.1password.com/install-linux/) for a manual ARM installation. `nix/modules/onepassword.nix` owns platform paths and the `with-secrets` launcher; startup belongs to the app's own setting. See [authentication setup](../../README.md#authentication).

The inline `support.gamedev-editor` entry in `catalog.nix` contributes the game editor integration on Arch and Fedora through the `gamedev` bundle. It installs an executable Flatpak bridge named `code`, a host Ghostty/Neovim launcher, and `gamedev-configure`. Host Neovim comes from the common Neovim module and Ghostty comes from the desktop bundle.

Unreal Engine is installed by hand from Epic's Linux zip at `~/.local/share/UnrealEngine/5.9.0` (with the Fab plugin unzipped into the same root); no package manager owns it. The same entry adds an `unreal-editor` wrapper and its desktop launcher. The wrapper prepends a store-only `code` shim to Unreal's PATH. Unreal's default Linux accessor (Visual Studio Code) runs `type -p code`, so it reaches Neovim, while the real `/usr/bin/code` stays VS Code everywhere else. Starting `UnrealEditor` directly bypasses the bridge. Update the version path in the wrapper and launcher after an engine upgrade.

`nix/scripts/gamedev-editor.py` accepts explicit Godot arguments and Unity's VS Code-style project plus `-g file:line:column`. Unreal passes a `.code-workspace` file first; the script uses its directory as the project and keeps the `-g` target. It passes argument arrays without a shell, converts zero-based Godot positions, and opens an independent terminal window. Position the cursor on `VimEnter`: Neovim 0.12's separate UI/server startup does not preserve the earlier `+call cursor` approach.

`nix/scripts/gamedev-configure.py` merges only selected external-editor and Blender-path preferences. Godot uses versioned text resources; Unity uses base64 string values in the Flatpak's `data/unity3d/prefs`. Keep both files writable. Close editors before activation. Invalid existing preference files must fail rather than silently replace user settings. A new Godot profile needs one launch before `gamedev-configure` can find its settings file.

See `nix/README.md` for setup and runtime acceptance. Validate actual editor Open Script actions and Neovim file/cursor results; a successful launcher exit alone does not prove the integration works. Do not add or run unit tests.

## Secret-enabled desktop launchers

Catalog entries can declare `secrets.provides` and `secrets.requires` and map installed desktop IDs to checked-in `launchers/*.desktop` paths through `contributions.desktopEntries`. The shared catalog adapter wraps main and action commands through the configured `with-secrets` helper on Linux. The adapter preserves file contents except for wrapping each `Exec=` line, including desktop actions. Home Manager installs overrides in the user XDG applications directory with the same IDs, preserving normal menu and pin names. Preserve file/URL field codes, MIME types, startup class, and relevant actions when editing an entry. CLI entries declare an absolute `command`; the shared adapter generates normal-name wrappers. See `AI/README.md` for the provider/group contract. macOS native launch wrapping is not implemented.

Neovim is a CLI-bundle catalog editor that requires both secret vault groups. Its normal `nvim` command injects credentials once for its floating terminals and agent children. `modules/nvim.nix` retains editor configuration and supporting tools.
