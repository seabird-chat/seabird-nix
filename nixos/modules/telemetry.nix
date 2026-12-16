# Pushes this host's metrics and journal to Mimir and Loki with Alloy, for the
# seabird org at https://grafana.elwert.cloud. Everything here listens on
# loopback, so no ports are opened. Each host needs a
# secrets/hosts/telemetry-password-<hostname>.age secret, and an agent entry and
# password hash in belak/nix-infra, which runs the server.
{ config, lib, ... }:
let
  cfg = config.seabird.telemetry;
  inherit (config.services.prometheus) exporters;

  host = config.networking.fqdn;
  passwordSecret = config.age.secrets.telemetry-password;

  str = builtins.toJSON;

  endpoint = path: ''
    url = ${str "https://${cfg.server}${path}"}
    basic_auth {
      username      = ${str host}
      password_file = "/run/credentials/alloy.service/password"
    }
  '';

  scrape = job: target: ''
    prometheus.scrape ${str (lib.replaceStrings [ "-" "." ] [ "_" "_" ] job)} {
      job_name        = ${str job}
      targets         = [{ __address__ = ${str target}, instance = ${str host}, env = ${str cfg.env} }]
      scrape_interval = "30s"
      forward_to      = [prometheus.remote_write.server.receiver]
    }
  '';
in
{
  options.seabird.telemetry = {
    enable = lib.mkEnableOption "pushing metrics and logs to the telemetry server";

    env = lib.mkOption {
      type = lib.types.enum [
        "prod"
        "staging"
      ];
      description = "Environment this host's metrics and logs are labelled with.";
    };

    server = lib.mkOption {
      type = lib.types.str;
      default = "telemetry.elwert.cloud";
      description = "Domain of the telemetry server";
    };

    scrapeTargets = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = {
        caddy = "127.0.0.1:2019";
      };
      description = "Extra host:port targets on this host to collect /metrics from, by job name.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.prometheus.exporters = {
      node = {
        enable = true;
        listenAddress = "127.0.0.1";
        enabledCollectors = [ "systemd" ];
        # Fails on NixOS 26.11, whose os-release has an invalid SUPPORT_END date.
        disabledCollectors = [ "os" ];
      };

      # The guests are VMs with no SMART data, so only eiko runs smartd.
      smartctl = lib.mkIf config.services.smartd.enable {
        enable = true;
        listenAddress = "127.0.0.1";
        maxInterval = "5m";
      };
    };

    seabird.telemetry.scrapeTargets = {
      node = "127.0.0.1:${toString exporters.node.port}";
    }
    // lib.optionalAttrs config.services.smartd.enable {
      smartctl = "127.0.0.1:${toString exporters.smartctl.port}";
    };

    services.alloy = {
      enable = true;
      extraFlags = [ "--disable-reporting" ];
    };

    environment.etc."alloy/config.alloy".text = ''
      logging {
        level = "warn"
      }

      prometheus.remote_write "server" {
        endpoint {
          ${endpoint "/api/v1/push"}
        }
      }

      ${lib.concatStringsSep "\n" (lib.mapAttrsToList scrape cfg.scrapeTargets)}

      loki.relabel "journal" {
        forward_to = []

        // Sessions and containers get a new unit each time, which would each
        // become a new stream.
        rule {
          source_labels = ["__journal__systemd_unit"]
          target_label  = "unit"
        }
        rule {
          source_labels = ["__journal__systemd_unit"]
          regex         = "(session|libpod|run)-.+\\.(scope|service)"
          target_label  = "unit"
          replacement   = "$1.$2"
        }
        rule {
          source_labels = ["__journal_priority_keyword"]
          target_label  = "level"
        }
        rule {
          source_labels = ["__journal_syslog_identifier"]
          target_label  = "identifier"
        }
        rule {
          source_labels = ["__journal_message_id"]
          target_label  = "message_id"
        }
      }

      loki.source.journal "journal" {
        // Loki rejects anything older than a week.
        max_age       = "144h"
        labels        = { instance = ${str host}, env = ${str cfg.env} }
        relabel_rules = loki.relabel.journal.rules
        forward_to    = [loki.process.journal.receiver]
      }

      // Only env, instance and unit identify a stream. The rest stays searchable.
      loki.process "journal" {
        stage.structured_metadata {
          values = { level = "", identifier = "", message_id = "" }
        }
        stage.label_drop {
          values = ["level", "identifier", "message_id"]
        }
        forward_to = [loki.write.server.receiver]
      }

      loki.write "server" {
        endpoint {
          ${endpoint "/loki/api/v1/push"}
          // Retry forever: new entries wait in the journal meanwhile.
          max_backoff_retries = 0
        }
      }
    '';

    age.secrets.telemetry-password.file =
      ../../secrets/hosts + "/telemetry-password-${config.networking.hostName}.age";

    systemd.services.alloy = {
      serviceConfig.LoadCredential = "password:${passwordSecret.path}";
      # The agenix path never changes, so restart on the secret's hash.
      restartTriggers = [ (builtins.hashFile "sha256" passwordSecret.file) ];
    };
  };
}
