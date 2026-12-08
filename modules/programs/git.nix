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
      home.activation.gitCredentials = ''
          cat > ${config.home.homeDirectory}/.git-credentials <<EOF
        https://$(cat ${config.sops.secrets.github-pat.path})@github.com
        EOF
          chmod 600 ${config.home.homeDirectory}/.git-credentials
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
          credential.helper = "store";
          init.defaultBranch = "main";
          pull.rebase = false;
        };
      };
    };

}
