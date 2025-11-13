# Quick Reference Card - RPi5 + IWR1443 + DCA1000

## 🚀 One-Command Setup

```bash
cd ~/rosattempt && sudo ./setup_ethernet.sh && ./verify_setup.sh
```

## 🔗 Connection Diagram

```
┌─────────────────────────────────────────────────────────┐
│                   Raspberry Pi 5                         │
│  IP: 192.168.33.30                                      │
│  - eth0 (Gigabit Ethernet)                              │
│  - ttyACM0 (USB Serial - Command)                       │
│  - ttyACM1 (USB Serial - Data)                          │
└──────────────────────────────────────────────────────────┘
            ↓                                   ↓
    ┌───────────────┐              ┌──────────────────┐
    │  IWR1443      │              │  DCA1000 EVM     │
    │ Command Port  │              │ IP: 192.168.33.180
    │     ↓         │              │                   │
    │ (Via USB)     │  ←Ethernet→  │ (Radar Data)     │
    └───────────────┘              └──────────────────┘
```

## 📋 Network Configuration

| Setting | Value |
|---------|-------|
| **Pi IP** | `192.168.33.30` |
| **DCA1000 IP** | `192.168.33.180` |
| **Netmask** | `255.255.255.0` |
| **Command Port** | `4096 (UDP)` |
| **Data Port** | `4098 (UDP)` |
| **Connection** | Direct Ethernet (no switch) |

## ⚡ Command Cheat Sheet

### Setup
```bash
sudo ./setup_ethernet.sh        # Auto-configure network
./verify_setup.sh               # Check everything works
./diagnose_ethernet.sh          # Detailed network diagnostics
```

### Networking
```bash
ip addr show eth0               # Check IP
ping 192.168.33.180             # Test DCA1000
ethtool eth0                    # Check link status
route -n                        # View routing table
```

### Serial
```bash
ls -la /dev/ttyACM*             # Check IWR1443 ports
dmesg | grep -i USB             # Check USB connection
```

### ROS
```bash
source ~/rosattempt/devel/setup.bash
roslaunch mmWave radar_rd_fft_viz.launch xwr_cmd_tty:=/dev/ttyACM0 xwr_radar_cfg:=14xx/indoor_human_rcs
```

## ✅ Verification Checklist

- [ ] Ethernet cable connected (Pi ↔ DCA1000)
- [ ] `ping 192.168.33.180` works
- [ ] `/dev/ttyACM0` and `/dev/ttyACM1` exist
- [ ] `./verify_setup.sh` shows all PASS
- [ ] DCA1000 powered on with IP `192.168.33.180`
- [ ] IWR1443 connected via USB
- [ ] `source ~/rosattempt/devel/setup.bash` runs without errors
- [ ] `roslaunch` command starts without connection errors

## 🔴 Quick Fixes

| Problem | Fix |
|---------|-----|
| No ethernet | `sudo ip link set eth0 up` |
| Wrong IP | `sudo netplan apply` (after editing config) |
| Can't ping DCA1000 | Check cable, verify DCA1000 IP |
| No USB ports | Check USB cable, run `dmesg \| tail -20` |
| Permission denied | `sudo usermod -a -G dialout $USER` + logout/login |
| ROS won't start | Run `./verify_setup.sh` to identify issue |

## 📁 Key Files

| File | Purpose |
|------|---------|
| `setup_ethernet.sh` | Auto-configure network |
| `diagnose_ethernet.sh` | Network diagnostics |
| `verify_setup.sh` | Complete system verification |
| `README_ETHERNET_SETUP.md` | Full setup guide |
| `ETHERNET_SETUP.md` | Detailed network config |
| `ETHERNET_RPi_TROUBLESHOOTING.md` | Troubleshooting guide |

## 🔌 Serial Port Mapping

```
IWR1443 (when connected via USB):
├── /dev/ttyACM0 → Command Interface (serial config)
└── /dev/ttyACM1 → Data Interface (via DCA1000)

Connection:
IWR1443 USB-A → USB-C → RPi USB-C (must support two connections)
```

## 📊 Expected Performance

- **Ping Latency**: 1-2 ms
- **UDP Throughput**: >600 MB/s (Gigabit Ethernet)
- **Ethernet Speed**: 1000 Mb/s
- **MTU**: 1500 bytes

## 🌐 Network Troubleshooting One-Liner

```bash
echo "IP: $(ip addr show eth0 | grep inet | awk '{print $2}')"; \
echo "Ping: $(ping -c 1 192.168.33.180 | grep time | awk '{print $7}')"; \
echo "Route: $(route -n | grep 192.168.33)"; \
echo "Ports: $(netstat -ul | grep 4096)"; \
echo "Link: $(ethtool eth0 | grep Speed)"
```

## 📞 Support Decision Tree

```
Is DCA1000 reachable (ping works)?
├─ NO → Check ethernet cable, power, IP configuration
│       Run: sudo ./setup_ethernet.sh
└─ YES → Move forward

Are serial ports detected?
├─ NO → Check USB cable, run: dmesg | grep USB
│       Try different USB port
└─ YES → Move forward

Does ./verify_setup.sh pass?
├─ NO → Fix individual issues shown
│       Read: ETHERNET_RPi_TROUBLESHOOTING.md
└─ YES → System ready

Can you run roslaunch?
├─ NO → Check ROS is sourced, package built
│       Run: catkin_make, source devel/setup.bash
└─ YES → Success! ✓
```

## 📝 Configuration Files

```yaml
# /etc/netplan/01-netcfg.yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: no
      addresses:
        - 192.168.33.30/24
      optional: true
```

## 🔄 Reboot Persistence Verification

```bash
# Before reboot
ip addr show eth0

# Reboot
sudo reboot

# After reboot (verify IP persists)
ip addr show eth0
# Should show: inet 192.168.33.30/24
```

## 🎯 Next Steps After Successful Setup

1. **Explore ROS Topics**
   ```bash
   rostopic list
   rostopic hz /radar_data
   ```

2. **Record Raw Data**
   ```bash
   rosbag record -a
   ```

3. **Analyze Radar Output**
   - Check FFT visualization
   - Monitor data rate
   - Verify frame completeness

4. **Tune Configuration**
   - Edit `14xx/*.cfg` for different scenarios
   - Adjust range, velocity, resolution as needed

---

**Created:** November 13, 2025  
**Platform:** Raspberry Pi 5 + Ubuntu 25.10  
**Hardware:** IWR1443 + DCA1000 EVM
