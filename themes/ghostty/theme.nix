{
  lib,
  paletteFile,
  themeName,
  ...
}:
let
  targetName = baseNameOf ./.;

  flavors = {
    dark = "${lib.toSentenceCase themeName} Dark.conf";
    light = "${lib.toSentenceCase themeName} Light.conf";
  };
in
{
  flake.lib.themes.${targetName} = {
    path = ./dist;
    flavors = lib.mapAttrs (
      flavor: flavorName:
      lib.throwIfNot (builtins.pathExists ./dist/${flavorName})
        "lib.themes.${targetName}: flavors.${flavor} is \"${flavorName}\", but there is no dist/${flavorName}"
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
            whiskers "${./templates/ghostty.tera}" --color-overrides "${paletteFile}" --overrides "${paletteFile}"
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
