#!/bin/bash

set -euo pipefail

sort_files(){

	local file_path="$1"

	if [[ -d "$file_path" ]] ; then
		ls -lSr "$file_path"/*.txt 2>/dev/null || echo "No .txt files found in $file_path"
	else 
		echo "there is no such path or the dir is empty"

	fi



}

sort_files ./Arena
