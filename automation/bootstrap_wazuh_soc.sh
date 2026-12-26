#!/usr/bin/env bash
# Reproducible provisioning script for sec-wazuh-ids (Ubuntu 24.04 LTS)
set -euo pipefail

sudo apt update
sudo apt install -y curl ethtool ansible python3-pip python3-winrm

# 1. Persistent promiscuous SPAN tap on CORP interface (ens34)
sudo tee /etc/systemd/system/suricata-tap.service > /dev/null << 'UNIT'
[Unit]
Description=Enable Promiscuous SPAN Tap on CORP Interface
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/sbin/ip link set ens34 promisc on up
ExecStart=/usr/sbin/ethtool -K ens34 gro off lro off
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
UNIT

sudo systemctl daemon-reload
sudo systemctl enable --now suricata-tap.service

# 2. Deploy pinned Wazuh 4.14 All-in-One stack
curl -sO https://packages.wazuh.com/4.14/wazuh-install.sh
sudo bash ./wazuh-install.sh -a -i

# 3. Tune OpenSearch JVM heap to 1.5 GB for 16 GB host lab stability
sudo sed -i 's/^-Xms.*/-Xms1536m/' /etc/wazuh-indexer/jvm.options
sudo sed -i 's/^-Xmx.*/-Xmx1536m/' /etc/wazuh-indexer/jvm.options
sudo systemctl restart wazuh-indexer

# 4. Freeze Wazuh APT repository to prevent unintended version drift
sudo sed -i "s/^deb /#deb /" /etc/apt/sources.list.d/wazuh.list
sudo apt update
