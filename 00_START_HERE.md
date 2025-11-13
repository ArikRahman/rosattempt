# 📡 Complete Network Setup for Raspberry Pi 5 + IWR1443 + DCA1000

## Summary

You now have **complete documentation and automation** for setting up Ethernet connectivity between your Raspberry Pi 5 and DCA1000 radar capture device.

---

## 📦 Files Created (10 total)

### ⚙️ **Automation Scripts** (run these)
```
setup_ethernet.sh          (2.8K)  ← Run first: sudo ./setup_ethernet.sh
verify_setup.sh            (6.9K)  ← Run after: ./verify_setup.sh
diagnose_ethernet.sh       (4.8K)  ← Troubleshoot: ./diagnose_ethernet.sh
```

### 📖 **Documentation** (read these)
```
README_ETHERNET_SETUP.md        (6.7K)  ← 👈 START HERE
ETHERNET_SETUP.md               (5.2K)  → Detailed network config
ETHERNET_RPi_TROUBLESHOOTING.md (6.5K)  → RPi-specific help
QUICK_REFERENCE.md              (6.0K)  → Command cheatsheet
INDEX.md                        (7.9K)  → Documentation index
SETUP_SUMMARY.txt               (8.9K)  → This summary
```

---

## 🚀 Three Commands to Get Started

### 1️⃣ **Automated Setup** (one-shot configuration)
```bash
cd ~/rosattempt
sudo ./setup_ethernet.sh
```

**What it does:**
- Enables eth0 interface
- Sets static IP: `192.168.33.30`
- Creates netplan config
- Optimizes network buffers
- Configures firewall

### 2️⃣ **Verify System** (comprehensive checks)
```bash
./verify_setup.sh
```

**Checks:**
- ✅ Network configuration
- ✅ Serial ports (IWR1443)
- ✅ ROS environment
- ✅ Python packages
- ✅ UDP socket availability
- ✅ Config persistence

### 3️⃣ **Test Connection** (ping DCA1000)
```bash
ping 192.168.33.180
```

**Should see:**
```
PING 192.168.33.180 (192.168.33.180) 56(84) bytes of data.
64 bytes from 192.168.33.180: icmp_seq=1 ttl=255 time=1.23 ms
```

---

## 🌐 Network Architecture

```
┌─ RASPBERRY PI 5 ──────────────┐
│ IP: 192.168.33.30             │
│                               │
│  eth0 (Gigabit Ethernet)      │
│    │                           │
│    └─────────┬─────────────→ DCA1000 EVM
│              │ (192.168.33.180)
│    USB ttyACM0 & ttyACM1      │
│    │                           │
│    └──────────→ IWR1443       │
│              (command & data)  │
└───────────────────────────────┘

Communication:
- Ethernet (eth0):  DCA1000 commands & radar data (UDP 4096, 4098)
- USB ACM0:         IWR1443 configuration commands (serial)
- USB ACM1:         IWR1443 data stream (serial)
```

---

## 📋 Network Configuration Details

| Setting | Value |
|---------|-------|
| **RPi5 Static IP** | 192.168.33.30 |
| **DCA1000 IP** | 192.168.33.180 |
| **Network Mask** | 255.255.255.0 |
| **Command Port (UDP)** | 4096 |
| **Data Port (UDP)** | 4098 |
| **Connection Type** | Direct Gigabit Ethernet |
| **Configuration File** | `/etc/netplan/01-netcfg.yaml` |

---

## ✅ How to Know It's Working

After running setup and verification:

| Test | Command | Expected Result |
|------|---------|-----------------|
| Network | `ping 192.168.33.180` | ~1-2ms latency, no packet loss |
| IP Config | `ip addr show eth0` | Shows `192.168.33.30/24` |
| Serial | `ls -la /dev/ttyACM*` | Both ACM0 and ACM1 exist |
| System Ready | `./verify_setup.sh` | All tests show PASS |
| Link Speed | `ethtool eth0` | Shows 1000Mb/s |

---

## 📁 File Organization

```
~/rosattempt/
├── setup_ethernet.sh              ← Run first (with sudo)
├── verify_setup.sh                ← Run second
├── diagnose_ethernet.sh           ← Use for debugging
├── README_ETHERNET_SETUP.md       ← Main documentation
├── ETHERNET_SETUP.md              ← Detailed steps
├── ETHERNET_RPi_TROUBLESHOOTING.md ← RPi-specific help
├── QUICK_REFERENCE.md             ← Quick lookup
├── INDEX.md                       ← Doc index
├── SETUP_SUMMARY.txt              ← This file
└── src/
    └── iwr_raw_rosnode/
        └── mmWave/
            └── scripts/
                └── configs/
                    └── 14xx/
                        └── indoor_human_rcs.cfg  ← IWR1443 config
```

