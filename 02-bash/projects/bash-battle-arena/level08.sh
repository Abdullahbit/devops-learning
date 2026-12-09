#!/bin/bash
set -euo pipefail
search_script(){

	local search_term="$1"
	local dir_path="$2"
grep -l "$search_term" "$dir_path"/*.log 2>/dev/null || echo "no matching .log files found"
	
}

search_script "lit" "./test.log"
