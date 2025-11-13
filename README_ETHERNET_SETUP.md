# Raspberry Pi 5 + IWR1443 + DCA1000 Complete Setup Guide

## ⚡ Quick Start (5 minutes)

### 1. Automatic Setup
```bash
cd ~/rosattempt
sudo ./setup_ethernet.sh
./diagnose_ethernet.sh
```

### 2. Verify Everything Works
```bash
# Check all systems ready
ping 192.168.33.180        # Should work
./diagnose_ethernet.sh     # Should all pass

# Connect hardware
# - USB: IWR1443 → RPi (serial control + data)
# - Ethernet: DCA1000 ↔ RPi (radar data streaming)
```

### 3. Run ROS Node
```bash
cd ~/rosattempt
source devel/setup.bash
roslaunch mmWave radar_rd_fft_viz.launch xwr_cmd_tty:=/dev/ttyACM0 xwr_radar_cfg:=14xx/indoor_human_rcs
```

---

## 📋 Network Configuration Summary

| Component | IP Address | Port | Purpose |
|-----------|-----------|------|---------|
| **Raspberry Pi 5** | `192.168.33.30` | 4096 | Command socket |
| | | 4098 | Data socket |
| **DCA1000 EVM** | `192.168.33.180` | 4096 | Receives commands |
| | | 4098 | Sends radar data |

---

## 🔧 Step-by-Step Setup

### Step 1: Physical Connections
```
Raspberry Pi 5:
├── Ethernet Port → [DCA1000 Ethernet]
├── USB (ttyACM0) → [IWR1443 Command Port]
└── USB (ttyACM1) → [IWR1443 Data Port]

DCA1000:
├── Ethernet → [RPi Ethernet]
└── LVDS/Debug Port → [IWR1443]
```

### Step 2: Verify USB Serial Ports
```bash
# Check IWR1443 is recognized
ls -la /dev/ttyACM*

# Expected:
# crw-rw---- 1 root dialout /dev/ttyACM0  (command)
# crw-rw---- 1 root dialout /dev/ttyACM1  (data)

# If not found, check dmesg
dmesg | tail -20
```

### Step 3: Configure Ethernet
```bash
# Option A: Automatic (recommended)
sudo ~/rosattempt/setup_ethernet.sh

# Option B: Manual
sudo nano /etc/netplan/01-netcfg.yaml
# Add configuration (see ETHERNET_SETUP.md)
sudo netplan apply
```

### Step 4: Test Network
```bash
# Run diagnostics
~/rosattempt/diagnose_ethernet.sh

# Manual checks
ping 192.168.33.180           # Should respond
ethtool eth0                  # Should show 1000Mb/s
ip addr show eth0             # Should show 192.168.33.30/24
```

### Step 5: Configure DCA1000
```
Ensure DCA1000 is set to:
- IP Address: 192.168.33.180
- Netmask: 255.255.255.0
- Connected to RPi via Ethernet

(Configure via DCA1000's web interface or serial port)
```

### Step 6: Build and Run
```bash
cd ~/rosattempt
catkin_make

source devel/setup.bash

# Run the node
roslaunch mmWave radar_rd_fft_viz.launch \
    xwr_cmd_tty:=/dev/ttyACM0 \
    xwr_radar_cfg:=14xx/indoor_human_rcs
```

---

## 📂 Files Created

| File | Purpose |
|------|---------|
| `setup_ethernet.sh` | Automated network setup script |
| `diagnose_ethernet.sh` | Network diagnostics and troubleshooting |
| `ETHERNET_SETUP.md` | Detailed ethernet configuration guide |
| `ETHERNET_RPi_TROUBLESHOOTING.md` | RPi-specific troubleshooting |
| `IWR1443_SETUP.md` | (optional) IWR1443 specific setup |

---

## 🔍 Troubleshooting Quick Reference

### "Cannot ping DCA1000"
```bash
# 1. Check ethernet is up
ip link show eth0

# 2. Bring up if down
sudo ip link set eth0 up

# 3. Verify IP
ip addr show eth0  # Should show 192.168.33.30/24

# 4. Check cable connection physically

# 5. Power cycle DCA1000
```

### "Serial port not found"
```bash
# Check with dmesg
dmesg | grep -i usb

# List all tty devices
ls -la /dev/tty* | grep ACM

# May need to add user to dialout group
sudo usermod -a -G dialout $USER
# Then log out and back in
```

