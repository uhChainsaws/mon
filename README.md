# Task 1: \[ MONITOR \]
> by @uhChainsaws for
> VK DevOps-Engineer MidSprint

## INSTALL
- Install `curl`
- Edit `config.cfg` file
- Make scripts executable with `chmod +x install.sh monitor.sh stop.sh`
- Run `./install.sh` with root privileges, it will install app files into
  /opt/uhcmon/ directory.

## USE
- The script runs automatically after install
- Logs are stored in a specified location (default is `/opt/uhcmon/uhcmon.log`)
- Stop with `./stop.sh` (requires root privileges)

## UPDATE CONFIGURATION
- To update the configuration edit the `config.cfg` file and rerun `./install.sh`.
