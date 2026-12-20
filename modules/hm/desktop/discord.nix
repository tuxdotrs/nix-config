{
  flake.modules.homeManager.desktop = {
    inputs,
    userName,
    ...
  }: {
    imports = [
      inputs.nixcord.homeModules.nixcord
    ];

    programs.nixcord = {
      enable = true;
      user = userName;
      discord.phoenix = {
        enable = true;
        clientMod = "sunbird";
      };
      config.plugins.sunbird = {
        anonymise-file-names.enable = true;
        bigger-stream-preview.enable = true;
        read-all.enable = true;
        silent-typing.enable = true;
        valid-user.enable = true;
      };
    };
  };
}
