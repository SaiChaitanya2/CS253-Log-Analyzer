#!/bin/bash

# Check if an input file argument is provided
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <raw_log_file>"
    exit 1
fi

INPUT_FILE=$1
OUTPUT_FILE="clean_log.csv"

# Apply sed transformations:
# 1. /\[CORRUPT-DATA\]/d : Deletes any line containing [CORRUPT-DATA] (we escape the brackets)
# 2. s/user=root/user=SYS_ADMIN/g : Replaces user=root with user=SYS_ADMIN globally
# 3. s/user=admin/user=SYS_ADMIN/g : Replaces user=admin with user=SYS_ADMIN globally
# 4. s/|/,/g : Replaces all pipes with commas globally
sed -e '/\[CORRUPT-DATA\]/d' \
    -e 's/user=root/user=SYS_ADMIN/g' \
    -e 's/user=admin/user=SYS_ADMIN/g' \
    -e 's/|/,/g' "$INPUT_FILE" > "$OUTPUT_FILE"

echo "Sanitization complete. Cleaned data saved to $OUTPUT_FILE."