# Network IDS Lab: Suricata behind a FortiGate Firewall

A hands-on lab that deploys **Suricata** as a network intrusion detection
system (IDS) behind a **FortiGate-VM** firewall, in an isolated virtual
network. The lab detects five attack patterns with custom rules mapped to
**MITRE ATT&CK**, visualizes alerts in a live web dashboard (**EveBox**),
and demonstrates that firewall policy changes measurably affect what the
IDS can see.

![Dashboard overview](screenshots/evebox-dashboard.png)

## Why this project

Most student IDS labs stop at "Suricata detects a ping." This one goes
further: it puts a real next-gen firewall in the traffic path, shows how
licensing and virtual networking actually break in practice, and proves
the detection/filtering relationship with a concrete before/after test —
the same reasoning a SOC analyst applies when deciding to block a source.

## Architecture

- **port1 ↔ Kali**: attacker network (192.168.56.0/24)
- **port2 ↔ Ubuntu**: protected network (192.168.57.0/24), where Suricata
  listens in af-packet mode on `ens37`
- **port3**: NAT interface, used only to activate the FortiGate's
  official FortiCloud evaluation license
- Two firewall policies: policy 1 allows all traffic Kali → Ubuntu;
  policy 2 (placed first) denies HTTP, used to demonstrate filtering

## Detection rules

| sid | Rule | Trigger | MITRE ATT&CK |
|---|---|---|---|
| 1000001 | ICMP ping to Ubuntu | any ICMP echo request | T1018 – Remote System Discovery |
| 1000002 | Access to `/admin-test` | HTTP URI contains `/admin-test` | T1595.002 – Active Scanning (Vulnerability Scanning) |
| 1000003 | SYN port scan | ≥15 SYN packets / 5s from one source | T1046 – Network Service Discovery |
| 1000004 | SSH brute force | ≥5 SYN to port 22 / 30s from one source | T1110 – Brute Force |
| 1000005 | DNS query volume | ≥20 DNS queries / 10s from one source | T1071.004 – Application Layer Protocol (DNS) |

Full rule syntax: [`configs/local.rules`](configs/local.rules).

## Firewall filtering demo

The core result: when the FortiGate denies HTTP traffic, Suricata stops
seeing it entirely — because the packets never reach the sensor.

| Test | Policy state | HTTP request (`curl /admin-test`) | ICMP (`ping`) | Suricata alert |
|---|---|---|---|---|
| Before blocking | policy "allow" only | succeeds | succeeds | 3 HTTP alerts logged |
| After blocking | "deny HTTP" policy active | **times out** | still succeeds | **0 new HTTP alerts** |

This shows the two layers doing complementary jobs: the firewall enforces
policy, Suricata observes and alerts on what's allowed through.

## Live dashboard

Alerts are served in real time through [EveBox](https://evebox.org),
reading Suricata's `eve.json`. Each alert can be inspected down to the
flow and protocol level, with the MITRE technique attached as metadata.

![SSH brute force alert detail](screenshots/evebox-ssh-bruteforce.png)

## Repository layout

## Reproducing the lab

**Requirements**: VMware Fusion (or any hypervisor), Ubuntu 24.04,
Kali Linux, a FortiGate-VM evaluation image, Suricata 7.0.3.

1. Build three isolated networks: attacker (Kali + FortiGate port1),
   protected (Ubuntu + FortiGate port2), and NAT (FortiGate port3 only,
   used solely for license activation — see **Challenges** below).
2. Apply the FortiGate reference config: [`configs/fortigate-policies.conf`](configs/fortigate-policies.conf)
   (interfaces + both firewall policies).
3. On Ubuntu, install Suricata and run:
This sets `HOME_NET` to both subnets, installs the rules, disables
GRO/LRO on the monitored interface, and restarts the service.
4. Install [EveBox](https://evebox.org) and point it at
`/var/log/suricata/eve.json`:
5. From Kali, trigger each rule: `ping`, `curl http://<target>/admin-test`,
   an SYN scan (`nmap -sS`), repeated SSH connection attempts, and a burst
   of `dig` queries.
6. Flip the FortiGate's HTTP-deny policy on/off and repeat step 5 to see
   the filtering effect described above.

## Challenges solved

- **FortiGate evaluation license showing `Invalid`**: an unlicensed
  FortiGate-VM silently drops all forwarded traffic. Fixed by giving the
  firewall real internet access and activating the official FortiCloud
  evaluation trial (not a workaround — the legitimate evaluation path).
- **Wrong virtual adapter mapping**: VMware Fusion doesn't guarantee that
  "Network Adapter 1/2/3" in the VM settings map to the firewall's
  port1/2/3 in that order. Diagnosed by comparing each adapter's MAC
  address (`get hardware nic portX` on the FortiGate) against Fusion's
  adapter list, rather than guessing from adapter order.
- **IP subnet collision**: a custom vmnet was configured with Fusion's
  own NAT + DHCP enabled, on the same subnet already used for the
  internal Kali–Ubuntu link — causing one firewall interface to pick up
  an address meant for another network. Fixed by disabling NAT/DHCP on
  that vmnet and dedicating it purely to internal lab traffic.
- **AZERTY keyboard vs. Suricata rule syntax**: the `$` character
  (needed for `$HOME_NET`) is hard to type reliably on an AZERTY layout
  inside some terminals; rules were generated with `\x24` / piped output
  instead of typed inline.

## Limitations and future work

- Suricata runs in IDS (detect-only) mode; blocking is enforced entirely
  by the firewall, not by Suricata itself (no `AF_PACKET` inline/IPS
  mode in this lab).
- The FortiGate's own traffic logs (allowed/denied) aren't yet correlated
  with Suricata's alerts in one view. A natural next step is forwarding
  FortiGate logs via syslog into a lightweight stack (Grafana + Loki) to
  get a single pane of glass — left out here due to the host machine's
  memory constraints (8 GB RAM shared across three VMs).
- Rules are static and signature-based; no anomaly-based or ML detection.
- Lab traffic only — no validation against real-world attack traffic or
  a production-scale ruleset beyond Emerging Threats Open.

## Author

Omar Missaoui — Master's student, Network Services and Security
(ISITCom). Built as an extension of a network security coursework
project.
