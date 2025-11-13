# 📡 IWR1443 + DCA1000 Setup - Complete Documentation

Created: November 13, 2025  
Platform: Raspberry Pi 5 + Ubuntu 25.10  
Hardware: IWR1443 + DCA1000 EVM

---

## 🚀 Start Here

### ⚡ Express Setup (5 minutes)
```bash
cd ~/rosattempt
sudo ./setup_ethernet.sh
./verify_setup.sh
```

### 📖 Full Documentation  
See **[README_ETHERNET_SETUP.md](README_ETHERNET_SETUP.md)** for complete step-by-step guide

### 🎯 Quick Reference
See **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** for command cheatsheet

---

## 📂 Documentation Files

### Setup & Automation
| File | Purpose | Use When |
|------|---------|----------|
| **setup_ethernet.sh** | Automated network configuration | First-time setup |
| **verify_setup.sh** | Complete system verification | After setup to confirm |
| **diagnose_ethernet.sh** | Network diagnostics & troubleshooting | Debugging connection issues |

### Documentation
| File | Purpose | Read For |
|------|---------|----------|
| **README_ETHERNET_SETUP.md** | 📌 **Main guide** - Overview & quick start | Overall understanding |
| **ETHERNET_SETUP.md** | Detailed network configuration steps | Step-by-step config |
| **ETHERNET_RPi_TROUBLESHOOTING.md** | RPi-specific troubleshooting guide | Solving problems |
| **QUICK_REFERENCE.md** | Command cheatsheet & decision tree | Quick lookups |

---

## ✅ Quick Setup Guide

### 1. **Run Automatic Setup**
```bash
sudo ~/rosattempt/setup_ethernet.sh
```
This configures:
- Static IP: `192.168.33.30`
- Netplan: `/etc/netplan/01-netcfg.yaml`
- Network buffers for high-speed data
- Firewall rules (if needed)

### 2. **Verify Everything**
```bash
~/rosattempt/verify_setup.sh
```
Checks:
- ✓ Ethernet connectivity
- ✓ Serial ports accessible
- ✓ ROS environment ready
- ✓ Python dependencies installed
- ✓ UDP sockets available

### 3. **Test Connection**
```bash
ping 192.168.33.180              # Should respond
~/rosattempt/diagnose_ethernet.sh # Should show all PASS
```

### 4. **Build & Run**
```bash
cd ~/rosattempt
catkin_make
source devel/setup.bash

roslaunch mmWave radar_rd_fft_viz.launch \
    xwr_cmd_tty:=/dev/ttyACM0 \
    xwr_radar_cfg:=14xx/indoor_human_rcs
```

---

## 🔌 Hardware Connection Map

```
Raspberry Pi 5
├── Ethernet: eth0 ──────────────→ DCA1000 Ethernet Port
│                                  (IP: 192.168.33.180)
│
├── USB: ttyACM0 ──→ IWR1443 Command Port (serial config)
│
└── USB: ttyACM1 ──→ DCA1000 LVDS Interface (radar data)
```

## 🌐 Network Setup

| Component | IP | Port | Purpose |
|-----------|----|----- |---------|
| Raspberry Pi | `192.168.33.30` | 4096 | Command receiver |
| | | 4098 | Radar data receiver |
| DCA1000 | `192.168.33.180` | 4096 | Receives commands |
| | | 4098 | Sends radar data |

---

## 🔍 Troubleshooting Quick Links

