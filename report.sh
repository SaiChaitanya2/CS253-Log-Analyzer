#!/bin/bash

# Use the provided argument, or default to clean_log.csv
LOG_FILE=${1:-clean_log.csv}

echo "Target Port Analysis"
echo "--------------------"

# 1. Filter for "Failed password"
# 2. Extract column 5 (e.g., " port=22")
# 3. Use grep to extract just the numbers
# 4. Sort and count, then sort in descending order based on attempts
awk -F',' '/Failed password/ {print $5}' "$LOG_FILE" | grep -oE '[0-9]+' | sort | uniq -c | sort -nr | while read count port; do
    echo "Port $port : $count attempts"
done