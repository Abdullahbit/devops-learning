#!/bin/bash
set -euo pipefail

monitor_changes(){

local dir_var="$1"
local log_var="$2"

inotifywait -m -r -e create,modify,delete --format '%w%f' "$dir_var" | while read -r event; do 
if [[ -e "$event" ]]; then 
	echo "$(date +'%Y-%m-%d %H:%M:%S') File created/modified: $event" >> "$log_var"
else
	echo "$(date +'%Y-%m-%d %H:%M:%S') File deleted: $event" >> "$log_var" 
fi 
done





}

monitor_changes "Arena" "change_log.txt"
