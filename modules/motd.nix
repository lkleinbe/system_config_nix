{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.rust-motd
    pkgs.figlet
  ];
  environment.etc."rust-motd.kdl".source = ../assets/rust-motd.kdl;
  environment.variables.NEW_TMUX_CMD = "rust-motd /etc/rust-motd.kdl";
}
