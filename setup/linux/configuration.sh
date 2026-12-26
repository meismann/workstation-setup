#!/bin/bash

# Sets proper editor for visudo
sudo update-alternatives --config editor

# Lets VirtualBox pass USB devices through to VMs (effective after the next login)
sudo usermod -aG vboxusers "$USER"
