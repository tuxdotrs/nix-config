{
  flake.modules.nixos.desktop = {pkgs, ...}: {
    services.gnome.gnome-keyring.enable = true;
    # ly uses its own PAM service, so the default `login` hook doesn't cover it
    security.pam.services.ly.enableGnomeKeyring = true;
    # keep programs.ssh.startAgent as the SSH agent
    services.gnome.gcr-ssh-agent.enable = false;
    environment.systemPackages = [pkgs.seahorse];
  };
}
