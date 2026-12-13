#!/bin/bash



read_config(){

	local file_path="$1"
	if [[ ! -f "$file_path" ]]; then
		echo "Error: config file $file_path doesn't exist"
		exit 1 
	fi


	while IFS='=' read -r key value; do 
	echo "$key=$value"
	done < "$file_path"



}

read_config "config.txt"
