---
agent:
  instruction: Preserve host task ordering and dry-run boundaries when editing these tasks.
  on-change: ["nix/mise-tasks/**", "mise.toml"]
---

# Host tasks

Executable mise tasks hold the longer host-management shell workflows. Short commands live in the repository root’s `mise.toml`. Run `mise tasks` from the repository root or from `nix/` to list them. Mise sets the working directory for these tasks to `nix/`.

`switch` previews Home Manager and native packages without activation when `--dry-run` is present. Normal switching generates documentation, activates Home Manager, applies native packages, then cleans generations. Keep that sequence. `clean` retains the macOS Tahoe/MDM garbage-collection workaround and Linux's `--no-gcroots` behavior.

`bundle-report` delegates to `nix/scripts/bundle-report`, which can run without mise. It evaluates the target catalog and reads local package inventories. It does not build or activate the target. Use `--catalog-only` to skip local queries.