---

## 🔧 Typical Workflow

### Day 1: Initial Setup
```bash
# 1. Read the main guide
cat ~/rosattempt/README_ETHERNET_SETUP.md

# 2. Run automated setup
sudo ~/rosattempt/setup_ethernet.sh

# 3. Verify everything works
~/rosattempt/verify_setup.sh

# 4. Test network connection
ping 192.168.33.180
```

### Day 2+: Regular Use
```bash
# Build ROS package (if not already done)
cd ~/rosattempt && catkin_make

# Source environment
source ~/rosattempt/devel/setup.bash

# Launch radar node
roslaunch mmWave radar_rd_fft_viz.launch \
    xwr_cmd_tty:=/dev/ttyACM0 \
    xwr_radar_cfg:=14xx/indoor_human_rcs
```

### Troubleshooting
```bash
# Quick diagnostics
~/rosattempt/diagnose_ethernet.sh

# Full system check
~/rosattempt/verify_setup.sh

# Check specific issue
cat ~/rosattempt/ETHERNET_RPi_TROUBLESHOOTING.md
```

---

## 🎯 Documentation Roadmap

```
QUICK START
    ↓
START HERE: README_ETHERNET_SETUP.md
    ├─→ Need step-by-step? → ETHERNET_SETUP.md
    ├─→ RPi specific issue? → ETHERNET_RPi_TROUBLESHOOTING.md
    ├─→ Quick commands? → QUICK_REFERENCE.md
    └─→ All docs index? → INDEX.md

SETUP
    ↓
Run: sudo ./setup_ethernet.sh

VERIFY
    ↓
Run: ./verify_setup.sh

TROUBLESHOOT (if needed)
    ↓
Run: ./diagnose_ethernet.sh
Read: ETHERNET_RPi_TROUBLESHOOTING.md

READY TO GO
    ↓
Run ROS node: roslaunch mmWave ...
```

---

## 💡 Key Concepts

### Why Ethernet?
- **High bandwidth**: 1000 Mb/s (Gigabit)
- **Low latency**: 1-2ms response time
- **Direct connection**: Dedicated link to DCA1000
- **Reliable**: Better than WiFi for real-time data

### Why Static IP?
- **Consistent connection**: IP never changes
- **DCA1000 predictability**: Always at 192.168.33.180
- **Automation friendly**: Scripts work reliably
- **Persistent**: Survives reboot

### Why Two USB Ports?
- **ACM0**: Serial commands to configure IWR1443
- **ACM1**: LVDS data stream from DCA1000
- **Separate paths**: No contention between control and data

---

## 🚨 Common Issues & Quick Fixes

| Issue | Quick Fix |
|-------|-----------|
| Cannot ping DCA1000 | Check cable, run `sudo ./setup_ethernet.sh` |
| Wrong IP address | Edit `/etc/netplan/01-netcfg.yaml`, run `sudo netplan apply` |
| Serial ports missing | Check USB cable, try different port, run `dmesg \| tail` |
| Network drops | Restart: `sudo systemctl restart systemd-networkd` |
| Permission denied | Run: `sudo usermod -a -G dialout $USER` (then logout/login) |
| ROS won't connect | Run `./verify_setup.sh` to diagnose |

**For detailed help:** See `ETHERNET_RPi_TROUBLESHOOTING.md`

---

## 📞 Support Decision Tree

```
1. Is DCA1000 reachable?
   YES → Continue
   NO  → Check cable, IP, power → Run setup_ethernet.sh

2. Are serial ports detected?
   YES → Continue
   NO  → Check USB cable → Check dmesg

3. Does verify_setup.sh pass?
   YES → Ready to use!
   NO  → Fix individual issues shown

4. ROS node still not working?
   Read: ETHERNET_RPi_TROUBLESHOOTING.md
   Run: ./diagnose_ethernet.sh
```

---

## 🎓 What Each Script Does

### setup_ethernet.sh
```bash
# Automated one-time setup
# Requires: sudo
# Duration: ~10 seconds
# Does:
#  - Enables eth0 interface
#  - Sets static IP 192.168.33.30
#  - Creates netplan config
#  - Optimizes buffers
#  - Sets firewall rules
```

