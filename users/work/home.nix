{ pkgs, ... }:

{
  imports = [ ./../../homeManagerModules ];

  home.username = "work";
  home.homeDirectory = "/home/work";

  home.packages = with pkgs; [
    # Secret Management
    libfido2 # Security Token

    # Programming
    yamllint
    mdl
    azure-cli

    # Office
    thunderbird
    nextcloud-client

    # RDP Client
    remmina

    # VPN
    openvpn

    # Media
    vlc
  ];

  homeModules = {
    projects = {
      bfh.enable = true;
      bfh.kube.useMultipleContexts = true;
    };

    applications = {
      bruno.enable = true;
      claude.enable = true;
      aoe.enable = true;
      codegrab.enable = true;
      opencode.enable = true;
      mdbook.enable = true;
      deja-dup.enable = true;
      meld.enable = true;
      github-cli.enable = true;
      gitlab-cli.enable = true;
      "1password" = {
        enable = true;
        ssh = {
          configureSSH = true;
          additionalPublicKeys = [
            {
              host = "webtransfer.ch";
              file = ./assets/ssh/webtransfer.pub;
              identitiesOnly = true;
              item = "bfpgvfdyd2m376cngwdq72ztbm";
            }
            {
              host = "sl3255.web.hostpoint.ch";
              file = ./assets/ssh/webtransfer.pub;
              identitiesOnly = true;
              item = "bfpgvfdyd2m376cngwdq72ztbm";
            }
            {
              host = "gitlab.puzzle.ch";
              file = ./assets/ssh/gitlab_puzzle.pub;
              identitiesOnly = true;
              item = "giivzxyjovezwdw3i4fjxmusem";
            }
            {
              host = "code.ssb.ch";
              file = ./assets/ssh/sbb.pub;
              identitiesOnly = true;
              item = "uumliex34eovubzqrhst2v7o4m";
            }
          ];
        };
      };
      watson.enable = true;
    };
    dev = {
      git = {
        enable = true;
        userName = "Giannin";
        userEmail = "puzzle@giannin.ch";
        rebase = true;
      };
      php.enable = true;
      terraform.enable = true;
      kubernetes = {
        enable = true;
        openshift.enable = true;
      };
      js = {
        enable = true;
        angular.enable = true;
      };
    };
  };

  home.stateVersion = "23.11";
  programs.home-manager.enable = true;
}
