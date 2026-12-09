{ inputs, ... }:
{
  flake.modules.homeManager."laurent@ulahup" = {
    imports = with inputs.self.modules.homeManager; [
      system-desktop

      keyboard

      dev

      aws
      email

      drawing
      messaging
      office
    ];

  };

}
