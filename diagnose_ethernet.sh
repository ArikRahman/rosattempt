#!/bin/bash
# Ethernet Connectivity Diagnostic Script for DCA1000
# Run this to verify your network setup

echo "=========================================="
echo "DCA1000 Ethernet Diagnostics"
echo "=========================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print status
print_status() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓ PASS${NC}: $2"
    else
        echo -e "${RED}✗ FAIL${NC}: $2"
    fi
}

# 1. Check Ethernet Interface
echo "1. Checking Ethernet Interfaces..."
if ip link show eth0 &>/dev/null; then
    print_status 0 "eth0 interface found"
    STATUS_ETH0=$(ip link show eth0 | grep -o "state [A-Z]*" | awk '{print $2}')
    if [ "$STATUS_ETH0" == "UP" ]; then
        print_status 0 "eth0 is UP"
    else
        print_status 1 "eth0 is $STATUS_ETH0 (should be UP)"
    fi
else
    print_status 1 "eth0 interface not found"
fi
echo ""

# 2. Check IP Configuration
echo "2. Checking IP Configuration..."
PI_IP=$(ip addr show eth0 2>/dev/null | grep "inet " | awk '{print $2}' | cut -d'/' -f1)
if [ -z "$PI_IP" ]; then
    print_status 1 "No IP address assigned to eth0"
else
    if [ "$PI_IP" == "192.168.33.30" ]; then
        print_status 0 "Correct IP: $PI_IP"
    else
        print_status 1 "Wrong IP: $PI_IP (should be 192.168.33.30)"
    fi
fi
echo ""

# 3. Check Ping to DCA1000
echo "3. Testing Connectivity to DCA1000..."
if ping -c 1 -W 2 192.168.33.180 &>/dev/null; then
    print_status 0 "Can ping DCA1000 (192.168.33.180)"
else
    print_status 1 "Cannot ping DCA1000 (192.168.33.180)"
    echo "    → Check cable connection and DCA1000 configuration"
fi
echo ""

# 4. Check Network Routes
echo "4. Checking Network Routes..."
if route -n | grep -q "192.168.33.0.*eth0"; then
    print_status 0 "Correct route to 192.168.33.0/24 via eth0"
else
    print_status 1 "No route to 192.168.33.0/24 via eth0"
fi
echo ""

# 5. Check UDP Ports
echo "5. Testing UDP Socket Binding..."
python3 << 'PYSCRIPT'
import socket
import sys

try:
    # Command socket
    cmd_sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    cmd_sock.bind(("192.168.33.30", 4096))
    print("\033[0;32m✓ PASS\033[0m: Command socket (4096) bindable")
    cmd_sock.close()
except Exception as e:
    print(f"\033[0;31m✗ FAIL\033[0m: Command socket (4096) error: {e}")

try:
    # Data socket
    data_sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    data_sock.bind(("192.168.33.30", 4098))
    print("\033[0;32m✓ PASS\033[0m: Data socket (4098) bindable")
    data_sock.close()
except Exception as e:
    print(f"\033[0;31m✗ FAIL\033[0m: Data socket (4098) error: {e}")
PYSCRIPT
echo ""

# 6. Check Firewall
echo "6. Checking Firewall Status..."
if command -v ufw &>/dev/null; then
    FW_STATUS=$(sudo ufw status 2>/dev/null | grep -o "Status:.*" || echo "Status: unknown")
    print_status 0 "UFW found: $FW_STATUS"
    if sudo ufw status | grep -q "192.168.33.180"; then
        print_status 0 "DCA1000 IP is in firewall rules"
    else
        echo "    → Consider adding: sudo ufw allow from 192.168.33.180"
    fi
else
    print_status 0 "UFW not installed (no firewall blocking)"
fi
echo ""

# 7. Check Network Performance
echo "7. Network Performance Metrics..."
MTU=$(ip link show eth0 | grep -o "mtu [0-9]*" | awk '{print $2}')
print_status 0 "MTU: $MTU (should be 1500)"

SPEED=$(ethtool eth0 2>/dev/null | grep -o "Speed: [0-9]*" | awk '{print $2}')
if [ ! -z "$SPEED" ]; then
    if [ "$SPEED" -ge 1000 ]; then
        print_status 0 "Link Speed: ${SPEED}Mb/s"
    else
        print_status 1 "Link Speed: ${SPEED}Mb/s (low speed detected)"
    fi
fi
echo ""

# 8. Check Netplan Configuration
echo "8. Checking Network Configuration Persistence..."
if [ -f /etc/netplan/01-netcfg.yaml ]; then
    if grep -q "192.168.33.30" /etc/netplan/01-netcfg.yaml; then
        print_status 0 "Netplan config contains 192.168.33.30"
    else
        print_status 1 "Netplan config does not contain 192.168.33.30"
    fi
elif [ -f /etc/dhcpcd.conf ]; then
    if grep -q "192.168.33.30" /etc/dhcpcd.conf; then
        print_status 0 "dhcpcd config contains 192.168.33.30"
    else
        print_status 1 "dhcpcd config does not contain 192.168.33.30"
    fi
else
    print_status 1 "No network config file found"
fi
echo ""

# Summary
echo "=========================================="
echo "Diagnostics Complete"
echo "=========================================="
echo ""
echo "Next steps if tests fail:"
echo "  1. Check physical Ethernet cable connection"
echo "  2. Verify DCA1000 is powered on and set to 192.168.33.180"
echo "  3. Run: sudo ip link set eth0 up"
echo "  4. Configure IP: sudo nano /etc/netplan/01-netcfg.yaml"
echo "  5. Apply: sudo netplan apply"
echo "  6. See ETHERNET_SETUP.md for detailed instructions"
echo ""
