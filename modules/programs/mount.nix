{ inputs, ... }:
{
  flake.modules.homeManager.mount =
    { pkgs, config, ... }:
    {
      imports = with inputs.self.modules.homeManager; [
        sops
      ];

      home.packages = with pkgs; [
        rclone
      ];

      sops.secrets."dropbox/client-id" = { };
      sops.secrets."dropbox/client-secret" = { };
      sops.secrets."dropbox/token" = { };

      # Rendered at runtime by sops-nix.service; rclone reads RCLONE_CONFIG_<REMOTE>_<OPTION>.
      sops.templates."rclone-dropbox.env".content = ''
        RCLONE_CONFIG_DROPBOX_TYPE=dropbox
        RCLONE_CONFIG_DROPBOX_CLIENT_ID=${config.sops.placeholder."dropbox/client-id"}
        RCLONE_CONFIG_DROPBOX_CLIENT_SECRET=${config.sops.placeholder."dropbox/client-secret"}
        RCLONE_CONFIG_DROPBOX_TOKEN='${config.sops.placeholder."dropbox/token"}'
      '';

      systemd.user.services.dropbox-mount = {
        Unit = {
          Description = "Mount Dropbox via rclone";
          After = [ "network-online.target" "sops-nix.service" ];
          Wants = [ "sops-nix.service" ];
        };
        Service = {
          Type = "notify";
          Environment = [ "PATH=/run/wrappers/bin" ];
          EnvironmentFile = config.sops.templates."rclone-dropbox.env".path;
          ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/Dropbox";
          ExecStart = "${pkgs.rclone}/bin/rclone mount dropbox: %h/Dropbox --vfs-cache-mode full";
          ExecStop = "/run/wrappers/bin/fusermount -u %h/Dropbox";
          Restart = "on-failure";
        };
        Install.WantedBy = [ "default.target" ];
      };
      
    };

}
