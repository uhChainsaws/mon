#!/bin/bash

# Enforce root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root (use sudo)"
    exit 1
fi

echo "[ READING CONFIGURATION ]"
source config.env

# Define app structure
INSTALL_DIR="/opt/uhcmon"
BIN_DIR="$INSTALL_DIR/bin"
CONFIG_DIR="$INSTALL_DIR/config"

echo "[ INSTALLING ]"

echo "[ BUILDING THE APPLICATION ]"
cd greeter
cargo build --release || { echo "[ BUILD FAILED ]"; exit 1; }
cd ..

mkdir -p "$BIN_DIR" "$CONFIG_DIR" "$LOG_DIRECTORY"
echo "[ INSTALLING BINARIES ]"
cp greeter/target/release/greeter "$BIN_DIR/"
cp monitor.sh "$BIN_DIR/"
chmod +x "$BIN_DIR/greeter" "$BIN_DIR/monitor.sh"

echo "[ INSTALLING CONFIGURATION ]"
cp config.env "$CONFIG_DIR/"

echo "[ CREATING SERVICES ]"

# Greeter service
cat > /etc/systemd/system/uhcmon-greeter.service << EOF
[Unit]
Description=UHC Greeter Application
After=network.target

[Service]
Type=simple
User=nobody
Environment="PORT=$PORT"
WorkingDirectory=$INSTALL_DIR
ExecStart=$BIN_DIR/greeter
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

# Monitor service
cat > /etc/systemd/system/uhcmon-monitor.service << EOF
[Unit]
Description=UHC Healthcheck Monitor
After=network.target

[Service]
Type=simple
User=root
EnvironmentFile=$CONFIG_DIR/config.env
WorkingDirectory=$INSTALL_DIR
ExecStart=$BIN_DIR/monitor.sh
Restart=always

[Install]
WantedBy=multi-user.target
EOF

touch $LOG_DIRECTORY/uhcmon.log
# sudo chown nobody:nobody $LOG_DIRECTORY/uhcmon.log
# sudo chmod 755 $LOG_DIRECTORY/uhcmon.log

echo "[ APPLYING SYSTEMD CHANGES ]"
systemctl daemon-reload
systemctl enable uhcmon-greeter.service uhcmon-monitor.service
systemctl start uhcmon-greeter.service uhcmon-monitor.service

echo "[ INSTALL SUCCESS ]"