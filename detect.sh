#!/bin/bash

# Ensure correct number of arguments
if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <cleaned_log> <whitelist_file> <output_file>"
    exit 1
fi

LOG_FILE=$1
WHITELIST=$2
OUTPUT_FILE=$3

> "$OUTPUT_FILE"
# 1. Isolate the "Failed password" lines.
# 2. Extract strictly the 2nd column (the $ip=...$ column) to avoid accidental IP matches elsewhere.
# 3. Use grep to pull just the raw IP address format out of the $ip=...$ string.
# 4. Sort, count unique occurrences, and filter for counts STRICTLY GREATER than 10.
SUSPECTS=$(awk -F',' '/Failed password/ {print $2}' "$LOG_FILE" | grep -oE '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' | sort | uniq -c | awk '$1 > 10 {print $1, $2}')

# Parse the suspects list (Format: "count ip_address")
echo "$SUSPECTS" | while read count ip; do
    # Skip empty lines
    if [ -z "$ip" ]; then 
        continue 
    fi
    
    is_safe=0
    
    # CONSTRAINT MET: Implementing the check manually using a shell loop.
    while read -r safe_ip || [ -n "$safe_ip" ]; do
        # Trim whitespace to prevent formatting mismatches
        safe_ip=$(echo "$safe_ip" | xargs)
        
        if [ "$ip" = "$safe_ip" ]; then
            is_safe=1
            break # IP is in whitelist, break the inner loop early
        fi
    done < "$WHITELIST"

    # Action: If the suspect IP was NOT found in the whitelist loop, generate the rule.
    if [ "$is_safe" -eq 0 ]; then
        # Must exactly match the requested output format
        echo "iptables -A INPUT -s $ip -j DROP # Blocked after $count failed attempts" >> "$OUTPUT_FILE"
    fi
done

echo "Detection complete. Firewall rules generated in $OUTPUT_FILE"