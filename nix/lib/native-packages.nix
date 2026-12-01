{ lib }:
let
  inherit (lib) mkOption types;
  names =
    description:
    mkOption {
      type = types.listOf (types.strMatching "[a-zA-Z0-9@_+][a-zA-Z0-9@._+\\-]*");
      default = [ ];
      inherit description;
    };
  mapping =
    options:
    mkOption {
      type = types.nullOr (types.submodule { inherit options; });
      default = null;
    };
  https = types.strMatching "https://[^[:space:]]+";
in
rec {
  packageFields =
    platform:
    {
      arch = {
        pacman = mapping: mapping.pacman;
        aur = mapping: mapping.aur;
      };
      darwin = {
        homebrewFormula = mapping: mapping.homebrew.formulae;
        homebrewCask = mapping: mapping.homebrew.casks;
      };
      fedora.dnf = mapping: mapping.dnf.packages;
    }
    .${platform};

  hasValues =
    value:
    if builtins.isAttrs value then
      lib.any hasValues (lib.attrValues value)
    else
      value != null && value != [ ];

  mappingType = types.submodule {
    options = {
      arch = mapping {
        pacman = names "Exact Arch repository package names.";
        aur = names "Exact AUR package names.";
        aurBuilds = mkOption {
          type = types.attrsOf types.str;
          default = { };
          description = "Custom AUR build executables, keyed by declared AUR package name.";
        };
      };
      darwin = mapping {
        homebrew = {
          formulae = names "Homebrew core formula names.";
          casks = names "Homebrew cask names.";
        };
      };
      fedora = mapping {
        dnf = {
          packages = (names "Exact RPM package names installed with DNF.") // {
            type = types.listOf (types.strMatching "[a-zA-Z0-9_+][a-zA-Z0-9._+\\-]*");
          };
          rpmUrls = mkOption {
            default = { };
            type = types.attrsOf https;
            description = "Direct RPM download URLs, keyed by declared DNF package name.";
          };
          repositories = mkOption {
            default = { };
            description = "Package repositories; signatures stay required.";
            type = types.attrsOf (
              types.submodule {
                options = {
                  baseurl = mkOption { type = https; };
                  gpgkey = mkOption { type = https; };
                  repoGpgCheck = mkOption {
                    type = types.bool;
                    default = false;
                    description = "Verify signed repository metadata in addition to packages.";
                  };
                  bootstrapPackage = mkOption {
                    type = types.nullOr (types.strMatching "[a-zA-Z0-9_+][a-zA-Z0-9._+\\-]*");
                    default = null;
                    description = "Use this repository only while installing this RPM, which supplies its own update repository.";
                  };
                };
              }
            );
          };
        };
      };
    };
  };
}
