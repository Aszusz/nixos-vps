# Agent guidance

- This repo configures the new Zenyx VPS as `zenyx-vps`; the old OVH host and apps are gone.
- Use Nix tooling in the `nixos/nix` Docker image; do not install Nix/NixOS on the workstation unless the user approves an unavoidable need.
- The installed host is NixOS 26.11 on an x86_64 QEMU VM with an 80 GB `/dev/sda`, legacy BIOS, static IPv4 `103.102.135.28/24` on `ens18`, and gateway `103.102.135.1`.
- Tailscale is joined at `100.118.198.102`. SSH is key-only and allowed only through `tailscale0`; public TCP/22 is blocked. Caddy serves `fullstack.typestrict.dev` on public TCP/80 and 443 and proxies to `127.0.0.1:18080`; `fullstack.staging.typestrict.dev` proxies to `127.0.0.1:18081`.
- Any future Disko run will erase `/dev/sda`. Verify the device, network settings, and provider recovery access before reinstalling.
- GitHub `origin/main` is the source of truth. Deploy only pushed revisions by fast-forwarding `/etc/nixos/zenyx-vps` on the VPS, then running `nixos-rebuild switch --flake /etc/nixos/zenyx-vps#zenyx-vps`.
- Keep secrets out of the repo. The private SSH key lives at `~/.ssh/zenyx-vps`.
- Docker/Compose is the app platform. The app repo is `Aszusz/zero-to-fullstack`; its app-only `.env` lives at `/srv/apps/zero-to-fullstack/.env` on the VPS and must never enter Git. The `deploy` account has Docker access but no sudo; Docker-group access is effectively root-equivalent.
- Validate configuration changes with `nix flake check` in the Nix container before installing or switching.
