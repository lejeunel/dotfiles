{inputs, ...}:{
  flake.modules.homeManager.git =
    { pkgs, config, ... }:
    {
      home.packages = with pkgs; [
        lazygit
      ];
 
      imports = with inputs.self.modules.homeManager; [
	sops
      ];

      sops.secrets.github-pat = { };
      sops.templates."git-credentials".content = ''
        https://${config.sops.placeholder.github-pat}@github.com
      '';

      programs.git = {
        enable = true;
        settings = {
          user = {
            name = "lejeunel";
            email = "me@lejeunel.org";
          };
          aliases = {
            co = "checkout";
            br = "branch";
            ci = "commit";
            st = "status";
            unstage = "reset HEAD --";
            last = "log -1 HEAD";
          };
          credential.helper = "store --file ${config.sops.templates."git-credentials".path}";
          init.defaultBranch = "main";
          pull.rebase = false;
        };
      };
    };

}
