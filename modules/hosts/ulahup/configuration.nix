{ ... }:

{
  flake.modules.nixos.ulahup =
    { inputs, ... }:
    {

      imports = with inputs.self.modules.nixos; [
        system-desktop
	docker
      ];

      networking.hostName = "ulahup"; # Define your hostname.
      hardware.graphics.enable = true;
      powerManagement.enable = true;
      powerManagement.powertop.enable = true;
      services.thermald.enable = true;

      # Set your time zone.
      time.timeZone = "Europe/Paris";

      system.stateVersion = "26.05"; # Did you read the comment?

      environment.sessionVariables = {
        LD_LIBRARY_PATH = "$NIX_LD_LIBRARY_PATH";
      };

    };

}
