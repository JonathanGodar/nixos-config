{ ... }:
{
  flake.modules.homeManager.nh =
    { osConfig, ... }:
    {
      programs.nh = {
        enable = true;
        # And not this either
        flake = osConfig.systemOptions.flakePath;
      };

      home.sessionVariables = {
        # Why tf does this not work
        NH_FLAKE = osConfig.systemOptions.flakePath;
      };
    };

  # flake.modules.nixos.nh = {}: {
  #
  #
  # }
}
