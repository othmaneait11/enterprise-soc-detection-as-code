# Phase 1: Segmented Network & Wazuh 4.14 SIEM Deployment

## Key Engineering Decisions
- **VLAN Isolation via OPNsense:** Separated `SECURITY` (`10.10.10.0/24`), `CORP` (`10.10.20.0/24`), and `ATTACKER` (`10.10.99.0/24`). Corporate endpoints can initiate traffic to `10.10.10.10` strictly on TCP `1514/1515` for agent telemetry while management traffic (`22`, `5985/5986`) is restricted unidirectionally from the SOC node.
- **Version Pinning (Wazuh 4.14):** Pinned the 4.14 branch and disabled automatic Wazuh APT upgrades post-install to preserve XML ruleset compatibility and low memory overhead.
- **OpenSearch JVM Heap Optimization:** Tuned `/etc/wazuh-indexer/jvm.options` to `-Xms1536m` / `-Xmx1536m`, leaving headroom inside the 4.5 GB Ubuntu VM for Suricata IDS packet inspection and Ansible orchestration.
- **Passive Network Tap (`suricata-tap.service`):** Configured a secondary unnumbered NIC (`ens34`) in promiscuous mode with `gro` and `lro` offloading disabled for clean TCP stream reassembly.

## Verification Evidence
### Wazuh SIEM Dashboard (`https://10.10.10.10`)
![Wazuh Dashboard Live](screenshots/wazuh-dashboard-live.png)

### Service Health & Tuned Memory Footprint
![Wazuh Service Health and RAM](screenshots/wazuh-health-memory.png)
