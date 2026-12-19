{
  lib,
  config,
  ...
}:

{
  options.modules.settings.unfree = {
    enable = lib.mkEnableOption "Unfree packages";
  };

  config = lib.mkIf config.modules.settings.unfree.enable {
    nixpkgs.config.allowUnfree = true;
    nixpkgs.config.permittedInsecurePackages = [
      "firefox-esr-140-bin-unwrapped-140.17.0esr" # bundled runtime for zotero, EOL 2026-10-13
    ];
  };
}
