{
  lib,
  paletteFile,
  themeName,
  ...
}:
let
  targetName = baseNameOf ./.;

  flavors = {
    dark = "${lib.toSentenceCase themeName} Dark";
    light = "${lib.toSentenceCase themeName} Light";
  };

  themeJsonFile = ./dist/${themeName}.json;
in
{
  flake.lib.themes.${targetName} = {
    path = themeJsonFile;
    flavors = lib.mapAttrs (
      flavor: flavorName:
      lib.throwIfNot
        (lib.any (
          theme: theme.name == flavorName && theme.appearance == flavor
        ) (lib.importJSON themeJsonFile).themes)
        "lib.themes.${targetName}: flavors.${flavor} is \"${flavorName}\", but there is no theme named \"${flavorName}\" with appearance \"${flavor}\" in dist/${themeName}.json"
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
              pkgs.oxfmt
            ];
          }
          ''
            whiskers "${./templates/zed.tera}" --color-overrides "${paletteFile}" --overrides "${paletteFile}"
            oxfmt --config "${./config/.oxfmtrc.json}" dist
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
