arik@arik:~/rosattempt$ sudo ./setup_ethernet.sh
[sudo: authenticate] Password: 
==========================================
Raspberry Pi 5 Ethernet Setup
==========================================

1. Enabling eth0 interface...
✓ eth0 is up

2. Configuring static IP (192.168.33.30)...
✓ Netplan config created

3. Applying netplan configuration...

** (generate:11334): WARNING **: 13:30:16.524: Permissions for /etc/netplan/01-netcfg.yaml are too open. Netplan configuration should NOT be accessible by others.

** (process:11332): WARNING **: 13:30:18.061: Permissions for /etc/netplan/01-netcfg.yaml are too open. Netplan configuration should NOT be accessible by others.

** (process:11332): WARNING **: 13:30:18.356: Permissions for /etc/netplan/01-netcfg.yaml are too open. Netplan configuration should NOT be accessible by others.
systemd-networkd is not running, output might be incomplete.
Failed to reload network settings: Unit dbus-org.freedesktop.network1.service not found.
Falling back to a hard restart of systemd-networkd.service
Traceback (most recent call last):
  File "/usr/sbin/netplan", line 23, in <module>
    netplan.main()
    ~~~~~~~~~~~~^^
  File "/usr/share/netplan/netplan_cli/cli/core.py", line 58, in main
    self.run_command()
    ~~~~~~~~~~~~~~~~^^
  File "/usr/share/netplan/netplan_cli/cli/utils.py", line 332, in run_command
    self.func()
    ~~~~~~~~~^^
  File "/usr/share/netplan/netplan_cli/cli/commands/apply.py", line 62, in run
    self.run_command()
    ~~~~~~~~~~~~~~~~^^
  File "/usr/share/netplan/netplan_cli/cli/utils.py", line 332, in run_command
    self.func()
    ~~~~~~~~~^^
  File "/usr/share/netplan/netplan_cli/cli/commands/apply.py", line 293, in command_apply
    utils.ip_addr_flush(iface)
    ~~~~~~~~~~~~~~~~~~~^^^^^^^
  File "/usr/share/netplan/netplan_cli/cli/utils.py", line 174, in ip_addr_flush
    subprocess.check_call(['ip', 'addr', 'flush', iface], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    ~~~~~~~~~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
  File "/usr/lib/python3.13/subprocess.py", line 419, in check_call
    raise CalledProcessError(retcode, cmd)
subprocess.CalledProcessError: Command '['ip', 'addr', 'flush', 'wlan0']' returned non-zero exit status 1.
✓ Configuration applied

4. Verifying IP configuration...
   Current IP: 
✗ IP is  (expected 192.168.33.30)
arik@arik:~/rosattempt$ ./verify_setup.sh
==========================================
IWR1443 + DCA1000 Setup Verification
==========================================


=== Network Configuration ===
[PASS] Ethernet interface eth0 exists
[PASS] Ethernet interface is UP
[FAIL] IP is  (should be 192.168.33.30)
[FAIL] Can ping DCA1000 at 192.168.33.180
[FAIL] Routing table has entry for 192.168.33.0/24
[PASS] MTU is 1500 (sufficient for Ethernet)

=== Serial Ports (IWR1443) ===
[PASS] /dev/ttyACM0 exists (command interface)
[PASS] /dev/ttyACM1 exists (data interface)
[FAIL] User lacks permissions for /dev/ttyACM0
[WARN] Run: sudo usermod -a -G dialout $USER

=== ROS Environment ===
[FAIL] ROS not found - Run 'source /opt/ros/noetic/setup.bash'
[PASS] mmWave package found
[PASS] IWR1443 config file exists (14xx/indoor_human_rcs.cfg)
[PASS] ROS launch file found

=== Python Dependencies ===
[PASS] Python3 is installed
[INFO] Python version: 3.13.7
[FAIL] Missing packages: rospy, numpy

=== UDP Socket Availability ===
[FAIL] UDP port 4096 error: [Errno 99] Cannot assign requested address
[FAIL] UDP port 4098 error: [Errno 99] Cannot assign requested address

=== Configuration Persistence ===
[PASS] Netplan configuration contains correct IP

==========================================
✗ 5 CHECK(S) FAILED

Please fix the issues above and rerun this script.

Quick fixes:
  • Network issue? Run: sudo ~/rosattempt/setup_ethernet.sh
  • Serial ports not found? Check USB cable to IWR1443
  • Can't ping DCA1000? Check Ethernet connection
  • Permission errors? Run: sudo usermod -a -G dialout $USER

For detailed diagnostics, run:
  ~/rosattempt/diagnose_ethernet.sh

==========================================