{
  paletteFile,
  self,
  themeName,
  ...
}:
let
  targetName = baseNameOf ./.;
in
{
  perSystem =
    {
      config,
      pkgs,
      ...
    }:
    let
      generatedDist =
        pkgs.runCommand "${themeName}-${targetName}"
          {
            nativeBuildInputs = [
              pkgs.catppuccin-whiskers
              pkgs.stylua
            ];
          }
          ''
            whiskers "${./templates/nvim.tera}" --color-overrides "${paletteFile}" --overrides "${paletteFile}"
            stylua --config-path "${./config/stylua.toml}" dist
            cp --recursive -- dist "$out"
          '';
    in
    {
      packages.${targetName} = pkgs.vimUtils.buildVimPlugin {
        pname = "${themeName}.${targetName}";
        version = self.shortRev or "dirty";
        src = ./dist;
      };

      checks = {
        "${targetName}-generation" = pkgs.runCommand "check-${targetName}-generation" { } ''
          diff --recursive -- "${./dist}" "${generatedDist}"
          touch -- "$out"
        '';

        "${targetName}-lua-lint" =
          pkgs.runCommand "check-${targetName}-lua-lint" { nativeBuildInputs = [ pkgs.selene ]; }
            ''
              cd -- "${./dist}"
              selene --config "${./config/selene.toml}" .
              touch -- "$out"
            '';

        "${targetName}-lua-types" =
          pkgs.runCommand "check-${targetName}-lua-types"
            {
              nativeBuildInputs = [
                pkgs.lua-language-server
                pkgs.writableTmpDirAsHomeHook
              ];
            }
            ''
              lua-language-server --check "${./dist}" --configpath "${./config/.luarc.json}"
              touch -- "$out"
            '';

        "${targetName}-plugin" = config.packages.${targetName};
      };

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
