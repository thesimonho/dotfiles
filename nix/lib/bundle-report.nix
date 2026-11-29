{
  lib,
  host,
  config,
  pkgs,
}:
let
  catalogLib = import ./catalog.nix { inherit lib; };
  nativeLib = import ./native-packages.nix { inherit lib; };
  hostContext = (import ./host-context.nix).fromConfig { inherit config pkgs; };
  inherit (config.my.nativePackages) platform;

  describeDomain =
    cfg:
    let
      inherit (cfg)
        bundles
        enabled
        disabled
        catalog
        ;
      selection = catalogLib.resolveCatalog {
        inherit
          bundles
          enabled
          disabled
          catalog
          hostContext
          ;
      };
    in
    {
      inherit bundles;
      entries = lib.genAttrs selection.enabledNames (
        name:
        let
          entry = catalog.${name};
          inherit (entry) contributions;
          applicable = selection.applicableEntries ? ${name};
          native = contributions.nativePackages.${platform};
          flatpak = entry.flatpak or null;
          programPackages = lib.mapAttrsToList (
            program: settings:
            if (settings.enable or false) && (config.programs.${program}.enable or false) then
              config.programs.${program}.package or null
            else
              null
          ) contributions.programs;
        in
        {
          bundles = lib.intersectLists bundles entry.bundles;
          explicit = lib.elem name enabled;
          status =
            if lib.elem name disabled then
              "excluded"
            else if applicable then
              "selected"
            else
              "not applicable";
          reasons = selection.rejectedEntries.${name}.reasons or [ ];
        }
        // lib.optionalAttrs applicable {
          native = lib.optionalAttrs (native != null) (
            lib.mapAttrs (_: field: field native) (nativeLib.packageFields platform)
          );
          flatpak =
            if flatpak == null || !config.services.flatpak.enable then
              null
            else
              {
                inherit (flatpak) id;
                origin = if flatpak.remote == null then "flathub" else flatpak.remote.name;
              };
          nix = map (package: {
            name = package.name;
            path = builtins.unsafeDiscardStringContext package.outPath;
          }) (lib.unique (contributions.packages ++ lib.filter lib.isDerivation programPackages));
        }
      );
    };
in
{
  inherit host platform;
  inherit (hostContext) system;
  domains = {
    apps = describeDomain config.my.apps;
    ai = describeDomain config.my.ai;
  };
}
