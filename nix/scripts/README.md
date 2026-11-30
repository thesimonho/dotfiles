---
agent:
  instruction: Keep script entry points and credential handling constraints current.
  on-change: "nix/scripts/**"
---

# Nix runtime scripts

Most runtime scripts are packaged by Home Manager. Run the packaged commands so their declared tools and configuration are available. `bundle-report` runs before activation and does not need mise. It evaluates the target catalog and pipes it to `bundle-report.py`, which compares exact package identities with local inventories.

On a Linux machine that should accept RDP, use `nmcli connection show` to find its saved local network profile. From the repository root, run `bash nix/scripts/rdp-allow-lan "Profile name" 192.168.1.0/24` with your actual subnet. The script uses sudo to add TCP 3389 access from that subnet and moves only the named profile to firewalld's `home` zone. It refuses to use `home` if it is the default zone or another saved profile already uses it. Keep that zone reserved for this network. The script does not change `public`, remove old rules, enable KRDP, or run during a normal switch. Check the active zone and connect from a device on the local subnet to verify.

`onepassword-check.sh`, run through `mise run onepassword-check` from `nix/`, checks the Arch CLI path, package permissions, Environment support and desktop authentication without printing vault contents. It rejects service-account, Connect and session-token overrides. Command success does not prove prompt usability, SSH signing or offline access.

When present, the native MCP helper also needs its `onepassword-mcp` group, setgid bit and PATH alias. AUR packaging has omitted this vendor setup, and upgrades can undo a local repair. The diagnostic detects missing integration; the vendor setup is `/opt/1Password/after-install.sh`.

`native-packages.py` reconciles native application packages; see [ownership and recovery](../README.md#native-packages). The game editor scripts connect project setup and file opening to the configured editor. `write-skills-readme.sh` generates the installed skill index.

Credential delivery uses `with-secrets` from `nix/modules/onepassword.nix`. Keep private values out of arguments, logs, persistent staging files and exception messages.

`with-secrets.py` executes generated catalog launchers: reuse inherited nonempty variables, supply only missing references to native `op run`, and preserve interactive terminal handling. Reference JSON files are Nix-generated metadata, never decrypted values.
