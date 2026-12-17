#!/bin/sh
# Installs every udev rule in this folder (battery charge limit, Bluetooth
# wake) and applies them now. Run with sudo; safe to run again.
# Undo one: rm /etc/udev/rules.d/<its name>, then restart.
set -eu
here=$(dirname "$(readlink -f "$0")")
for r in "$here"/*.rules; do
  install -m 0644 "$r" /etc/udev/rules.d/
  restorecon "/etc/udev/rules.d/$(basename "$r")"
done
udevadm control --reload
udevadm trigger --action=add --subsystem-match=power_supply --subsystem-match=pci
udevadm settle
b=/sys/class/power_supply/BAT0
echo "battery limit: start $(cat $b/charge_control_start_threshold), end $(cat $b/charge_control_end_threshold)"
echo "bluetooth may wake the system: $(cat /sys/devices/pci0000:00/0000:00:14.7/power/wakeup)"
