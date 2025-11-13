# Raspberry Pi 5 + Ubuntu 25.10 Network Troubleshooting

## Quick Start Commands

### 1. Run Full Setup (Automated)
```bash
cd ~/rosattempt
sudo ./setup_ethernet.sh
```

### 2. Run Diagnostics (Check Current State)
```bash
cd ~/rosattempt
./diagnose_ethernet.sh
```

## Manual Configuration Steps

### Step 1: Check Ethernet Hardware
```bash
# List network interfaces
ip link show

# Example output for RPi 5:
# 1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536
# 2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500
#    link/ether dc:a6:32:xx:xx:xx brd ff:ff:ff:ff:ff:ff
```

### Step 2: Enable Ethernet (if down)
```bash
sudo ip link set eth0 up
```

### Step 3: Assign Static IP

**Option A: Netplan (Recommended for Ubuntu 25.10)**
```bash
sudo nano /etc/netplan/01-netcfg.yaml
```

Paste this content:
```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: no
      addresses:
        - 192.168.33.30/24
      optional: true
```

Apply changes:
```bash
sudo netplan apply
```

**Option B: netplan with DHCP fallback**
```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: no
      addresses:
        - 192.168.33.30/24
      dhcp4-overrides:
        use-dns: no
        use-ntp: no
```

### Step 4: Verify Configuration
```bash
# Check IP is set
ip addr show eth0

# Check routing
ip route show

# Expected output:
# inet 192.168.33.30/24 brd 192.168.33.255 scope global eth0
# 192.168.33.0/24 dev eth0 proto kernel scope link src 192.168.33.30
```

### Step 5: Test Connectivity
```bash
# Ping DCA1000
ping -c 5 192.168.33.180

# Check DCA1000 MAC address
sudo arp 192.168.33.180

# Expected output shows TI device MAC
# 192.168.33.180 (192.168.33.180) -- [ether] 00:12:34:56:78:9A [ether] on eth0
```

## Raspberry Pi Specific Notes

### Ubuntu 25.10 on RPi 5
- Uses **netplan** for network management (not `/etc/network/interfaces`)
- Ethernet is typically `eth0` (Gigabit)
- May use either `cloud-init` or `systemd-networkd` as backend

### Check Your Network Backend
```bash
# See which backend netplan uses
cat /etc/netplan/*.yaml | grep renderer

# If not specified, netplan auto-detects (usually systemd)
```

### If Using Cloud-init (overrides netplan)
```bash
# Disable cloud-init networking
sudo nano /etc/cloud/cloud.cfg

# Add or modify:
network:
  config: disabled
```

Then reapply netplan:
```bash
sudo netplan apply
```

## Network Persistence After Reboot

### Verify Configuration Persists
```bash
# 1. Check config file exists
ls -la /etc/netplan/

# 2. Test reboot
sudo reboot

# 3. After reboot, verify IP:
ip addr show eth0
```

### If IP Resets After Reboot
```bash
# Might be using DHCP. Check for:
sudo systemctl status systemd-networkd

# Or if using older dhcpcd:
sudo systemctl status dhcpcd
```

## Connection Drops / Intermittent Issues

### Check Link Quality
```bash
# Monitor real-time status
watch -n 1 'ethtool eth0'

# Check for errors/dropped packets
ip -s link show eth0

# Monitor continuously
watch -n 1 'ip -s link show eth0'
```

### Increase Buffer Sizes (for high-speed radar data)
```bash
sudo bash << 'EOF'
cat >> /etc/sysctl.conf << 'SYSCTL'

# Network buffer sizes for DCA1000 UDP streams
net.core.rmem_max=134217728
net.core.rmem_default=134217728
net.core.wmem_max=134217728
net.core.wmem_default=134217728

# Increase backlog for high throughput
net.ipv4.tcp_max_syn_backlog=4096
SYSCTL

sysctl -p
EOF
```

### Enable Jumbo Frames (optional, if cable supports)
```bash
# Check current MTU
ip link show eth0 | grep mtu

# Set jumbo frames (9000 bytes)
sudo ip link set eth0 mtu 9000

# Verify
ip link show eth0

# Make persistent:
cat >> /etc/netplan/01-netcfg.yaml << 'EOF'
      mtu: 9000
EOF

sudo netplan apply
```

## DCA1000 Configuration

### Set DCA1000 Static IP (Hardware Configuration)

**Via Serial Connection (if you have access):**
```bash
# Connect to DCA1000 serial port
minicom -D /dev/ttyUSB0 -b 115200

# Commands (may vary by firmware):
# ip 192.168.33.180 255.255.255.0
# save
```

**Via Web Interface:**
- Power on DCA1000 with Ethernet connected
- Find its current IP with: `sudo arp-scan -l`
- Access web interface at `http://<dca-current-ip>`
- Set static IP to `192.168.33.180`

### Verify DCA1000 MAC Address
```bash
# See devices on network
sudo arp-scan -l

# Should show:
# 192.168.33.180  00:12:XX:XX:XX:XX       TI (or similar)
```

## Firewall Configuration

### If Using UFW
```bash
# Check status
sudo ufw status

# If active, allow DCA1000
sudo ufw allow from 192.168.33.180 to any port 4096
sudo ufw allow from 192.168.33.180 to any port 4098

# Or allow entire subnet
sudo ufw allow from 192.168.33.0/24
```

### Check Connection Before Running ROS
```bash
python3 << 'EOF'
import socket
import struct

# Try to bind both ports
try:
    s1 = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s1.bind(("192.168.33.30", 4096))
    print("✓ Port 4096 available")
    s1.close()
    
    s2 = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s2.bind(("192.168.33.30", 4098))
    print("✓ Port 4098 available")
    s2.close()
    
    # Try to reach DCA1000
    s3 = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s3.settimeout(1)
    s3.sendto(b"PING", ("192.168.33.180", 4096))
    print("✓ Can reach DCA1000 at 192.168.33.180")
    
except Exception as e:
    print(f"✗ Error: {e}")
EOF
```

## Performance Tuning for DCA1000

### Network Optimization for Radar Streams
```bash
# 1. Disable power management for ethernet
sudo ethtool -s eth0 wol d

# 2. Set receive coalescing (reduces CPU load)
sudo ethtool -C eth0 rx-usecs 0 rx-frames 0

# 3. Check settings
sudo ethtool -c eth0
```

## Common Issues and Solutions

| Issue | Solution |
|-------|----------|
| No ethernet interface | Update RPi firmware: `sudo rpi-update` |
| DHCP keeps overriding static IP | Disable cloud-init: set `network: {config: disabled}` |
| Connection drops under load | Increase buffer sizes (see above) |
| Cannot bind to port 4096/4098 | Check port not in use: `sudo netstat -tulpn \| grep 4096` |
| Slow connection | Check with `ethtool eth0`, should show 1000Mb/s |
| Cannot reach DCA1000 | Verify IP with `ping 192.168.33.180` and `arp` |

## Full Diagnostic Output

```bash
# Capture full diagnostics for troubleshooting
bash -x ~/rosattempt/diagnose_ethernet.sh > ~/ethernet_diag.log 2>&1

# Review the log
cat ~/ethernet_diag.log
```

## References

- [Netplan Documentation](https://netplan.io/)
- [Ubuntu Server Documentation](https://ubuntu.com/server/docs)
- [Raspberry Pi 5 Specs](https://www.raspberrypi.com/products/raspberry-pi-5/)
- DCA1000 User Guide (check TI's website)
