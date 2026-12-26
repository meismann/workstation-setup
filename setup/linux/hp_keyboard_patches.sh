#!/bin/bash

# Keyboard patches for the HP EliteBook 8 G1i, skipped on other machines.
#
# 1. Home shares the F12 key and needs Fn while Fn-Lock favours the function
#    keys. Swap the two, so that F12 alone is Home and Fn+F12 is F12. F1 to F11
#    stay as they are.
# 2. Hold Insert and press F12 to get a real F12 (developer tools in Firefox).
#    Tapping Insert alone is still the Compose key. Needs keyd.
#
# Should keyd ever lock up the keyboard: Backspace+Escape+Enter stops it.

if [[ $(cat /sys/class/dmi/id/product_name) != 'HP EliteBook 8 G1i'* ]]; then
  echo 'Not an HP EliteBook 8 G1i, skipping the keyboard patches'
  exit 0
fi

# Swap F12 (scan code 58) and Home (scan code c7)
sudo tee /etc/udev/hwdb.d/90-f12-home.hwdb >/dev/null <<'HWDB' &&
evdev:atkbd:dmi:*:svnHP:pnHPEliteBook8G1i*
 KEYBOARD_KEY_58=home
 KEYBOARD_KEY_c7=f12
HWDB
  sudo systemd-hwdb update &&
  sudo udevadm trigger --subsystem-match=input --action=change || exit 1

sudo apt --yes install keyd || exit 1

# keyd sees the keys after the swap above: the F12 key arrives as "home".
# 0001:0001 is the built-in keyboard
sudo mkdir -p /etc/keyd
sudo tee /etc/keyd/default.conf >/dev/null <<'KEYD' || exit 1
[ids]
0001:0001

[main]
insert = overload(einfg, insert)

[einfg]
home = f12
KEYD

# keyd types through a virtual keyboard. Declare it as built in, so that the
# touchpad still gets disabled while typing (effective after the next login)
quirks=/etc/libinput/local-overrides.quirks
if ! grep -qsF '[keyd virtual keyboard]' $quirks; then
  sudo mkdir -p /etc/libinput
  sudo tee -a $quirks >/dev/null <<'QUIRKS'
[keyd virtual keyboard]
MatchUdevType=keyboard
MatchName=keyd virtual keyboard
AttrKeyboardIntegration=internal
QUIRKS
fi

sudo systemctl enable keyd &&
  sudo systemctl restart keyd
