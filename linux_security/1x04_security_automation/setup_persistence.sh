#!/bin/bash

# This script sets up a systemd timer and service to run the sentinel script at regular intervals.

set -e

cp sentinel.service /etc/systemd/system/
cp sentinel.timer /etc/systemd/system/


systemctl daemon-reload


systemctl enable sentinel.timer
systemctl start sentinel.timer