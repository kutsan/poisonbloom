{
  config,
  flake-parts-lib,
  lib,
  ...
}:
{
  options.flake = flake-parts-lib.mkSubmoduleOptions {
    lib.themes = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.raw;
      default = { };
    };
  };

  config.perSystem =
    { pkgs, ... }:
    {
      checks.theme-names = builtins.deepSeq config.flake.lib.themes pkgs.emptyFile;
    };
}
