#!/bin/bash

copy_files(){
 	set -euo pipefail
	local files_path="$1"

	if [[ -d $files_path ]] ; then 
		
	mkdir Backup && cp Arena/*.txt Backup 
	ls Backup 
		
	else 
		echo "Arena doesn't exist "
		exit 1 
	fi
		





} 

copy_files ./AArena 