### Problem: Cannot ping DCA1000
→ See [ETHERNET_SETUP.md - Troubleshooting](ETHERNET_SETUP.md#troubleshooting)

### Problem: Serial ports not found
→ See [ETHERNET_RPi_TROUBLESHOOTING.md - Verify Ethernet Hardware](ETHERNET_RPi_TROUBLESHOOTING.md#step-1-check-ethernet-hardware)

### Problem: Network drops after reboot
→ See [ETHERNET_RPi_TROUBLESHOOTING.md - Persistence](ETHERNET_RPi_TROUBLESHOOTING.md#network-persistence-after-reboot)

### Problem: ROS node won't start
→ Run `./verify_setup.sh` to identify issue

---

## 📝 File Contents Summary

### setup_ethernet.sh
- Brings up eth0 interface
- Configures static IP (192.168.33.30)
- Applies netplan configuration
- Optimizes network buffers
- Sets up firewall rules

### verify_setup.sh
Comprehensive checks for:
- Network configuration
- Serial ports (IWR1443)
- ROS environment
- Python dependencies
- UDP socket availability
- Configuration persistence

### diagnose_ethernet.sh
Detailed diagnostics including:
- Interface status
- IP configuration
- Connectivity testing
- Firewall status
- Network performance metrics

### README_ETHERNET_SETUP.md (👈 Main Guide)
- ⚡ Quick start (5 min)
- 📋 Network summary table
- 🔧 Complete step-by-step setup
- 🔍 Troubleshooting reference
- 🚀 Expected behavior
- ❓ FAQ section

### ETHERNET_SETUP.md
- Network overview
- Static IP configuration (Netplan & dhcpcd options)
- Connectivity verification
- Speed and MTU checking
- Firewall configuration
- Python socket verification

### ETHERNET_RPi_TROUBLESHOOTING.md
- RPi5 specific notes
- Ubuntu 25.10 configuration
- Network backend detection
- Cloud-init configuration
- Connection quality monitoring
- DCA1000 IP configuration
- Performance tuning

### QUICK_REFERENCE.md
- One-command setup
- Connection diagram
- Network configuration table
- Command cheatsheet
- Verification checklist
- Quick fixes table
- Troubleshooting decision tree

---

## 🎯 Success Criteria

Your setup is working when:

✅ `ping 192.168.33.180` responds in 1-2ms  
✅ `./verify_setup.sh` shows all PASS  
✅ `/dev/ttyACM0` and `/dev/ttyACM1` exist  
✅ ROS node starts without connection errors  
✅ Data flows to `/radar_data` ROS topic  
✅ FFT visualization shows radar returns  

---

## 📋 Pre-Flight Checklist

Before running the radar:

- [ ] Read [README_ETHERNET_SETUP.md](README_ETHERNET_SETUP.md)
- [ ] Run `sudo ./setup_ethernet.sh`
- [ ] Run `./verify_setup.sh` (all should PASS)
- [ ] Connect ethernet cable (Pi ↔ DCA1000)
- [ ] Connect USB (Pi ↔ IWR1443)
- [ ] Verify DCA1000 IP is `192.168.33.180`
- [ ] Test `ping 192.168.33.180`
- [ ] Build package: `catkin_make`
- [ ] Source setup: `source devel/setup.bash`
- [ ] Launch: `roslaunch mmWave radar_rd_fft_viz.launch ...`

---

## 🔄 Next Steps

### After Successful Setup:

1. **Monitor Radar Data**
   ```bash
   rostopic list
   rostopic hz /radar_data
   rosgraph  # visualize ROS graph
   ```

2. **Record Radar Data**
   ```bash
   rosbag record -a -O ~/radar_data.bag
   ```

3. **Analyze Data**
   - Use FFT visualization node
   - Plot range-Doppler maps
   - Process radar detections

4. **Customize Configuration**
   - Edit config files in `mmWave/scripts/configs/14xx/`
   - Adjust for different scenarios
   - Test different profiles

---

## 📞 Support Resources

### Network Issues
1. Run: `./diagnose_ethernet.sh`
2. Read: [ETHERNET_RPi_TROUBLESHOOTING.md](ETHERNET_RPi_TROUBLESHOOTING.md)
3. Check: Ethernet cable, power, DCA1000 IP

### Serial/USB Issues
1. Run: `./verify_setup.sh`
2. Check: `dmesg | tail -20`
3. Try: Different USB port or cable

### ROS Issues
1. Verify: `echo $ROS_DISTRO`
2. Check: `catkin_make` output
3. Ensure: `source devel/setup.bash` runs

---

## 📚 References

- [Netplan Documentation](https://netplan.io/)
- [Ubuntu Server Documentation](https://ubuntu.com/server/docs)
- [Raspberry Pi 5 Technical Specs](https://www.raspberrypi.com/products/raspberry-pi-5/)
- [TI DCA1000 Documentation](https://www.ti.com)
- [IWR1443 User Guide](https://www.ti.com)

---

## 🎓 Key Concepts

**Static IP Configuration**: Ensures RPi always has `192.168.33.30` for DCA1000 communication

**UDP Sockets**: Used for high-speed radar data transfer (ports 4096, 4098)

**Netplan**: Ubuntu's network configuration abstraction layer

**Network Persistence**: Configuration survives reboot with netplan

**Ethernet vs WiFi**: Gigabit Ethernet provides low-latency, high-throughput connection required for radar

---

**Platform:** Raspberry Pi 5 with Ubuntu 25.10  
**Hardware:** TI IWR1443 + DCA1000 EVM  
**Framework:** ROS Noetic  
**Date:** November 13, 2025

---

## 💡 Tips & Tricks

- **Quick diagnostics:** `./diagnose_ethernet.sh | grep -E "PASS|FAIL"`
- **Monitor live:** `watch -n 1 'ip -s link show eth0'`
- **Test bandwidth:** `iperf3 -c 192.168.33.180` (if available on DCA1000)
- **Debug ROS:** `export ROS_LOG_DIR=/tmp/ros_logs && roslaunch ...`
- **Save bandwidth logs:** `ip -s link show eth0 > ~/before.txt; [run radar]; ip -s link show eth0 > ~/after.txt`

---

**All files are in:** `/home/arik/rosattempt/`

Happy radar data collection! 🚀
