#!/usr/bin/env bash
set -euo pipefail

# --------------- Initial settings ----------------
DEBIAN_FRONTEND=noninteractive
export DEBIAN_FRONTEND

echo "Starting to install network tools — this may take several minutes..."

sudo apt update
sudo apt -y upgrade

# --------------- Basic network management tools ----------------
sudo apt install -y --no-install-recommends \
  net-tools iproute2 traceroute mtr dnsutils nmap tcpdump ethtool iputils-ping curl wget telnet

# --------------- Network analysis and security (other than Wireshark) ----------------
sudo apt install -y --no-install-recommends \
  tshark nmap masscan netcat-openbsd hping3 ssldump

# --------------- Performance monitoring and testing ----------------
sudo apt install -y --no-install-recommends \
  iperf3 bmon iftop nload vnstat speedtest-cli

# --------------- Ethical testing ----------------
sudo apt install -y --no-install-recommends \
  aircrack-ng hydra john whois nikto

# --------------- Management and scripting ----------------
sudo apt install -y --no-install-recommends \
  tmux htop sysstat jq python3-pip git

# --------------- VPN / Firewall / Security ----------------
sudo apt install -y --no-install-recommends \
  openvpn strongswan wireguard iptables nftables fail2ban

# --------------- Cleanup and version information ----------------
sudo apt -y autoremove
sudo apt -y clean

echo "The packages are installed."

# --------------- tcpdump access settings for non-root execution ---------------
# Check the tcpdump path
TCPDUMP_PATH=$(command -v tcpdump || true)
if [ -n "$TCPDUMP_PATH" ]; then
  echo "Path tcpdump: $TCPDUMP_PATH"
  # Requires libcap2-bin for setcap
  sudo apt install -y libcap2-bin || true
  echo "Giving tcpdump the capability to run without sudo (setcap)..."
  sudo setcap cap_net_raw,cap_net_admin=eip "$TCPDUMP_PATH" || true
else
  echo "tcpdump is not installed or not found."
fi

# --------------- Install some useful Python packages ----------------
python3 -m pip install --upgrade pip setuptools wheel || true
python3 -m pip install --user scapy mitmproxy requests

echo "Python packages installed (scapy, mitmproxy)."

# --------------- Show summary of versions and accesses ----------------
echo
echo "-------------------------- Version Summary --------------------------"
echo -n "nmap: " && nmap --version | head -n1 || true
echo -n "tcpdump: " && tcpdump --version 2>/dev/null | head -n1 || true
echo -n "iperf3: " && iperf3 --version 2>/dev/null | head -n1 || true
echo -n "masscan: " && masscan --version 2>/dev/null | head -n1 || true
echo -n "aircrack-ng: " && aircrack-ng --help 2>/dev/null | head -n1 || true
echo -n "hydra: " && hydra -h 2>/dev/null | head -n1 || true
echo -n "scapy: " && python3 -c "import scapy; print('scapy', scapy.__version__)" 2>/dev/null || true
echo
echo "Done — follow the review and testing of each tool in the output."
