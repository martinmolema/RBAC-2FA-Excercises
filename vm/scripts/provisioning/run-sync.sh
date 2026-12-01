#!/bin/bash
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
LOGFILE="/app/logs/script_run_${TIMESTAMP}.log"

echo "Running User Provisioning"  > $LOGFILE 2>&1

cd /app/provisioning
source .venv/bin/activate
python3 ./sync.py >> $LOGFILE 2>&1