### "Network drops after reboot"
```bash
# Verify netplan config is persistent
cat /etc/netplan/01-netcfg.yaml

# Reapply
sudo netplan apply

# Check after reboot
sudo reboot
ip addr show eth0  # After reboot
```

### "ROS node won't start"
```bash
# 1. Check serial ports accessible
ls -la /dev/ttyACM0 /dev/ttyACM1

# 2. Check network connectivity
ping 192.168.33.180

# 3. Check ROS environment
echo $ROS_DISTRO
echo $ROS_PACKAGE_PATH

# 4. Verify IWR configuration file exists
ls ~/rosattempt/src/iwr_raw_rosnode/mmWave/scripts/configs/14xx/

# 5. Check ROS logs
cat ~/.ros/log/latest/xwr1xxx*/stdout
```

---

## 🚀 Expected Behavior

### When Everything Works:
1. ✅ `ping 192.168.33.180` responds with ~1-2ms latency
2. ✅ `./diagnose_ethernet.sh` shows all PASS
3. ✅ ROS node starts without connection errors
4. ✅ Radar data streams to `/radar_data` topic
5. ✅ FFT visualization shows radar returns

### ROS Node Output (Success):
```
[INFO] Setting up DCA1000 and configuring IWR1443...
[INFO] DCA1000 connected
[INFO] IWR1443 configured with 14xx/indoor_human_rcs.cfg
[INFO] Starting data capture...
```

---

## 📝 Advanced Configuration

### Custom Radar Config
```bash
# Create custom config
nano ~/rosattempt/src/iwr_raw_rosnode/mmWave/scripts/configs/14xx/my_custom.cfg

# Use custom config
roslaunch mmWave radar_rd_fft_viz.launch xwr_radar_cfg:=14xx/my_custom
```

### Performance Optimization
```bash
# Increase network buffers for high-speed streams
sudo bash << 'EOF'
echo "net.core.rmem_max=134217728" >> /etc/sysctl.conf
echo "net.core.wmem_max=134217728" >> /etc/sysctl.conf
sysctl -p
EOF

# Check network latency under load
mtr -c 100 192.168.33.180
```

### Logging and Monitoring
```bash
# Monitor ROS topics
rostopic list
rostopic hz /radar_data

# Record bag file
rosbag record -a -O ~/radar_capture.bag

# Playback
rosbag play ~/radar_capture.bag
```

---

## ❓ FAQ

**Q: Do I need both USB ports?**
A: Yes. ACM0 is for configuration commands, ACM1 is for the radar data stream via DCA1000.

**Q: Can I use WiFi instead of Ethernet?**
A: Not recommended. Radar data rates (~600 MB/s) need Gigabit Ethernet's reliability and low latency.

**Q: What if my DCA1000 has a different IP?**
A: Update all references from `192.168.33.180` to your DCA1000's IP. Also update `mmWave_class_noQt.py`.

**Q: Why Ubuntu 25.10 on RPi instead of Raspberry Pi OS?**
A: More recent software stack, ROS support, and server-oriented design.

**Q: How do I know if radar is actually working?**
A: Check the FFT visualization node (`fft_viz.py`) or monitor the `/radar_data` ROS topic.

---

## 🔗 Related Documentation

- [ETHERNET_SETUP.md](ETHERNET_SETUP.md) - Complete network setup guide
- [ETHERNET_RPi_TROUBLESHOOTING.md](ETHERNET_RPi_TROUBLESHOOTING.md) - Detailed troubleshooting
- [README.md](src/iwr_raw_rosnode/README.md) - Project overview
- [DCA1000 User Guide](https://www.ti.com) - Hardware documentation

---

## 📞 Support

If issues persist:

1. **Run full diagnostics:**
   ```bash
   ./diagnose_ethernet.sh > /tmp/diag.log 2>&1
   cat /tmp/diag.log
   ```

2. **Check system logs:**
   ```bash
   dmesg | tail -50
   journalctl -xe
   ```

3. **Verify hardware:**
   - Physical connections (USB, Ethernet)
   - Power supplies (RPi, DCA1000, IWR1443)
   - Cable quality

---

**Last Updated:** November 13, 2025  
**Platform:** Raspberry Pi 5 + Ubuntu 25.10  
**Hardware:** IWR1443 + DCA1000 EVM
