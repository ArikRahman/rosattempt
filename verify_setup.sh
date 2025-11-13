#!/bin/bash
# Verification script - Run this to confirm your setup is ready for ROS

echo "=========================================="
echo "IWR1443 + DCA1000 Setup Verification"
echo "=========================================="
echo ""

FAIL_COUNT=0

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

check() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}[PASS]${NC} $2"
        return 0
    else
        echo -e "${RED}[FAIL]${NC} $2"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        return 1
    fi
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# ==================== Network Section ====================
echo ""
echo -e "${BLUE}=== Network Configuration ===${NC}"

# Check ethernet interface
ip link show eth0 &>/dev/null
check $? "Ethernet interface eth0 exists"

# Check eth0 is UP
STATE=$(ip link show eth0 | grep -o "state [A-Z]*" | awk '{print $2}')
if [ "$STATE" == "UP" ]; then
    check 0 "Ethernet interface is UP"
else
    check 1 "Ethernet interface is $STATE (should be UP)"
fi

# Check IP configuration
IP=$(ip addr show eth0 2>/dev/null | grep "inet " | awk '{print $2}' | cut -d'/' -f1)
if [ "$IP" == "192.168.33.30" ]; then
    check 0 "Static IP correctly set to 192.168.33.30"
else
    check 1 "IP is $IP (should be 192.168.33.30)"
fi

# Check ping to DCA1000
ping -c 1 -W 2 192.168.33.180 &>/dev/null
if [ $? -eq 0 ]; then
    check 0 "Can ping DCA1000 at 192.168.33.180"
else
    # If ping fails, check ARP entry - device may block ICMP but still be reachable
    NEIGH=$(ip neigh show 192.168.33.180 2>/dev/null || true)
    if echo "$NEIGH" | grep -q "lladdr"; then
        check 0 "DCA1000 responds at ARP level (ICMP blocked)"
        warn "Ping failed but ARP shows device present: $NEIGH"
    else
        check 1 "Can ping DCA1000 at 192.168.33.180"
    fi
fi

# Check routing (use ip route for consistent output)
ip route show 2>/dev/null | grep -q "192.168.33.0/24.*dev eth0"
check $? "Routing table has entry for 192.168.33.0/24"

# Check MTU
MTU=$(ip link show eth0 | grep -o "mtu [0-9]*" | awk '{print $2}')
if [ "$MTU" -ge 1500 ]; then
    check 0 "MTU is $MTU (sufficient for Ethernet)"
else
    check 1 "MTU is $MTU (should be at least 1500)"
fi

# ==================== Serial Section ====================
echo ""
echo -e "${BLUE}=== Serial Ports (IWR1443) ===${NC}"

# Check serial port ACM0
if [ -e /dev/ttyACM0 ]; then
    check 0 "/dev/ttyACM0 exists (command interface)"
else
    check 1 "/dev/ttyACM0 not found - Check IWR1443 USB connection"
fi

# Check serial port ACM1
if [ -e /dev/ttyACM1 ]; then
    check 0 "/dev/ttyACM1 exists (data interface)"
else
    check 1 "/dev/ttyACM1 not found - Check DCA1000 connection"
fi

# Check serial port permissions
if [ -r /dev/ttyACM0 ] && [ -w /dev/ttyACM0 ]; then
    check 0 "User has read/write permissions for /dev/ttyACM0"
else
    check 1 "User lacks permissions for /dev/ttyACM0"
    warn "Run: sudo usermod -a -G dialout \$USER"
fi

# ==================== ROS Section ====================
echo ""
echo -e "${BLUE}=== ROS Environment ===${NC}"

# Check ROS is installed
if command -v roscore &>/dev/null; then
    check 0 "ROS is installed"
else
    check 1 "ROS not found - Run 'source /opt/ros/noetic/setup.bash'"
fi

# Check package exists
if [ -d ~/rosattempt/src/iwr_raw_rosnode/mmWave ]; then
    check 0 "mmWave package found"
else
    check 1 "mmWave package not found at expected location"
fi

# Check config files exist
if [ -f ~/rosattempt/src/iwr_raw_rosnode/mmWave/scripts/configs/14xx/indoor_human_rcs.cfg ]; then
    check 0 "IWR1443 config file exists (14xx/indoor_human_rcs.cfg)"