### verify_setup.sh
```bash
# Comprehensive system verification
# Requires: no sudo needed
# Duration: ~5 seconds
# Checks:
#  - Network configuration
#  - Serial ports available
#  - ROS environment
#  - Python dependencies
#  - UDP socket binding
#  - Config persistence
# Output: PASS/FAIL for each check
```

### diagnose_ethernet.sh
```bash
# Detailed network diagnostics
# Requires: no sudo (but some features need it)
# Duration: ~3 seconds
# Provides:
#  - Interface status
#  - IP configuration
#  - Ping test results
#  - Routing table
#  - Network performance
#  - Firewall status
```

---

## 📚 Reading Order Recommendation

**First Time Setup:**
1. Read: `SETUP_SUMMARY.txt` (you are here!)
2. Read: `README_ETHERNET_SETUP.md`
3. Run: `sudo ./setup_ethernet.sh`
4. Run: `./verify_setup.sh`

**If Something Doesn't Work:**
1. Run: `./verify_setup.sh` (identify which check fails)
2. Run: `./diagnose_ethernet.sh` (get detailed info)
3. Read: `ETHERNET_RPi_TROUBLESHOOTING.md` (find solution)

**For Quick Reference:**
- Use: `QUICK_REFERENCE.md` (commands and decision tree)

**For Complete Information:**
- Read: `INDEX.md` (links to all resources)

---

## 🔄 Reboot Persistence

After running `sudo ./setup_ethernet.sh`:

1. **Before Reboot:**
   ```bash
   ip addr show eth0  # Shows 192.168.33.30/24
   ```

2. **Reboot:**
   ```bash
   sudo reboot
   ```

3. **After Reboot:**
   ```bash
   ip addr show eth0  # Should still show 192.168.33.30/24
   ```

If IP is lost after reboot:
```bash
# Check config file exists
cat /etc/netplan/01-netcfg.yaml

# Reapply configuration
sudo netplan apply

# Reboot and verify
sudo reboot
```

---

## ⚡ Performance Expectations

With proper setup you should see:

- **Ping Latency**: 1-2 ms to DCA1000
- **Bandwidth**: >600 MB/s available
- **Link Speed**: 1000 Mb/s
- **Packet Loss**: 0%
- **MTU**: 1500 bytes

If seeing worse performance:
- Check cable quality
- Verify link speed: `ethtool eth0`
- Monitor with: `mtr -c 100 192.168.33.180`

---

## 🎉 Success Indicators

You'll know setup is complete when:

✅ Can run `ping 192.168.33.180` successfully  
✅ `./verify_setup.sh` shows all PASS  
✅ `/dev/ttyACM0` and `/dev/ttyACM1` exist  
✅ Network config persists after reboot  
✅ ROS node starts without network errors  
✅ Radar data appears on `/radar_data` topic  

---

## 🔗 Next Steps

1. **Read Main Documentation:**
   ```bash
   cat ~/rosattempt/README_ETHERNET_SETUP.md
   ```

2. **Run Automated Setup:**
   ```bash
   cd ~/rosattempt
   sudo ./setup_ethernet.sh
   ```

3. **Verify System Ready:**
   ```bash
   ./verify_setup.sh
   ```

4. **Test Network:**
   ```bash
   ping 192.168.33.180
   ```

5. **Launch ROS Node:**
   ```bash
   source ~/rosattempt/devel/setup.bash
   roslaunch mmWave radar_rd_fft_viz.launch xwr_cmd_tty:=/dev/ttyACM0 xwr_radar_cfg:=14xx/indoor_human_rcs
   ```

---

## 📞 Questions?

**Before asking for help, try:**
1. Run `./verify_setup.sh` (see what fails)
2. Run `./diagnose_ethernet.sh` (detailed info)
3. Read `ETHERNET_RPi_TROUBLESHOOTING.md` (common solutions)
4. Check `QUICK_REFERENCE.md` (decision tree)

---

**Created:** November 13, 2025  
**For:** Raspberry Pi 5 + Ubuntu 25.10  
**Hardware:** IWR1443 + DCA1000 EVM  
**Location:** `~/rosattempt/`

---

## File Listing

```
Total Setup Files:  10
Total Documentation: 40+ KB
Automation Scripts:  3
Markdown Guides:    5
Summary Files:      2
```

**All files are in:** `/home/arik/rosattempt/`

**Happy radar data collection! 🚀📡**
