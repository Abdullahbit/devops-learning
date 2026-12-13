#!/bin/bash

set -euo pipefail

backup(){
	

	local to_backup="$1"
	local backup_dir="$2"
	
	mkdir -p $backup_dir
	cp -r "$to_backup" "$backup_dir/backup_$(date +'%Y-%m-%d_%H-%M-%S')" ;
	ls -1t "$backup_dir" | tail -n +6 | xargs -I {} rm -rf "$backup_dir/{}"




}


backup "Arena" "Backups"
