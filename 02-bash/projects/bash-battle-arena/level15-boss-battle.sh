#!/bin/bash

set -euo pipefail

menu_with_backup(){

local user_entry
	while true; do
echo "-----------------------------------------------" 
echo "1. To check disk space "
echo "2. To show system uptime "
echo "3. To backup the Arena Directory and keep the last 3 backups "
echo "4. To parse a configuration file settings.conf and display the values "
echo "5. To exit "
read -rp "Choose : " user_entry
case $user_entry in 
	1) df -h ;;
	2) uptime ;;
	3) mkdir -p "Arena_backup" 
	cp -r "Arena" "Arena_backup/backup_$(date +'%Y-%m-%d_%H-%M-%S')";
	ls -1t "Arena_backup" | tail -n +4 | xargs -I {} rm -rf "Arena_backup/{}" ;;	    
	4) while IFS='=' read -r key value;
       	do 
	echo "$key=$value" 
	done < "settings.conf" ;; 
	5) echo "Exiting ..."; exit 0 ;;
	*) echo "invalid entry" ;; 
esac 
done 
}

menu_with_backup
