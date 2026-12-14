{ paletteFile, themeName, ... }:
let
  targetName = baseNameOf ./.;
in
{
  flake.lib.themes.${targetName} = {
    "${themeName}-dark" = ./dist/${themeName}-dark.yazi;
    "${themeName}-light" = ./dist/${themeName}-light.yazi;
  };

  perSystem =
    { pkgs, ... }:
    let
      generatedDist =
        pkgs.runCommand "${themeName}-${targetName}"
          {
            nativeBuildInputs = [
              pkgs.catppuccin-whiskers
              pkgs.tombi
            ];
          }
          ''
            whiskers "${./templates/tmtheme.tera}" --color-overrides "${paletteFile}" --overrides "${paletteFile}"
            whiskers "${./templates/yazi.tera}" --color-overrides "${paletteFile}" --overrides "${paletteFile}"
            tombi format --offline dist/*/flavor.toml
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
