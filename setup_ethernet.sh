#!/bin/bash
# Quick Ethernet Setup for Raspberry Pi 5 + DCA1000

echo "=========================================="
echo "Raspberry Pi 5 Ethernet Setup"
echo "=========================================="
echo ""

# Check if running with sudo
if [ "$EUID" -ne 0 ]; then 
    echo "This script requires root privileges. Run with: sudo $0"
    exit 1
fi

# 1. Bring up ethernet interface
echo "1. Enabling eth0 interface..."
ip link set eth0 up
sleep 2
echo "✓ eth0 is up"
echo ""

# 2. Create/update netplan configuration
echo "2. Configuring static IP (192.168.33.30)..."
mkdir -p /etc/netplan

# Use a separate config file for eth0 to avoid interfering with wlan0
cat > /etc/netplan/99-eth0-static.yaml << 'EOF'
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      dhcp4: no
      addresses:
        - 192.168.33.30/24
      optional: true
EOF

# Set secure permissions
chmod 600 /etc/netplan/99-eth0-static.yaml

echo "✓ Netplan config created"
echo ""

# 3. Apply netplan (with error handling)
echo "3. Applying netplan configuration..."
netplan validate 2>/dev/null || echo "  ⚠ Netplan validation warning (non-critical)"
netplan apply 2>&1 | grep -v "WARNING" || true
sleep 2
echo "✓ Configuration applied"
echo ""

# 4. Verify IP
echo "4. Verifying IP configuration..."
# Try a few times as it might take a moment
for i in {1..5}; do
    CURRENT_IP=$(ip addr show eth0 2>/dev/null | grep "inet " | awk '{print $2}' | cut -d'/' -f1)
    if [ ! -z "$CURRENT_IP" ]; then
        break
    fi
    echo "  Attempt $i: Waiting for IP assignment..."
    sleep 1
done

echo "   Current IP: $CURRENT_IP"
if [ "$CURRENT_IP" == "192.168.33.30" ]; then
    echo "✓ IP correctly set to 192.168.33.30"
else
    if [ -z "$CURRENT_IP" ]; then
        echo "⚠ No IP assigned yet - may need manual intervention"
        echo "  Try: sudo ip addr add 192.168.33.30/24 dev eth0"
    else
        echo "⚠ IP is $CURRENT_IP (expected 192.168.33.30)"
        echo "  Check: cat /etc/netplan/99-eth0-static.yaml"
    fi
fi
echo ""

# 5. Test connectivity
echo "5. Testing connectivity to DCA1000..."
if ping -c 1 -W 2 192.168.33.180 &>/dev/null; then
    echo "✓ Successfully pinged DCA1000 at 192.168.33.180"
else
    echo "⚠ Cannot ping DCA1000 yet"
    echo "  → Check if DCA1000 is powered on and connected"
    echo "  → Verify DCA1000 is set to IP 192.168.33.180"
fi
echo ""

# 6. Configure firewall if needed
if command -v ufw &>/dev/null; then
    if sudo ufw status | grep -q "active"; then
        echo "6. Configuring firewall..."
        ufw allow from 192.168.33.180 to any port 4096
        ufw allow from 192.168.33.180 to any port 4098
        echo "✓ Firewall rules configured"
    fi
fi
echo ""

# 7. Socket buffer tuning
echo "7. Optimizing network buffers for radar data..."
cat >> /etc/sysctl.conf << 'EOF'

# DCA1000 UDP Buffer Optimization
net.core.rmem_max=134217728
net.core.rmem_default=134217728
net.core.wmem_max=134217728
net.core.wmem_default=134217728
EOF

sysctl -p > /dev/null
echo "✓ Network buffers optimized"
echo ""

echo "=========================================="
echo "Setup Complete!"
echo "=========================================="
echo ""
echo "Network Configuration:"
echo "  Raspberry Pi: 192.168.33.30"
echo "  DCA1000:      192.168.33.180"
echo "  Netmask:      255.255.255.0"
echo ""
echo "Next steps:"
echo "  1. Verify physical connection with: ping 192.168.33.180"
echo "  2. Run diagnostics: ./diagnose_ethernet.sh"
echo "  3. Ready to use: roslaunch mmWave radar_rd_fft_viz.launch"
echo ""
