#!/usr/bin/env bash

echo "Starting pp2host service..."
service pp2host start

LOG_FILE=/etc/pp2host/static/playlog.txt

until [ -f $LOG_FILE ]
do
  sleep 1
done

while true; do
  tail -f $LOG_FILE
done
