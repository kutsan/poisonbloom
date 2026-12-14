{
  description = "Poisonbloom color theme";

  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    };
  };

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      forAllSystems =
        function:
        lib.genAttrs [
          "aarch64-darwin"
          "aarch64-linux"
          "x86_64-linux"
        ] (system: function nixpkgs.legacyPackages.${system});

      formatters =
        pkgs:
        let
          oxfmt = includes: {
            command = lib.getExe pkgs.oxfmt;
            inherit includes;
          };
        in
        {
          json = oxfmt [
            "*.json"
            "*.jsonc"
          ];
          lua = {
            command = lib.getExe pkgs.stylua;
            includes = [ "*.lua" ];
          };
          markdown = oxfmt [ "*.md" ];
          nix = {
            command = lib.getExe pkgs.nixfmt;
            includes = [ "*.nix" ];
          };
          shell = {
            command = lib.getExe pkgs.shfmt;
            options = [ "--write" ];
            includes = [ "*.sh" ];
          };
          toml = {
            command = lib.getExe pkgs.tombi;
            options = [
              "format"
              "--offline"
            ];
            includes = [ "*.toml" ];
          };
          yaml = oxfmt [
            "*.yaml"
            "*.yml"
          ];
        };
      generate =
        pkgs:
        pkgs.writeShellApplication {
          name = "generate";
          runtimeInputs = [
            pkgs.catppuccin-whiskers
            pkgs.coreutils
            self.formatter.${pkgs.stdenv.hostPlatform.system}
          ];
          inheritPath = false;
          text = builtins.readFile ./generate.sh;
        };
    in
    {
      lib.themes = {
        bat = ./themes/bat;
        delta = ./themes/delta/poisonbloom.gitconfig;
        ghostty = ./themes/ghostty;
        helix = ./themes/helix;
        yazi = {
          poisonbloom-dark = ./themes/yazi/poisonbloom-dark.yazi;
          poisonbloom-light = ./themes/yazi/poisonbloom-light.yazi;
        };
        zed = ./themes/zed/poisonbloom.json;
      };

      packages = forAllSystems (pkgs: {
        nvim = pkgs.vimUtils.buildVimPlugin {
          pname = "poisonbloom-nvim";
          version = self.shortRev or "dirty";
          src = lib.fileset.toSource {
            root = ./themes/nvim;
            fileset = ./themes/nvim/lua;
          };
        };
      });

      apps = forAllSystems (pkgs: {
        generate = {
          type = "app";
          program = lib.getExe (generate pkgs);
          meta.description = "Generate the themes from the templates and the palette";
        };
      });

      formatter = forAllSystems (
        pkgs:
        pkgs.treefmt.withConfig {
          runtimeInputs = [ pkgs.git ];
          settings = {
            tree-root-file = "flake.nix";
            walk = "git";
            on-unmatched = "info";
            formatter = formatters pkgs;
          };
        }
      );

      checks = forAllSystems (
        pkgs:
        let
          inherit (pkgs.stdenv.hostPlatform) system;
        in
        lib.mapAttrs' (
          language: _:
          lib.nameValuePair "${language}-format" (
            (self.formatter.${system}.check self).overrideAttrs (previousAttrs: {
              name = "check-${language}-format";
              env = previousAttrs.env // {
                TREEFMT_FORMATTERS = language;
              };
            })
          )
        ) (formatters pkgs)
        // {
          theme-generation = pkgs.runCommand "check-theme-generation" { } ''
            cp --recursive --no-preserve=mode ${self} source
            (cd source && ${lib.getExe (generate pkgs)})
            diff --recursive ${self} source
            touch "$out"
          '';

          lua-lint = pkgs.runCommand "check-lua-lint" { nativeBuildInputs = [ pkgs.selene ]; } ''
            ${lib.concatMapStrings
              (seleneConfigFile: ''
                (cd -- "${dirOf seleneConfigFile}" && selene .)
              '')
              (lib.filter (file: baseNameOf file == "selene.toml") (lib.filesystem.listFilesRecursive "${self}"))
            }
            touch -- "$out"
          '';

          lua-types =
            pkgs.runCommand "check-lua-types"
              {
                nativeBuildInputs = with pkgs; [
                  lua-language-server
                  writableTmpDirAsHomeHook
                ];
              }
              ''
                ${lib.concatMapStrings
                  (luaLanguageServerConfigFile: ''
                    lua-language-server --check "${dirOf luaLanguageServerConfigFile}"
                  '')
                  (lib.filter (file: baseNameOf file == ".luarc.jsonc") (lib.filesystem.listFilesRecursive "${self}"))
                }
                touch -- "$out"
              '';

          nvim = self.packages.${system}.nvim;
        }
      );
    };
}
