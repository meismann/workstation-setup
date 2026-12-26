# Setup from scratch
## With curl (fresh Mac OSX installation)
```sh
/bin/bash -c "$(curl https://raw.githubusercontent.com/meismann/workstation-setup/master/run_setup.sh)"
```
## With wget (fresh Linux installation)
```sh
/bin/bash -c "$(wget -qO - https://raw.githubusercontent.com/meismann/workstation-setup/master/run_setup.sh)"
```

## Run again from the local clone, keeping a log
Use `script` for the log. Piping into `tee` leaves dialogs (e.g. from apt) unable to receive keyboard input.
```sh
cd ~/werkbank/workstation-setup-privat && script -e -c ./run_setup.sh ~/run_setup.log
```
