# seabird-nix

A package repo and overlay with a basic version of all seabird packages, plus
the NixOS configuration for the hosts seabird runs on.

## Hosts

`eiko` is a physical machine that does two things: it runs libvirt, and it owns
the `br-seabird` bridge that puts guests on the seabird VLAN. It runs no seabird
services itself, and it cannot read their credentials.

`kupo` and `stiltzkin` are virtual machines on `eiko`, production and staging.
They are ordinary NixOS hosts with their own disks, bootloaders and stores, so
`deploy` treats them like any other machine: it copies a closure over SSH,
activates it in place, and restarts only the services whose definitions changed.
That last part is the reason they are full VMs rather than something lighter. A
deploy that restarted the whole guest would drop every IRC and Discord
connection, and both MicroVMs and NixOS containers can only apply a change that
way.

`bootstrap` is not a host. It is the configuration a new libvirt guest is
provisioned from, described below.

`vivi` used to run the production stack and is no longer managed here. It was
handed back to `belak/dotfiles` once `kupo` took over, so this flake describes
only the seabird machines.

## Deploying

```
nix develop -c deploy --remote-build -s .#kupo
nix develop -c deploy --remote-build -s . --groups staging
```

Each node is tagged with groups in `flake.nix`: `prod`, `staging`,
`staging-infra` for staging's IRC server, `seabird` for both bot hosts, `guest`
for the libvirt guests, and `hypervisor`. `--groups` deploys every node carrying
any of the listed tags, and `deploy .` without it deploys every host. The CI
deploy pipeline takes a group name as its target.

`--remote-build` is there because the workstation is macOS and cannot build
Linux closures, so the target builds its own. Guests have two virtual CPUs, so
this is slow. Giving `eiko` a role as a remote builder would fix it and has not
been done yet.

## Bringing up a libvirt guest

A guest cannot be provisioned directly from its own configuration, because that
configuration needs an agenix secret and agenix decrypts with the guest's age
key, which does not exist until the guest has booted once. So the first
boot happens on the `bootstrap` configuration, which has no secrets at all and a
console password.

One image serves every guest. DHCP reservations are per MAC and the libvirt
domain fixes that, so a guest booted from this image still lands on the address
meant for it despite calling itself `bootstrap`.

Build the image on `eiko`, since it needs an `x86_64-linux` machine, and install
it as the guest's disk:

```
nix build --no-link --print-out-paths github:seabird-chat/seabird-nix#bootstrap-image
install -m 600 <result>/bootstrap.raw /var/lib/libvirt/images/kupo.img
```

Use `install` rather than `cp`. Store paths are read-only, and `cp` preserves
that, which leaves the guest unable to write to its own disk. The image is also
only for first provisioning: once a guest has booted, its disk is live state and
deploys own it, so writing a fresh image over it would roll the guest back to
the day it was born.

Then define the domain. `eiko`'s configuration renders the XML into
`/etc/seabird/domains`, so there is nothing to write by hand:

```
virsh define /etc/seabird/domains/kupo.xml
virsh autostart kupo
virsh start kupo
virsh console kupo     # belak or root, password hunter2, ctrl-] to leave
```

`virsh autostart` is what starts the guest after a reboot. libvirt's other
mechanism, the `libvirt-guests` service, is deliberately told to ignore boot, so
exactly one thing decides whether a guest comes back. It still handles the
shutdown side, where it asks each guest to power off through ACPI so seabird can
exit cleanly and close its databases.

Add a DHCP reservation for the MAC in the domain, then register the age key the
guest generated on first boot before deploying to it:

```
ssh root@kupo.infra.seabird.chat 'nix shell nixpkgs#age -c age-keygen -y /var/lib/agenix/keys.txt'
```

Add that key to the `age` section of `secrets/keys.nix`, run `agenix --rekey`,
and only then deploy. The guests carry the `belak` user, whose password is an
agenix secret, so a deploy before the rekey fails on a secret the guest cannot
read.

### Redefining a domain

libvirt rewrites parts of a definition when you define or start it. `machine`
becomes a versioned type such as `pc-q35-10.2`, and `firmware='efi'` is expanded
into concrete firmware paths. A large enough qemu upgrade can leave a domain
pinned to a machine type that no longer exists, and it will refuse to start
until you define it again from `/etc/seabird/domains`. That is why the XML is
generated and kept rather than treated as one-time setup.

Because of the same rewriting, comparing a running domain against its source
shows differences that are expected:

```
virsh dumpxml kupo | diff -u /etc/seabird/domains/kupo.xml -
```

## Monitoring

Every host sends its metrics and journal to the seabird org on
[Grafana](https://grafana.elwert.cloud), using the module in
`nixos/modules/telemetry.nix`. Members of the `grafana:seabird` group in Pocket
ID can log in. The journal includes chat messages, because several bots log
them.

`seabird-core` serves its own metrics too, which are collected unless
`seabird.services.seabird-core.metrics.enable` is off for the host.

The dashboards are in
[seabird-dashboards](https://forgejo.elwert.cloud/seabird-chat/seabird-dashboards).

## Secrets

Secrets are agenix files under `secrets/`, encrypted to post-quantum age keys
(`age-keygen -pq`). Each host decrypts with its own key in
`/var/lib/agenix/keys.txt`, which `nixos/modules/agenix.nix` generates on first
activation. Users keep theirs in `~/.config/age/keys.txt`, which the dev shell's
`agenix` passes automatically, and a break-glass recovery key is in 1Password
(Private / "seabird-nix agenix recovery key"). age refuses to mix post-quantum
and classic recipients in one file, so every recipient needs an age key rather
than an SSH key.

To add a machine, generate its key, put the public key in the `age` section of
`secrets/keys.nix`, and rekey. `agenix-recovery` is the dev shell's `agenix`
with the recovery key added (it needs `op` signed in), so a machine that is not
a recipient yet can rekey itself in:

```
mkdir -p ~/.config/age
age-keygen -pq -o ~/.config/age/keys.txt
agenix-recovery -r
```

The files are grouped into a directory per scope:

- `common/` is readable by every host: the login passwords and the nix daemon's
  netrc.
- `hosts/` is one file per machine, readable only by that machine. The
  telemetry passwords live here so a compromised guest cannot report as another.
- `prod/` and `staging/` hold the seabird service credentials for each
  environment. Staging gets its own copies rather than sharing prod's, since
  sharing them would put one bot identity on the network twice.

The same service appears under both `prod/` and `staging/` with the same
filename, so `diff <(ls secrets/prod) <(ls secrets/staging)` shows what staging
still needs.

`secrets.nix` names the recipients per file. `env-prod` is currently just
`kupo`, and `env-staging` just `stiltzkin`.

Every service module takes a required `secretFile`, so a host states which file
it uses and there is no default to fall back to. `package` does default, to the
prod build, which a staging host overrides with the matching
`pkgs.seabird-staging` package.

Note that a host keeps its age key across deploys, so removing a host from a
group does nothing until the affected files are rekeyed.
