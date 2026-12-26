{
  lib,
  config,
  pkgs,
  ...
}:

{
  options.homeModules.dev.git = {
    enable = lib.mkEnableOption "Git";
    userName = lib.mkOption {
      default = "";
      example = "Max";
      type = lib.types.str;
    };
    userEmail = lib.mkOption {
      default = "";
      example = "max@example.com";
      type = lib.types.str;
    };
    rebase = lib.mkOption {
      default = false;
      example = true;
      type = lib.types.bool;
      description = "Wether to rebase on pull";
    };
    disableSafeDirectories = lib.mkOption {
      default = false;
      example = false;
      type = lib.types.bool;
      description = "See https://stackoverflow.com/questions/71849415/i-cannot-add-the-parent-directory-to-safe-directory-in-git";
    };
    defaultBranchName = lib.mkOption {
      default = "main";
      example = "main";
      type = lib.types.str;
      description = "How the default branch should be named when creating a new project";
    };
    delta = lib.mkOption {
      default = true;
      example = true;
      type = lib.types.bool;
      description = "Wether or not to enable a better diff view";
    };
    rerere = lib.mkOption {
      default = false;
      example = true;
      type = lib.types.bool;
      description = "Enable the 'reuse recorded resolution' feature";
    };
  };

  config =
    let
      cfg = config.homeModules.dev.git;
      safeDirs = if cfg.disableSafeDirectories then { safe.directory = "*"; } else { };
      cpbScript = pkgs.writers.writeBash "git-cpb-script" (
        builtins.readFile ./assets/cherry-pick-branch.sh
      );
      extractIssueScript = pkgs.writers.writeBash "git-extract-issue" (
        builtins.readFile ./assets/extract-issue.sh
      );
      caStrip = pkgs.writers.writeBash "git-co-author-strip-script" (
        builtins.readFile ./assets/co-author-strip.sh
      );
      caSelect = pkgs.writers.writeBash "git-co-author-select-script" (
        builtins.readFile ./assets/co-author-select.sh
      );
      caOverride = pkgs.writers.writeBash "git-co-author-overwrite-script" (
        builtins.readFile ./assets/co-author-overwrite.sh
      );
    in
    lib.mkIf cfg.enable {

      home.shellAliases = {
        "g" = lib.getExe config.programs.git.package;
      };

      programs.git = {
        enable = true;
        settings = {
          user = {
            name = cfg.userName;
            email = cfg.userEmail;
          };

          pull = {
            rebase = config.homeModules.dev.git.rebase;
          }
          // safeDirs;

          push.autoSetupRemote = true;
          init.defaultBranch = cfg.defaultBranchName;
          color.ui = true;
          rerere.enabled = cfg.rerere;

          alias = rec {
            clear = "! clear";
            diffn = "diff --name-status";
            unstage = "reset --";
            hardreset = "reset --hard HEAD";
            yeet = hardreset;

            # Stash
            ss = "stash save";
            sl = "stash list";
            sa = "stash apply";
            sd = "stash drop";
            s = "status";
            drop = "stash drop";

            # Switch
            sw = "switch";
            swc = "switch --create";

            # Push & Pull
            pl = "pull";
            plr = "pull --rebase";
            ps = "push";
            psf = "push --force";
            pfush = psf;
            psfwl = "push --force-with-lease";
            please = psfwl;
            a = "add";
            aa = "add --all";

            # Commit
            amend = "commit --amend --no-edit";
            cm = ''!f() { msg=$1; shift; issue=$(${extractIssueScript}); git commit -m "$msg $issue" "$@";}; f'';
            cms = "commit -m";
            uncommit = ''reset --soft "HEAD~1"'';
            wip = ''!git aa && git cms "wip: change me later" --no-verify '';
            unwip = ''!f() { msg=$(git log -1 --pretty=%s); if [ "$msg" = "wip: change me later" ]; then git reset --soft HEAD~1; else echo "The last commit is not a wip commit"; fi; }; f'';

            # Log
            count = ''!echo "Total commits: $(git rev-list --count HEAD)"'';
            recent = "log -3";
            latest = "log -1";
            last = latest;
            graph = "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";

            # Rebase
            rb = "!git fetch origin && git rebase $(git symbolic-ref refs/remotes/origin/HEAD --short)";
            rbb = "!f() { git rebase origin/$1; }; f";
            rbc = "rebase --continue";
            rbs = "rebase --skip";
            rba = "rebase --abort";

            # Cherry Pick
            cherry-pick-branch = "!${cpbScript}";

            # Diff
            d = "diff HEAD";

            # Ignore
            ignore = lib.getExe pkgs.git-ignore;
            ignore-init = "!${lib.getExe pkgs.git-ignore} -u -w direnv intellij+all linux visualstudiocode macos";

            # Co-Authors & author override
            co-authors-strip = "!${caStrip}";
            ca-strip = co-authors-strip;
            co-authors-add = "!${caSelect}";
            ca-add = co-authors-add;
            co-author-override = "!${caOverride}";
            ca-override = co-author-override;
            co-author-list = ''log --grep "co-authored-by" --regexp-ignore-case'';
            ca-list = co-author-list;
          };
          delta = {
            enable = cfg.delta;
            options = {
              navigate = true;
              light = false;
              side-by-side = true;
              syntax-theme = "ansi";
            };
          };
        };
      };
    };
}
