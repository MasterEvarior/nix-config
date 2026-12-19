{ lib, config, ... }:

{
  options.modules.settings.mdns = {
    enable = lib.mkEnableOption "mDNS resolution with avahi";
  };

  config = lib.mkIf config.modules.settings.mdns.enable {
    services.avahi = {
      nssmdns4 = true;
      enable = true;
      settings.publish = {
        disable-publishing = false;
        publish-addresses = true;
        publish-workstation = true;
      };
    };
  };
}
