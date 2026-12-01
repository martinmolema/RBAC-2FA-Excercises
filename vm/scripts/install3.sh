#!/bin/bash

# Install and configure cron

export PROVISIONING_BASE_DIR=/home/docent/repo/provisioning
export INSTALL_SCRIPT_PROVISIONING_FOLDER=/home/docent/repo/vm/scripts

# Create provisioning directories
echo "Create provisioning directories"
mkdir -p /app/provisioning
mkdir -p /app/logs

# Setup Python3 virtual environment.
echo "Setup Python3 virtual environment."
cd /app/provisioning
python3 -m venv .venv
source .venv/bin/activate
pip install ldap3 mysql.connector
deactivate


# Copy scripts (shell and python)
echo "Copy scripts (shell and python)"
sudo cp $PROVISIONING_BASE_DIR/src/*.py /app/provisioning
sudo cp $INSTALL_SCRIPT_PROVISIONING_FOLDER/provisioning/crontab /app/provisioning
sudo cp $INSTALL_SCRIPT_PROVISIONING_FOLDER/provisioning/run-sync.sh  /app/provisioning

# Adjust access rights and ownership
echo "Adjust access rights and ownership"
sudo chmod a+x /app/provisioning/*.sh

echo "Install crontab scripts and activate cron as user DOCENT"
crontab /app/provisioning/crontab
sudo service cron start
sudo touch /var/log/cron.log