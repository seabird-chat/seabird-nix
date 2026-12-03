# Generates a post-quantum age identity on each host for agenix, the way
# sshd-keygen does for SSH host keys.
{ pkgs, ... }:
let
  keyFile = "/var/lib/agenix/keys.txt";
in
{
  # The SSH host keys stay until every secret is rekeyed to keyFile.
  age.identityPaths = [
    keyFile
    "/etc/ssh/ssh_host_ed25519_key"
    "/etc/ssh/ssh_host_rsa_key"
  ];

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