else
    check 1 "IWR1443 config file not found"
fi

# Check launch file exists
if [ -f ~/rosattempt/src/iwr_raw_rosnode/mmWave/launch/radar_rd_fft_viz.launch ]; then
    check 0 "ROS launch file found"
else
    check 1 "ROS launch file not found"
fi

# ==================== Python Section ====================
echo ""
echo -e "${BLUE}=== Python Dependencies ===${NC}"

# Check Python3
if command -v python3 &>/dev/null; then
    check 0 "Python3 is installed"
    PYVER=$(python3 --version | awk '{print $2}')
    info "Python version: $PYVER"
else
    check 1 "Python3 not found"
fi

# Check required packages
python3 << 'PYCHECK'
import sys
packages = ['rospy', 'serial', 'numpy', 'socket']
missing = []

for pkg in packages:
    try:
        if pkg == 'socket':
            import socket
        elif pkg == 'serial':
            import serial
        else:
            __import__(pkg)
    except ImportError:
        missing.append(pkg)

if missing:
    print(f"\033[0;31m[FAIL]\033[0m Missing packages: {', '.join(missing)}")
    sys.exit(1)
else:
    print(f"\033[0;32m[PASS]\033[0m All required packages installed")
    sys.exit(0)
PYCHECK

# ==================== UDP Sockets Section ====================
echo ""
echo -e "${BLUE}=== UDP Socket Availability ===${NC}"

python3 << 'SOCKCHECK'
import socket
import sys

errors = []

try:
    s1 = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s1.bind(("192.168.33.30", 4096))
    print("\033[0;32m[PASS]\033[0m UDP port 4096 (commands) is available")
    s1.close()
except OSError as e:
    print(f"\033[0;31m[FAIL]\033[0m UDP port 4096 error: {e}")
    errors.append("4096")

try:
    s2 = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s2.bind(("192.168.33.30", 4098))
    print("\033[0;32m[PASS]\033[0m UDP port 4098 (data) is available")
    s2.close()
except OSError as e:
    print(f"\033[0;31m[FAIL]\033[0m UDP port 4098 error: {e}")
    errors.append("4098")

if errors:
    sys.exit(1)
SOCKCHECK

# ==================== Configuration Persistence ====================
echo ""
echo -e "${BLUE}=== Configuration Persistence ===${NC}"

# Check netplan config exists
if [ -f /etc/netplan/01-netcfg.yaml ]; then
    if grep -q "192.168.33.30" /etc/netplan/01-netcfg.yaml; then
        check 0 "Netplan configuration contains correct IP"
    else
        check 1 "Netplan configuration missing correct IP"
    fi
else
    check 1 "Netplan configuration file not found at /etc/netplan/01-netcfg.yaml"
fi

# ==================== Summary ====================
echo ""
echo "=========================================="
if [ $FAIL_COUNT -eq 0 ]; then
    echo -e "${GREEN}✓ ALL CHECKS PASSED${NC}"
    echo "Your system is ready to run the IWR1443 + DCA1000 setup!"
    echo ""
    echo "Next steps:"
    echo "  1. Build the ROS package:"
    echo "     cd ~/rosattempt && catkin_make"
    echo ""
    echo "  2. Source the environment:"
    echo "     source ~/rosattempt/devel/setup.bash"
    echo ""
    echo "  3. Run the ROS node:"
    echo "     roslaunch mmWave radar_rd_fft_viz.launch \\"
    echo "       xwr_cmd_tty:=/dev/ttyACM0 \\"
    echo "       xwr_radar_cfg:=14xx/indoor_human_rcs"
    echo ""
else
    echo -e "${RED}✗ $FAIL_COUNT CHECK(S) FAILED${NC}"
    echo ""
    echo "Please fix the issues above and rerun this script."
    echo ""
    echo "Quick fixes:"
    echo "  • Network issue? Run: sudo ~/rosattempt/setup_ethernet.sh"
    echo "  • Serial ports not found? Check USB cable to IWR1443"
    echo "  • Can't ping DCA1000? Check Ethernet connection"
    echo "  • Permission errors? Run: sudo usermod -a -G dialout \$USER"
    echo ""
fi

echo "For detailed diagnostics, run:"
echo "  ~/rosattempt/diagnose_ethernet.sh"
echo ""
echo "=========================================="

exit $FAIL_COUNT
