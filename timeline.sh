#!/bin/bash

LOG_FILE=${1:-clean_log.csv}

# 1. Filter for "Failed password"
# 2. Extract column 1 (e.g., "2026-02-18 09:00:01")
# 3. Use grep to reliably extract the HH:MM:SS time format.
# 4. Cut by colon to get just the hour ("09")
# 5. Sort the hours, count them, and print
awk -F',' '/Failed password/ {print $1}' "$LOG_FILE" | grep -oE '\b[0-9]{2}:[0-9]{2}:[0-9]{2}\b' | cut -d':' -f1 | sort | uniq -c | while read count hour; do
    echo "Hour $hour: $count failed attempts"
done