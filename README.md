# MikroTik Homelab — RouterOS on KVM

A virtualized MikroTik Cloud Hosted Router (CHR) running on Linux KVM.
Demonstrates a complete edge-router setup: dual-interface routing, NAT,
stateful firewall, DHCP server, and DNS forwarding.

Built as part of building hands-on networking and homelab experience
to complement my Computer Networks degree (NAU) and Python development work.

## Topology

```
                  ┌────────────────────────────────┐
                  │          Fedora host           │
                  │                                │
   Internet ──────│ virbr0 (default, NAT)          │
                  │      │                         │
                  │      │ 192.168.122.0/24        │
                  │      │                         │
                  │  ┌───┴────────────────────┐    │
                  │  │ chr-router (KVM VM)    │    │
                  │  │ MikroTik RouterOS 7.x  │    │
                  │  │                        │    │
                  │  │ ether1: DHCP (WAN)     │    │
                  │  │ ether2: 10.10.10.1/24  │    │
                  │  └───────┬────────────────┘    │
                  │          │                     │
                  │  virbr-lan (isolated)          │
                  │  10.10.10.0/24                 │
                  │     ↓                          │
                  │  future LAN clients            │
                  └────────────────────────────────┘
```

## Stack

- **Hypervisor:** KVM/QEMU + libvirt (Fedora host)
- **Router OS:** MikroTik RouterOS 7.x (Cloud Hosted Router, free trial)
- **Management:** WebFig + RouterOS CLI
- **VM resources:** 256 MB RAM, 1 vCPU, 2 GB disk

## What's configured

- [x] Dual NIC setup — WAN (DHCP client) and LAN (static gateway)
- [x] DHCP server on LAN (pool 10.10.10.100–200)
- [x] DNS forwarder
- [x] Source NAT (masquerade) for LAN → WAN
- [x] Stateful firewall (input + forward chains)
- [x] Configuration export to text format
- [ ] VLAN segmentation (planned)
- [ ] WireGuard VPN tunnel (planned)
- [ ] Bandwidth shaping with simple queues (planned)

## Repo contents

- `configs/initial-config.rsc` — full router config in RouterOS script format
- `configs/initial-config.backup` — binary RouterOS backup
- `screenshots/` — WebFig and CLI screenshots of working state

## How to reproduce

1. Install KVM and virt-manager: `sudo dnf install -y @virtualization virt-manager`
2. Download CHR raw disk image from https://mikrotik.com/download
3. Create the isolated LAN network (see `configs/homelab-lan.xml`)
4. Boot the VM with `virt-install --import`
5. Apply the config: `/import initial-config.rsc`

## Why this matters

Most "I learned networking" portfolios stop at packet tracer screenshots.
This is a real RouterOS instance handling real traffic on a real Linux
hypervisor — the same stack used in production by ISPs and homelabs.

Next phase: spin up a second VM as a LAN client, verify NAT translation
in `/ip firewall connection`, and add Prometheus exporter for metrics.
