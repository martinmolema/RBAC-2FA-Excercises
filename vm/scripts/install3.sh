#!/bin/bash

# Install and configure cron

export PROVISIONING_BASE_DIR=/home/docent/repo/provisioning

sudo apt install python3-ldap3 python3-mysql.connector

mkdir -p /app/provisioning
mkdir -p /app/logs

sudo cp $PROVISIONING_BASE_DIR/src/*.py /app/provisioning
sudo cp ./provisioning/crontab /etc/cron.d/run-sync
sudo cp ./provisioning/run-sync.sh  /app/provisioning
sudo chown root:root /etc/cron.d/run-sync /app/provisioning/*
sudo chmod a+x /app/provisioning/*.sh

sudo chmod 0644 /etc/cron.d/run-sync
sudo crontab /etc/cron.d/run-sync
sudo service cron start
sudo touch /var/log/cron.log