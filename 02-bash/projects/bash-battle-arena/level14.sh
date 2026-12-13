#!/bin/bash



set -euo pipefail

menu(){

local user_entry
while true; do
echo "here's your menu, enter the number desired for a system task"
echo "------------------------------------------------------------"
echo "1. Check disk space"
echo "2. Show system uptime"
echo "3. list users"
echo "4. exit"
read -rp "Enter your choice 1-4 : " user_entry 
case "$user_entry" in
	1) df -h ;;
	2) uptime ;;
	3) who ;;
	4) echo "Exiting ..."; exit 0 ;;
	*) echo "invalid option, try again.";;
esac
done 
}

menu 
