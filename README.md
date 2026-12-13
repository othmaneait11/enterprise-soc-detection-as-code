# Automated Purple-Team SOC & Network Defense Stack

Enterprise Detection-as-Code and automated network containment lab built on segmented VLANs using **OPNsense**, **Wazuh SIEM**, **Suricata IDS**, **Sysmon**, and **Ansible**.

## Network Architecture

~~~mermaid
flowchart TB
    WAN((Internet / NAT)) --> FW[OPNsense Firewall]
    FW -->|10.10.10.0/24 - Management & SOC| SOC[sec-wazuh-ids: Wazuh + Suricata + Ansible]
    FW -->|10.10.20.0/24 - Corporate LAN| DC[dc01-corp: Windows Server 2022 AD + Sysmon]
    FW -->|10.10.20.0/24 - Corporate LAN| LNX[srv-linux-corp: Ubuntu Server + auditd]
    FW -->|10.10.99.0/24 - Simulated Adversary| ATK[atk-runner: Kali / Atomic Red Team]
    DC -.->|Promiscuous SPAN Tap| SOC
    LNX -.->|Promiscuous SPAN Tap| SOC
~~~

## Engineering Highlights
- **Zero-Touch Telemetry:** Ansible playbooks deploy Wazuh agents, modular Sysmon configs, and Linux `auditd` rules.
- **Host + Network Correlation:** Suricata `eve.json` alerts correlate directly with endpoint telemetry inside Wazuh.
- **Resource Optimization:** Headless Linux infrastructure and OpenSearch JVM heap tuning run a 5-node enterprise topology on 16 GB RAM.
