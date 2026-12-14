{
  lib,
  paletteFile,
  themeName,
  ...
}:
let
  targetName = baseNameOf ./.;

  flavors = {
    dark = "${themeName}-dark";
    light = "${themeName}-light";
  };

  gitconfigFile = ./dist/${themeName}.gitconfig;
in
{
  flake.lib.themes.${targetName} = {
    path = gitconfigFile;
    flavors = lib.mapAttrs (
      flavor: flavorName:
      lib.throwIfNot (lib.hasInfix "[delta \"${flavorName}\"]" (builtins.readFile gitconfigFile))
        "lib.themes.${targetName}: flavors.${flavor} is \"${flavorName}\", but there is no [delta \"${flavorName}\"] section in dist/${themeName}.gitconfig"
        flavorName
    ) flavors;
  };

  perSystem =
    { pkgs, ... }:
    let
      generatedDist =
        pkgs.runCommand "${themeName}-${targetName}"
          {
            nativeBuildInputs = [
              pkgs.catppuccin-whiskers
            ];
          }
          ''
            whiskers "${./templates/delta.tera}" --color-overrides "${paletteFile}" --overrides "${paletteFile}"
            cp --recursive -- dist "$out"
          '';
    in
    {
      checks."${targetName}-generation" = pkgs.runCommand "check-${targetName}-generation" { } ''
        diff --recursive -- "${./dist}" "${generatedDist}"
        touch -- "$out"
      '';

      apps."generate-${targetName}" = {
        meta.description = "Generate the ${targetName} theme";
        program = pkgs.writeShellApplication {
          name = "generate-${targetName}";
          runtimeInputs = [
            pkgs.git
            pkgs.rsync
          ];
          inheritPath = false;
          text = ''
            cd -- "$(git rev-parse --show-toplevel)/themes/${targetName}"

            rsync \
              --recursive \
              --delete \
              --checksum \
              --perms \
              --chmod=u=rwX,go=rX \
              -- "${generatedDist}/" dist
          '';
        };
      };
    };
}
