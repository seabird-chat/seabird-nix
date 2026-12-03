# Generates a post-quantum age identity on each host for agenix, the way
# sshd-keygen does for SSH host keys.
{ pkgs, ... }:
let
  keyFile = "/var/lib/agenix/keys.txt";
in
{
  age.identityPaths = [ keyFile ];

  system.activationScripts.agenixHostKey = ''
    if ! [ -s ${keyFile} ]; then
      (
        umask 077
        mkdir -p ${dirOf keyFile}
        rm -f ${keyFile}
        ${pkgs.age}/bin/age-keygen -pq -o ${keyFile}
      )
    fi
  '';
}
