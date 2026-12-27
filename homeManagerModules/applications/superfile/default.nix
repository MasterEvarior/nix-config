{
  lib,
  config,
  pkgs,
  ...
}:

{
  options.homeModules.applications.superfile = {
    enable = lib.mkEnableOption "Superfile";
    openWith = lib.mkOption {
      default = [
        {
          extension = "pdf";
          program = lib.getExe pkgs.firefox;
        }
      ];
      example = [
        {
          extension = "pdf";
          program = lib.getExe pkgs.firefox;
        }
      ];
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            extension = lib.mkOption {
              type = lib.types.str;
            };
            program = lib.mkOption {
              type = lib.types.pathInStore;
            };
          };
        }
      );
      description = "https://superfile.dev/configure/superfile-config/#setting";
    };
  };

  config =
    let
      zoxideEnabled = config.homeModules.applications.zoxide.enable;
      cfg = config.homeModules.applications.superfile;
      openWith = builtins.listToAttrs (
        map (e: {
          name = e.extension;
          value = e.program;
        }) cfg.openWith
      );
    in
    lib.mkIf config.homeModules.applications.superfile.enable {

      home.packages = [
        pkgs.bat # used for code highlighting
      ];

      programs.superfile = {
        enable = true;
        firstUseCheck = false;
        settings = {
          theme = "catppuccin-mocha";
          auto_check_update = false;
          default_open_file_preview = true;
          show_image_preview = true;
          default_directory = "~";
          default_sort_type = 2; # Date modified
          sort_order_reversed = false; # Newest first
          code_previewer = "bat";
          zoxide_support = zoxideEnabled;
          open_with = openWith;
        };
      };
    };
}
