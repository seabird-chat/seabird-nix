{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Seabird core
    seabird-core-release = {
      url = "github:seabird-chat/seabird-core/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-core-dev = {
      url = "github:seabird-chat/seabird-core";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    # Seabird backends
    seabird-archipelago-backend-release = {
      url = "github:seabird-chat/seabird-archipelago-backend/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-archipelago-backend-dev = {
      url = "github:seabird-chat/seabird-archipelago-backend";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-discord-backend-release = {
      url = "github:seabird-chat/seabird-discord-backend/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-discord-backend-dev = {
      url = "github:seabird-chat/seabird-discord-backend";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-irc-backend-release = {
      url = "github:seabird-chat/seabird-irc-backend/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-irc-backend-dev = {
      url = "github:seabird-chat/seabird-irc-backend";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    # Seabird plugins
    seabird-datadog-plugin-release = {
      url = "github:seabird-chat/seabird-datadog-plugin/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-datadog-plugin-dev = {
      url = "github:seabird-chat/seabird-datadog-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-adventofcode-plugin-release = {
      url = "github:seabird-chat/seabird-adventofcode-plugin/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-adventofcode-plugin-dev = {
      url = "github:seabird-chat/seabird-adventofcode-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-github-plugin-release = {
      url = "github:seabird-chat/seabird-github-plugin/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-github-plugin-dev = {
      url = "github:seabird-chat/seabird-github-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-plugin-bundle-release = {
      url = "github:seabird-chat/seabird-plugin-bundle/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-plugin-bundle-dev = {
      url = "github:seabird-chat/seabird-plugin-bundle";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-nwwsio-plugin-release = {
      url = "github:seabird-chat/seabird-nwwsio-plugin/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-nwwsio-plugin-dev = {
      url = "github:seabird-chat/seabird-nwwsio-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-rcon-plugin-release = {
      url = "github:seabird-chat/seabird-rcon-plugin/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-rcon-plugin-dev = {
      url = "github:seabird-chat/seabird-rcon-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-stock-plugin-release = {
      url = "github:seabird-chat/seabird-stock-plugin/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-stock-plugin-dev = {
      url = "github:seabird-chat/seabird-stock-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-url-plugin-release = {
      url = "github:seabird-chat/seabird-url-plugin/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-url-plugin-dev = {
      url = "github:seabird-chat/seabird-url-plugin";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    # Other
    seabird-webhook-receiver-release = {
      url = "github:seabird-chat/seabird-webhook-receiver/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    seabird-webhook-receiver-dev = {
      url = "github:seabird-chat/seabird-webhook-receiver";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      flake-parts,
      ...
    }:
    let
      myLib = import ./lib.nix inputs;
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      flake = {
        overlays = import ./overlays.nix inputs;

        nixosModules.default = import ./nixos/modules;

        nixosConfigurations = {
          "eiko" = myLib.mkNixosSystem {
            modules = [
              ./nixos/hosts/eiko
              ./nixos/users/belak
              ./nixos/users/ghavil
            ];
          };

          # The image a new guest is provisioned from, before it has an SSH
          # host key and therefore before agenix can decrypt anything. Not a
          # host: it is replaced by the real configuration on first deploy.
          "bootstrap" = myLib.mkNixosSystem {
            modules = [
              ./nixos/hosts/bootstrap
            ];
          };

          # VM guests on eiko. Both carry the belak user, so its agenix password
          # has to be readable by them before a deploy will activate.
          "kupo" = myLib.mkNixosSystem {
            modules = [
              ./nixos/hosts/kupo
              ./nixos/users/belak
              ./nixos/users/ghavil
            ];
          };

          "stiltzkin" = myLib.mkNixosSystem {
            modules = [
              ./nixos/hosts/stiltzkin
              ./nixos/users/belak
              ./nixos/users/ghavil
            ];
          };

          # Staging's dependencies: an IRC daemon to test against, so staging
          # never has to touch the real network.
          "monty" = myLib.mkNixosSystem {
            modules = [
              ./nixos/hosts/monty
              ./nixos/users/belak
              ./nixos/users/ghavil
            ];
          };

        };

        # Note: access to these requires users to either have access to the
        # seabird vlan in my homelab, or have their ssh config set up to connect
        # via eiko directly and use it as a jump-host for the VMs. I tend to
        # prefer ssh config-based setups as they work both inside and outside my
        # home network.
        #
        # Groups tag nodes for `deploy . --groups <group>...`, which deploys every
        # node carrying any of the listed tags.
        deploy.nodes = {
          "eiko" = {
            hostname = "eiko.infra.seabird.chat";
            groups = [ "hypervisor" ];
            profiles.system = myLib.mkNixosDeploy self.nixosConfigurations."eiko";
          };

          "kupo" = {
            hostname = "kupo.infra.seabird.chat";
            groups = [
              "prod"
              "seabird"
              "guest"
            ];
            profiles.system = myLib.mkNixosDeploy self.nixosConfigurations."kupo";
          };

          "stiltzkin" = {
            hostname = "stiltzkin.infra.seabird.chat";
            groups = [
              "staging"
              "seabird"
              "guest"
            ];
            profiles.system = myLib.mkNixosDeploy self.nixosConfigurations."stiltzkin";
          };

          "monty" = {
            hostname = "monty.infra.seabird.chat";
            groups = [
              "staging-infra"
              "guest"
            ];
            profiles.system = myLib.mkNixosDeploy self.nixosConfigurations."monty";
          };

        };
      };

      perSystem =
        {
          pkgs,
          system,
          lib,
          ...
        }:
        {
          _module.args.pkgs = import nixpkgs {
            inherit system;
            overlays = builtins.attrValues self.overlays;
            config = { };
          };

          formatter = pkgs.treefmt.withConfig {
            runtimeInputs = [ pkgs.nixfmt ];

            settings = {
              # Log level for files treefmt won't format
              on-unmatched = "info";

              # Configure nixfmt for .nix files
              formatter.nixfmt = {
                command = "nixfmt";
                includes = [ "*.nix" ];
              };
            };
          };

          packages =
            let
              all-prod = pkgs.linkFarmFromDrvs "seabird-all-prod" (lib.attrValues pkgs.seabird);
              all-staging = pkgs.linkFarmFromDrvs "seabird-all-staging" (lib.attrValues pkgs.seabird-staging);
            in
            pkgs.seabird
            # Disk image for first provisioning of a VM guest. One image serves
            # every guest: the reservation is per MAC, so it lands on the right
            # address, and the first deploy gives it its real identity. After a
            # guest boots, its disk is state and deploy-rs owns updates; writing
            # a fresh image over it would roll the guest back to birth.
            // lib.optionalAttrs (system == "x86_64-linux") {
              bootstrap-image = self.nixosConfigurations."bootstrap".config.system.build.diskoImages;
            }
            // {
              # Per-environment aggregates, so a host can pin the set it actually
              # runs rather than both.
              inherit all-prod all-staging;

              # Everything, for the CI pipeline that pushes closures to the
              # attic cache in one build.
              all = pkgs.linkFarmFromDrvs "seabird-all" [
                all-prod
                all-staging
              ];
            };

          devShells.default =
            let
              # agenix with the age and SSH identities passed when present,
              # since any explicit -i disables its SSH key fallback.
              agenix = pkgs.writeShellApplication {
                name = "agenix";
                text = ''
                  ids=()
                  for id in "$HOME/.config/age/keys.txt" "$HOME/.ssh/id_ed25519"; do
                    if [ -f "$id" ]; then
                      ids+=(--identity "$id")
                    fi
                  done
                  exec ${pkgs.agenix}/bin/agenix "''${ids[@]}" "$@"
                '';
              };

              # agenix with the 1Password recovery key added, for rekeying from
              # a machine that is not a recipient yet. Uses the op on PATH.
              agenix-recovery = pkgs.writeShellApplication {
                name = "agenix-recovery";
                text = ''
                  key=$(mktemp)
                  trap 'rm -f "$key"' EXIT
                  op read --account my.1password.com \
                    "op://Private/seabird-nix agenix recovery key/credential" >"$key"
                  ${agenix}/bin/agenix --identity "$key" "$@"
                '';
              };
            in
            pkgs.mkShell {
              packages = [
                agenix
                agenix-recovery
                pkgs.age
                pkgs.deploy-rs
              ];
            };

          # Pinned toolchain for the attic push pipeline (see .woodpecker.yml).
          devShells.ci = pkgs.mkShell {
            packages = [
              pkgs.attic-client
            ];
          };

          # Toolchain for the deploy-rs CD pipeline (see .woodpecker.yml).
          # openssh provides ssh-agent/ssh-add for the deploy key.
          devShells.deploy = pkgs.mkShell {
            packages = [
              pkgs.deploy-rs
              pkgs.openssh
            ];
          };
        };
    };
}
