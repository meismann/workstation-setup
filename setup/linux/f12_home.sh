#!/bin/bash

# HP EliteBook 8 G1i: Home shares the F12 key and needs Fn while Fn-Lock favours
# the function keys. Swap the two, so that F12 alone is Home and Fn+F12 is F12.
# F1 to F11 stay as they are. The rule only matches this model's built-in keyboard.

hwdb_file=/etc/udev/hwdb.d/90-f12-home.hwdb

# 58 is the scan code of F12, c7 the one of Home
sudo tee $hwdb_file >/dev/null <<'HWDB' &&
evdev:atkbd:dmi:*:svnHP:pnHPEliteBook8G1i*
 KEYBOARD_KEY_58=home
 KEYBOARD_KEY_c7=f12
HWDB
  sudo systemd-hwdb update &&
  sudo udevadm trigger --subsystem-match=input --action=change
