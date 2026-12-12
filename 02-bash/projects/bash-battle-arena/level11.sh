#!/bin/bash


disk_report(){

	local dir="$1"
	local disk_usage=$(du -sk "$dir" | awk '{print $1}')
	local threshold="11"
	
	if [[ $disk_usage -gt $threshold ]]; then 
		echo "Warning: disk usage exceeded the threshold"
	else 
		echo "disk space is enough and good, nothing to do here "



fi
}

disk_report "./Arena"
