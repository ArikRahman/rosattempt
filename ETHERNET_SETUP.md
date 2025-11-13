# Ethernet Setup Guide for Raspberry Pi 5 + DCA1000

## Network Configuration Overview

Your setup requires a dedicated Ethernet connection between:
- **Raspberry Pi 5**: `192.168.33.30` (host PC)
- **DCA1000 EVM**: `192.168.33.180` (capture device)

## Step 1: Identify Your Ethernet Interface

```bash
# List all network interfaces
ip link show

# Or use older method
ifconfig
```

On Raspberry Pi 5, typical Ethernet interfaces are:
- `eth0` - Built-in Gigabit Ethernet port

## Step 2: Configure Static IP Address

You need to configure netplan or dhcpcd for Ubuntu 25.10 on RPi.

### Option A: Using Netplan (Recommended for Ubuntu)

1. **Find your config file:**
```bash
ls /etc/netplan/
# Usually something like: 01-netcfg.yaml
```

2. **Create/Edit the netplan config:**
```bash
sudo nano /etc/netplan/01-netcfg.yaml
```

3. **Add this configuration:**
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

4. **Apply the configuration:**
```bash
sudo netplan apply
```

### Option B: Using dhcpcd (Alternative)

1. **Edit dhcpcd configuration:**
```bash
sudo nano /etc/dhcpcd.conf
```

2. **Add this at the end:**
```
interface eth0
static ip_address=192.168.33.30/24
```

3. **Restart the service:**
```bash
sudo systemctl restart dhcpcd
```

## Step 3: Verify IP Configuration

```bash
# Check if eth0 has the correct IP
ip addr show eth0

# Should show something like:
# inet 192.168.33.30/24 brd 192.168.33.255 scope global eth0
```

## Step 4: Test Connectivity to DCA1000

```bash
# Ping the DCA1000
ping 192.168.33.180

# Expected output:
# PING 192.168.33.180 (192.168.33.180) 56(84) bytes of data.
# 64 bytes from 192.168.33.180: icmp_seq=1 ttl=255 time=X.XXX ms

# Check network routing
ip route show
# Should show: 192.168.33.0/24 dev eth0 proto kernel scope link src 192.168.33.30
```

## Step 5: Verify Network Speed and MTU

```bash
# Check MTU (should be 1500)
ip link show eth0 | grep mtu

# Check connection quality
ethtool eth0

# Monitor real-time traffic
iftop -i eth0
# Install if needed: sudo apt install iftop
```

## Step 6: Configure DCA1000 (Hardware Side)

1. **Connect DCA1000 Ethernet port directly to Raspberry Pi**
2. **Set DCA1000 to static IP mode:**
   - Use the DCA1000 GUI on a Windows PC (if available)
   - Or connect via serial to set: `192.168.33.180/24`

## Step 7: Firewall Rules (if needed)

```bash
# Check if UFW is enabled
sudo ufw status

# If enabled, allow UDP traffic on port 4096 and 4098
sudo ufw allow from 192.168.33.180 to any port 4096
sudo ufw allow from 192.168.33.180 to any port 4098

# Or more broadly (less secure):
sudo ufw allow in on eth0
```

## Step 8: Verify Connection Before Running ROS

```bash
# Test UDP communication setup
python3 << 'EOF'
import socket
import time

# Test command socket
cmd_socket = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
cmd_socket.bind(("192.168.33.30", 4096))
cmd_socket.settimeout(2)

# Test data socket
data_socket = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
data_socket.bind(("192.168.33.30", 4098))
data_socket.settimeout(2)

print("✓ Command socket bound to 192.168.33.30:4096")
print("✓ Data socket bound to 192.168.33.30:4098")

# Try to reach DCA1000
try:
    cmd_socket.sendto(b"TEST", ("192.168.33.180", 4096))
    print("✓ Can reach DCA1000 at 192.168.33.180:4096")
except Exception as e:
    print("✗ Cannot reach DCA1000:", e)

cmd_socket.close()
data_socket.close()
EOF
```

## Step 9: Make Network Configuration Persistent

```bash
# For Netplan (Ubuntu)
sudo netplan apply

# Verify it persists after reboot
sudo reboot

# After reboot, check:
ip addr show eth0
```

## Troubleshooting

### Cannot ping DCA1000

```bash
# 1. Check interface is up
ip link show eth0
# Should show: "state UP"

# If down:
sudo ip link set eth0 up

# 2. Check routing table
route -n
# Should have: 192.168.33.0 via 192.168.33.0 Mask 255.255.255.0

# 3. Check for broadcast
sudo tcpdump -i eth0 -n

# 4. Direct connection test
sudo arp-scan -l
# Should show DCA1000 MAC address
```

### Intermittent Connection Loss

```bash
# Check for packet loss
mtr -c 100 192.168.33.180

# Monitor network errors
watch -n 1 'ip -s link show eth0'

# Check cable quality
ethtool -t eth0 online
```

### Wrong IP Configuration Persists

```bash
# Clear old netplan configs
sudo rm /etc/netplan/*

# Create fresh config
sudo nano /etc/netplan/01-netcfg.yaml

# Apply:
sudo netplan apply

# Verify
ip addr show eth0
```

## Performance Tuning for Radar Data

For high-speed UDP data (radar streams), consider:

```bash
# Increase socket buffer sizes
sudo bash << 'EOF'
echo "net.core.rmem_max=134217728" >> /etc/sysctl.conf
echo "net.core.rmem_default=134217728" >> /etc/sysctl.conf
echo "net.core.wmem_max=134217728" >> /etc/sysctl.conf
echo "net.core.wmem_default=134217728" >> /etc/sysctl.conf
EOF

# Apply
sudo sysctl -p
```

## Quick Verification Checklist

- [ ] Ethernet cable connected
- [ ] Pi has IP: `192.168.33.30`
- [ ] Can ping `192.168.33.180`
- [ ] No firewall blocking ports 4096, 4098
- [ ] DCA1000 configured to `192.168.33.180`
- [ ] Network config persists after reboot
- [ ] Both UDP sockets can bind successfully
