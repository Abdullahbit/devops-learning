#!/bin/bash
set -euo pipefail
check_lines(){
local file_name="$1"

if [[ -z "$file_name" ]]; then 
	echo "no file provided"
else
wc -l $file_name 
wc -l < $file_name
fi
}

check_lines Backup/warrior.txt
