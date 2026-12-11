{ inputs, ... }:
{
  flake.modules.homeManager."laurent@barbidul" = {
    imports = with inputs.self.modules.homeManager; [
      system-desktop

      qwerty-fr

      dev

      aws

      sops
      email
      drawing
      messaging
      office
    ];

    programs.niri.settings.input.power-key-handling.enable = false;

  };

}
