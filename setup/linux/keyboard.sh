#!/bin/bash

# Keyboard shortcuts for Cinnamon

wm=org.cinnamon.desktop.keybindings.wm

# Alt+Space toggles Albert instead of opening the window menu
gsettings set $wm activate-window-menu "[]"

# Meta+X maximizes the window, or restores it if it is already maximized
gsettings set $wm toggle-maximized "['<Super>x']"

# Alt+< switches between the windows of the same application
gsettings set $wm switch-group "['<Alt>less']"
gsettings set $wm switch-group-backward "['<Shift><Alt>less']"

# Custom shortcuts are numbered custom0, custom1, …: reuse Albert's entry if
# there is one, otherwise take the first free number
keybindings=org.cinnamon.desktop.keybindings
keybindings_path=/org/cinnamon/desktop/keybindings/custom-keybindings
list=$(gsettings get $keybindings custom-list)

number=0
while [[ $list == *"'custom$number'"* &&
  $(dconf read $keybindings_path/custom$number/command) != "'albert toggle'" ]]; do
  number=$((number + 1))
done

albert_binding=$keybindings.custom-keybinding:$keybindings_path/custom$number/
gsettings set $albert_binding name 'Toggle Albert'
gsettings set $albert_binding command 'albert toggle'
gsettings set $albert_binding binding "['<Alt>space']"

# Cinnamon only picks up the new shortcut when the list changes
if [[ $list != *"'custom$number'"* ]]; then
  if [[ $list == *"'"* ]]; then
    list="${list%]}, 'custom$number']"
  else
    list="['custom$number']"
  fi
  gsettings set $keybindings custom-list "$list"
fi
