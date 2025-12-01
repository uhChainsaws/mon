#!/bin/bash

if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root (use sudo)"
    exit 1
fi

echo "[ STOPPING UHC MONITOR SERVICES ]"
systemctl stop uhcmon-monitor.service uhcmon-greeter.service
echo "[ SERVICES STOPPED ]"
