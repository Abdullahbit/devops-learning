#!/bin/bash
set -euo pipefail

check_file(){
local the_file="Battlefield/knight.txt"

mkdir -p Battlefield
touch Battlefield/{knight,sorcerer,rogue}.txt

if [[ -f "$the_file" ]] ;then
	mkdir -p Archive
	mv "$the_file" Archive
       	
fi 

ls Battlefield Archive 
}

check_file

