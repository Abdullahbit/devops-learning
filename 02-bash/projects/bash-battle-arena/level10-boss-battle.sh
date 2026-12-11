#!/bin/bash

set -euo pipefail
create_and_check(){

	local parent_dir="Arena_boss"

	mkdir -p "$parent_dir" 
	for ((i=1;i<=5;i++))
	do
	 touch $parent_dir/file"$i".txt
 	local lines=$(($RANDOM % 11 + 10)) 
	for ((j=1;j<=$lines;j++))
	do 
		echo "line: $j" >> $parent_dir/file"$i".txt
	done
 
done 
ls -lSr $parent_dir
mkdir -p Victory_Archive
	for file in "$parent_dir"/*.txt; do
	    if grep -l "Victory" "$file" ; then
		    mv "$file" Victory_Archive/
		    echo "$file moved to Victory_Archive"
	    else 
		    echo "nothing was having the word Victory, Archive empty"
fi	
done
}


create_and_check

