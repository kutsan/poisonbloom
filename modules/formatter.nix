{ self, ... }:
{
  perSystem =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      mkOxfmtFormatter = includes: {
        command = lib.getExe pkgs.oxfmt;
        inherit includes;
      };

      formatters = {
        json = mkOxfmtFormatter [ "*.json" ];
        markdown = mkOxfmtFormatter [ "*.md" ];
        nix = {
          command = lib.getExe pkgs.nixfmt;
          includes = [ "*.nix" ];
        };
        toml = {
          command = lib.getExe pkgs.tombi;
          options = [
            "format"
            "--offline"
          ];
          includes = [ "*.toml" ];
        };
        yaml = mkOxfmtFormatter [
          "*.yaml"
          "*.yml"
        ];
      };
    in
    {
      formatter = pkgs.treefmt.withConfig {
        runtimeInputs = [ pkgs.git ];
        settings = {
          tree-root-file = "flake.nix";
          walk = "git";
          on-unmatched = "info";
          excludes = [ "themes/*/dist/**" ];
          formatter = formatters;
        };
      };

      checks = lib.mapAttrs' (
        language: _:
        lib.nameValuePair "${language}-format" (
          (config.formatter.check self).overrideAttrs (previousAttrs: {
            name = "check-${language}-format";
            env = previousAttrs.env // {
              TREEFMT_FORMATTERS = language;
            };
          })
        )
      ) formatters;
    };
}
