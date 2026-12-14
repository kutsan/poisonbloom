{
  perSystem =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      apps.generate = {
        meta.description = "Generate every theme";
        program = pkgs.writeShellApplication {
          name = "generate";
          inheritPath = false;
          text = lib.concatMapAttrsStringSep "\n" (_: app: ''"${app.program}"'') (
            lib.filterAttrs (appName: _: lib.hasPrefix "generate-" appName) config.apps
          );
        };
      };
    };
}
