# 🔐 Network IDS Lab: Suricata Behind a FortiGate Firewall

![Security](https://img.shields.io/badge/Domain-Network%20Security-blue)
![IDS](https://img.shields.io/badge/IDS-Suricata-orange)
![Firewall](https://img.shields.io/badge/Firewall-FortiGate-red)
![Platform](https://img.shields.io/badge/Platform-Ubuntu%20%7C%20Kali-lightgrey)
![Status](https://img.shields.io/badge/Status-Completed-success)

## 📌 Project Overview

This project implements a hands-on **Network Intrusion Detection System (NIDS)** using **Suricata** behind a **FortiGate-VM firewall** in an isolated virtual environment.

The laboratory demonstrates how network traffic can be monitored, analyzed, filtered and investigated through a combination of firewall policies, custom IDS detection rules and real-time alert visualization.

The project includes:

- Deployment of Suricata as a Network IDS.
- Integration with a FortiGate-VM firewall.
- Five custom detection rules mapped to MITRE ATT&CK techniques.
- Real-time security alert visualization using EveBox.
- Firewall filtering experiments with before-and-after comparisons.
- Incident response procedures for suspicious network activity.
- Automated Suricata configuration using Bash.

## 🎯 Project Objectives

- Understand network intrusion detection and firewall filtering.
- Monitor traffic between attacker and protected networks.
- Detect suspicious network activities using custom Suricata rules.
- Analyze security events through EveBox.
- Understand the relationship between firewall filtering and IDS visibility.
- Practice basic SOC investigation and incident response procedures.

## 🏗️ Network Architecture

The laboratory uses three virtual networks and three virtual machines.

```mermaid
flowchart LR
    K["Kali Linux<br/>Attacker<br/>192.168.56.0/24"]
    F["FortiGate-VM<br/>Firewall"]
    U["Ubuntu 24.04<br/>Suricata IDS<br/>192.168.57.0/24"]
    E["EveBox<br/>Alert Dashboard"]
    N["NAT Network<br/>License Activation"]

    K -->|"port1"| F
    F -->|"port2"| U
    F -->|"port3"| N
    U --> E
```

### Network Configuration

| Component | Interface | Network / Address | Role |
|---|---|---|---|
| Kali Linux | Network interface | 192.168.56.0/24 | Attacker |
| FortiGate | port1 | 192.168.56.254/24 | Attacker-side interface |
| FortiGate | port2 | 192.168.57.254/24 | Protected-side interface |
| Ubuntu | ens37 | Protected network | Suricata monitoring |
| FortiGate | port3 | DHCP / NAT | Evaluation license activation |

**Firewall policies:**

1. Allow traffic from Kali to Ubuntu.
2. Deny HTTP traffic using a higher-priority firewall policy.

The third interface is used for official FortiCloud evaluation license activation.

## 🛠️ Technologies & Tools

| Technology | Purpose |
|---|---|
| Suricata 7.0.3 | Network intrusion detection |
| FortiGate-VM | Network firewall and traffic filtering |
| Kali Linux | Security testing and traffic generation |
| Ubuntu 24.04 | Suricata host |
| EveBox | Security alert visualization |
| VMware Fusion | Virtualization |
| Wireshark | Network traffic analysis |
| Bash | Configuration automation |
| MITRE ATT&CK | Threat technique classification |

## 🚨 Custom IDS Detection Rules

Five custom Suricata rules were implemented to detect suspicious network activity.

| SID | Detection | Trigger | MITRE ATT&CK |
|---|---|---|---|
| 1000001 | ICMP Echo Request | ICMP ping | T1018 – Remote System Discovery |
| 1000002 | HTTP URI Access | Access to `/admin-test` | T1595.002 – Vulnerability Scanning |
| 1000003 | SYN Port Scan | 15 SYN packets within 5 seconds | T1046 – Network Service Discovery |
| 1000004 | Repeated SSH Connections | 5 SYN packets to port 22 within 30 seconds | T1110 – Brute Force |
| 1000005 | DNS Query Volume | 20 DNS queries within 10 seconds | T1071.004 – DNS |

**Important:** These rules detect network indicators and suspicious patterns. They do not independently prove that an account was compromised or that a command-and-control channel exists.

Full rule definitions:

[`configs/local.rules`](configs/local.rules)

## 🧱 Firewall Filtering Demonstration

One of the main experiments demonstrates how firewall policies influence the visibility of an IDS sensor.

Two tests were conducted:

| Test | Firewall policy | HTTP request | ICMP ping | HTTP alerts |
|---|---|---|---|---|
| Before filtering | Allow | Successful | Successful | 3 alerts |
| After filtering | Deny HTTP | Timed out | Successful | 0 new alerts |

### Key Observation

When FortiGate blocks HTTP traffic before it reaches the protected network, Suricata cannot inspect those blocked packets.

This demonstrates the complementary roles of the two security technologies:

- **FortiGate:** Enforces network access policies.
- **Suricata:** Monitors visible network traffic and generates security alerts.

## 📊 Security Monitoring with EveBox

EveBox provides a web-based interface for analyzing Suricata alerts.

The dashboard reads Suricata's `eve.json` event log and allows investigation of:

- Alert signatures.
- Source and destination IP addresses.
- Network protocols.
- Event details.
- MITRE ATT&CK metadata.

<!-- Future screenshots:
screenshots/evebox-dashboard.png
screenshots/evebox-ssh-bruteforce.png
-->

## ⚙️ Repository Structure

```text
ids-suricata-fortigate-lab/
│
├── .github/
│   └── workflows/
│
├── configs/
│   ├── fortigate-policies.conf
│   └── local.rules
│
├── docs/
│   └── procedure-reponse.md
│
├── scripts/
│   └── setup-suricata.sh
│
├── screenshots/              # To be populated
│
└── README.md
```

## 🚀 Installation & Reproduction

### Requirements

- VMware Fusion or another compatible hypervisor.
- Ubuntu 24.04.
- Kali Linux.
- FortiGate-VM evaluation image.
- Suricata 7.0.3.
- EveBox.

### Step 1 – Build the Virtual Network

Create three separate virtual networks:

- Attacker network: Kali Linux connected to FortiGate port1.
- Protected network: Ubuntu connected to FortiGate port2.
- NAT network: FortiGate port3, used for license activation.

Verify the virtual adapter-to-interface mapping using MAC addresses.

### Step 2 – Configure FortiGate

Apply the reference configuration manually through the FortiGate CLI.

Configuration file:

[`configs/fortigate-policies.conf`](configs/fortigate-policies.conf)

The configuration defines the network interfaces and the two firewall policies.

### Step 3 – Configure Suricata

Clone the repository on the Ubuntu virtual machine:

```bash
git clone https://github.com/missaouiomar/ids-suricata-fortigate-lab.git
cd ids-suricata-fortigate-lab
```

Run the configuration script:

```bash
sudo bash scripts/setup-suricata.sh
```

The script performs the following operations:

- Creates backups of existing Suricata configuration files.
- Updates `HOME_NET` with the attacker and protected subnets.
- Installs the custom detection rules.
- Disables GRO/LRO offloading on the monitored interface.
- Validates the Suricata configuration.
- Restarts the Suricata service.

**Note:** The script assumes that the monitored interface is `ens37`. Adapt the interface variable if your environment uses a different name.

### Step 4 – Configure EveBox

Install EveBox and configure it to read:

```text
/var/log/suricata/eve.json
```

Verify that Suricata is generating events and that EveBox can display them.

### Step 5 – Generate Test Traffic

From Kali Linux, perform controlled tests inside the isolated laboratory:

| Test | Tool / Command |
|---|---|
| ICMP detection | `ping` |
| HTTP URI detection | `curl http://<target>/admin-test` |
| SYN scan detection | `nmap -sS` |
| SSH connection detection | Repeated TCP connection attempts to port 22 |
| DNS volume detection | Repeated `dig` queries |

Verify the corresponding alerts in EveBox.

### Step 6 – Test Firewall Filtering

Activate and deactivate the HTTP-deny firewall policy.

Repeat the HTTP and ICMP tests and compare the results with the previous experiment.

## 🛡️ Incident Response

An incident response procedure was developed for investigating suspicious network alerts.

The procedure includes:

1. Alert confirmation through EveBox.
2. Identification of source and destination IP addresses.
3. Investigation of suspicious network activity.
4. Verification of the potential impact.
5. Decision to block suspicious sources through FortiGate when justified.
6. Incident documentation and follow-up.

Dedicated documentation:

[`docs/procedure-reponse.md`](docs/procedure-reponse.md)

## 🔧 Challenges & Troubleshooting

During implementation, several technical challenges were encountered and resolved.

**1. FortiGate Evaluation License**

The FortiGate evaluation license initially displayed an invalid status, preventing normal traffic forwarding.

Resolution: Provided Internet connectivity and activated the official FortiCloud evaluation trial.

**2. VMware Network Adapter Mapping**

The virtual adapter order did not necessarily correspond to FortiGate interface numbering.

Resolution: Compared MAC addresses using the FortiGate CLI and VMware Fusion configuration.

**3. IP Subnet Collision**

VMware NAT and DHCP settings caused conflicts with the internal virtual network.

Resolution: Disabled NAT/DHCP on the dedicated internal network.

**4. AZERTY Keyboard and Suricata Rules**

Typing special characters such as `$` in Suricata rules was difficult in certain terminal environments.

Resolution: Generated rules using escaped characters and piped output.

## ⚠️ Limitations & Future Improvements

Current limitations:

- Suricata operates in IDS detect-only mode.
- Firewall filtering is performed by FortiGate.
- Detection rules are static and signature-based.
- No machine-learning-based anomaly detection is implemented.
- FortiGate logs and Suricata alerts are not yet centralized in one dashboard.
- Testing is limited to controlled laboratory traffic.

Future improvements:

- Integrate FortiGate logs through Syslog.
- Implement centralized monitoring using Grafana and Loki.
- Explore Suricata IPS mode.
- Develop additional detection rules.
- Improve alert correlation and incident investigation.

## 👨‍💻 Author

**Omar Missaoui**

Master's Student in Network Services and Security  
ISITCom – Tunisia

Interested in:

- Cybersecurity
- Network Security
- Blue Team Operations
- Security Operations Center (SOC)
- Intrusion Detection and Prevention

[GitHub Profile](https://github.com/missaouiomar)

---

*Built as a practical network security laboratory to explore intrusion detection, firewall enforcement, security monitoring and incident response.* 🔐
