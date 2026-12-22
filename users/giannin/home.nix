{
  pkgs,
  osConfig,
  config,
  ...
}:

let
  username = "giannin";
in
{
  imports = [ ./../../homeManagerModules ];

  home.username = username;
  home.homeDirectory = "/home/${username}";

  home.packages = with pkgs; [
    # Media
    vlc
    asciinema
    asciinema-agg

    # Social Media
    fluffychat
  ];

  programs.mcp.servers = {
    balsamiq = {
      url = "https://bais.balsamiq.com/mcp";
    };
    gitlab = {
      url = "https://gitlab.fhnw.ch/api/v4/mcp";
    };
  };

  homeModules = {
    sops = {
      enable = true;
      secretsToLoad = {
        "b2_backup/passphrase" = { };
        "b2_backup/application_key/id" = { };
        "b2_backup/application_key/key" = { };
      };
    };

    applications = {
      onedrive.enable = true;
      claude.enable = true;
      cypress.enable = false;
      aoe.enable = true;
      codegrab.enable = true;
      zotero.enable = true;
      harper.enable = true;
      meld.enable = true;
      github-cli.enable = true;
      gitlab-cli.enable = true;
      "1password" = {
        enable = true;
        ssh = {
          configureSSH = true;
          additionalPublicKeys = [
            {
              host = "192.168.68.66";
              file = ./assets/ssh/homelab_1.pub;
              item = "dm3mpbcmvlvm2r4jk24hqk4nwu";
            }
            {
              host = "192.168.68.65";
              file = ./assets/ssh/adguard_1.pub;
              item = "4pv5pg26ko2jto4ubn7camwlxy";
            }
            {
              host = "gitlab.fhnw.ch";
              file = ./assets/ssh/gitlab_fhnw.pub;
              item = "agmon3yb67li4bzcpnu7k6rhga";
            }
          ];
        };
      };
      b2-backup = {
        enable = true;
        name = "${osConfig.networking.hostName}-${username}";
        encryptionPasswordEval = "${pkgs.bat}/bin/bat -pp ${
          config.sops.secrets."b2_backup/passphrase".path
        }";
        b2AuthenticationEval = "$(${pkgs.bat}/bin/bat -pp ${
          config.sops.secrets."b2_backup/application_key/id".path
        }) $(${pkgs.bat}/bin/bat -pp ${config.sops.secrets."b2_backup/application_key/key".path})";
        directoriesToBackup = [
          /home/giannin/Downloads
          /home/giannin/Pictures
          /home/giannin/Templates
          /home/giannin/Desktop
          /home/giannin/Videos
          /home/giannin/Music
          /home/giannin/Documents
        ];
        directoriesToExclude = [
          /home/giannin/Documents/Github
          /home/giannin/Documents/GitHub
          /home/giannin/Documents/OneDrive
        ];
      };
      watson.enable = true;
    };

    dev = {
      just.enable = true;
      kubernetes = {
        enable = true;
        minikube.enable = false;
        flux.enable = false;
      };
      js = {
        enable = true;
        typescript.enable = true;
        angular.enable = true;
      };
      golang = {
        enable = true;
        setupVisualStudioCode = true;
      };
      python = {
        enable = true;
        setupVisualStudioCode = true;
      };
      git = {
        enable = true;
        userName = "Giannin";
        userEmail = "contact@giannin.ch";
      };
    };
  };

  home.stateVersion = "23.11";
  programs.home-manager.enable = true;
}
