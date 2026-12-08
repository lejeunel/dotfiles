let
  name = "Laurent Lejeune";
  maildir = ".mail";
in
{inputs, ...}:{

  flake.modules.homeManager.email =
    {
      pkgs,
      config,
      ...
    }:
    {

      imports = with inputs.self.modules.homeManager; [
	sops
      ];
      
      sops.secrets."email/gandi" = { };
      sops.secrets."email/gmail" = { };
      accounts.email = {
        maildirBasePath = "${maildir}";
        accounts = {
          Gmail = {
            address = "olol85@gmail.com";
            userName = "olol85@gmail.com";
            flavor = "gmail.com";
            passwordCommand = "cat ${config.sops.secrets."email/gmail".path}";
            primary = true;
            mbsync = {
              enable = true;
              create = "both";
              expunge = "both";
              patterns = [
                "INBOX"
                "Sent"
                "Drafts"
                "Trash"
                "Junk"
                "Unwanted"
                "Spam"
              ];
            };
            realName = "${name}";
            msmtp.enable = true;
            notmuch.enable = true;
          };
          Gandi = {
            address = "me@lejeunel.org";
            userName = "me@lejeunel.org";
            flavor = "plain";
            passwordCommand = "cat ${config.sops.secrets."email/gandi".path}";
            mbsync = {
              enable = true;
              create = "both";
              expunge = "both";
              patterns = [ "*" ];
            };
            imap = {
              host = "mail.gandi.net";
              port = 993;
              tls.enable = true;
            };
            realName = "${name}";
            msmtp.enable = true;
            smtp = {
              host = "mail.gandi.net";
              port = 587;
              tls.useStartTls = true;
            };
            notmuch.enable = true;
          };
        };
      };
      programs.afew = {
        enable = true;
        extraConfig = ''
          [SpamFilter]
          [SentMailsFilter]
            sent_tag=sent
          [KillThreadsFilter]
          [ListMailsFilter]
          [FolderNameFilter]
          [InboxFilter]
        '';
      };

      programs = {
        msmtp.enable = true;
        mbsync.enable = true;
        notmuch = {
          enable = true;
          settings = {
            maildir.synchronize_flags = true;
	    search.exclude_tags = [
            "trash"
            "deleted"
            "spam"
          ];
	    new = {
              ignore = [
		 "trash"
		"*.json"
              ];
              tags = [ "new" ];
            };
          
	  };
        };
      };

      services = {
        mbsync = {
          enable = true;
          frequency = "*:0/5";
          postExec = "${config.home.homeDirectory}/.local/bin/post-sync-mailboxes";
        };
      };

      home.file.".local/bin/post-sync-mailboxes" = {
        executable = true;
        text = ''
          #!/usr/bin/env bash
          set -euo pipefail
          export NOTMUCH_CONFIG=${config.home.homeDirectory}/.config/notmuch/default/config
          ${pkgs.notmuch}/bin/notmuch new

          # Above this many new emails, send a single summary notification
          max_individual_notifications=5

          # Only notify for recent mail, so a re-index of old mail stays quiet
          query='tag:new and date:1d..'
          count=$(${pkgs.notmuch}/bin/notmuch count "$query")

          if [ "$count" -gt "$max_individual_notifications" ]; then
              ${pkgs.libnotify}/bin/notify-send -t 5000 -- "$count new emails"
          elif [ "$count" -gt 0 ]; then
              ${pkgs.notmuch}/bin/notmuch search --output=summary "$query" | while read -r line; do
                  from=$(echo "$line" | sed -E 's/.*\] ([^;]+);.*/\1/')
                  subject=$(echo "$line" | sed -E 's/.*; (.*)/\1/')
                  subject=$(echo "$subject" | sed -E 's/\([^)]*\)$//' | xargs -0)
                  ${pkgs.libnotify}/bin/notify-send -t 5000 -- "New email from $from" "$subject"
              done
          fi

          ${pkgs.afew}/bin/afew --tag --new
        '';
      };

      home.file.".mailcap".text = ''
        application/pdf; xdg-open %s
        image/*; xdg-open %s
        text/html; xdg-open %s
        application/vnd.openxmlformats-officedocument.wordprocessingml.document; xdg-open %s
      '';

    };
}
