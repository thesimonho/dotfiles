"""Render an evaluated bundle report using read-only local inventory queries."""

import argparse
import getpass
import json
import os
from pathlib import Path
import platform
import subprocess
import sys


def query(*args):
    try:
        result = subprocess.run(args, capture_output=True, text=True, check=True)
    except (OSError, subprocess.CalledProcessError):
        print(f"Inventory unavailable: {args[0]} {' '.join(args[1:])}", file=sys.stderr)
        return None
    return set(result.stdout.splitlines())


def local_platform_matches(report):
    arch = {"arm64": "aarch64"}.get(platform.machine(), platform.machine())
    if report["system"] != f"{arch}-{sys.platform}":
        return False
    if sys.platform == "darwin":
        return report["platform"] == "darwin"
    try:
        release = platform.freedesktop_os_release()
    except OSError:
        return False
    return report["platform"] in {release.get("ID"), *release.get("ID_LIKE", "").split()}


def native_inventory(backend):
    if backend == "fedora":
        return {"dnf": query("rpm", "-qa", "--qf", "%{NAME}\n")}
    if backend == "arch":
        names = query("pacman", "-Qq")
        return {"pacman": names, "aur": names}
    return {
        "homebrewFormula": query("brew", "list", "--formula", "-1"),
        "homebrewCask": query("brew", "list", "--cask", "-1"),
    }


def home_references():
    state = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
    profiles = (state / "nix/profiles", Path("/nix/var/nix/profiles/per-user") / getpass.getuser())
    for directory in profiles:
        home_path = directory / "home-manager/home-path"
        if home_path.exists():
            return query("nix-store", "--query", "--references", str(home_path))
    return set()


def flatpak_inventory(scope):
    rows = query("flatpak", f"--{scope}", "list", "--app", "--columns=application,origin")
    return None if rows is None else {tuple(row.split("\t")) for row in rows}


def render(report, check):
    native = native_inventory(report["platform"]) if check else {}
    has_flatpaks = any(
        entry.get("flatpak")
        for domain in report["domains"].values()
        for entry in domain["entries"].values()
    )
    flatpaks = {
        scope: flatpak_inventory(scope) for scope in ("user", "system")
    } if check and has_flatpaks else {}
    references = home_references() if check else None

    def show_entry(name, entry):
        status = entry["status"]
        if status != "selected":
            reason = "; ".join(entry["reasons"])
            print(f"  {name} [{status}]" + (f" — {reason}" if reason else ""))
            return

        targets = []
        for backend, packages in sorted(entry["native"].items()):
            inventory = native.get(backend)
            for package in packages:
                state = "not checked" if inventory is None else (
                    "installed" if package in inventory else "not installed"
                )
                targets.append(f"{backend}: {package} [{state}]")

        if flatpak := entry["flatpak"]:
            app_id, origin = flatpak["id"], flatpak["origin"]
            if check:
                matches = []
                for scope, inventory in flatpaks.items():
                    if inventory is None:
                        matches.append(f"{scope}: not checked")
                        continue
                    origins = sorted(
                        row[1] for row in inventory if len(row) == 2 and row[0] == app_id
                    )
                    if origin in origins:
                        matches.append(f"{scope}: installed")
                    elif origins:
                        matches.append(f"{scope}: installed from {', '.join(origins)}")
                    else:
                        matches.append(f"{scope}: not installed")
                state = ", ".join(matches)
            else:
                state = "not checked"
            targets.append(f"Flatpak: {app_id} ({origin}) [{state}]")

        for package in entry["nix"]:
            path = package["path"]
            if not check:
                state = "not checked"
            elif references is not None and path in references:
                state = "referenced by current Home Manager profile"
            elif Path(path).exists():
                state = "in store; active install not confirmed"
            else:
                state = "exact output not in store"
            targets.append(f"Nix: {package['name']} [{state}]")

        print(f"  {name}")
        for target in targets or ["configuration only"]:
            print(f"    {target}")

    print(f"Bundle report for {report['host']} ({report['platform']}, {report['system']})")
    if not check:
        print("Local inventory not checked.")
    for domain_name, domain in sorted(report["domains"].items()):
        entries = sorted(domain["entries"].items())
        groups = [
            (f"{domain_name}/{bundle}", [(n, e) for n, e in entries if bundle in e["bundles"]])
            for bundle in domain["bundles"]
        ]
        explicit = [(n, e) for n, e in entries if e["explicit"]]
        if explicit:
            groups.append((f"{domain_name}/explicit", explicit))
        for heading, members in groups:
            print(f"\n{heading}")
            for name, entry in members:
                show_entry(name, entry)
            if not members:
                print("  (no entries)")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--catalog-only", action="store_true")
    args = parser.parse_args()
    report = json.load(sys.stdin)
    check = not args.catalog_only and local_platform_matches(report)
    if not args.catalog_only and not check:
        print("Local platform differs from the target; showing catalog only.", file=sys.stderr)
    render(report, check)
