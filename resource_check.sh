#!/bin/bash

check_disk(){
	local limit=80
	local percentage mount usage
	df --output=pcent,target -x tmpfs -x devtmpfs | tail -n +2 | while read -r percentage mount; do
		
		usage="${percentage%\%}"	

		if [ "$usage" -ge "$limit" ]; then
			echo "<WARNING>: $mount is ${usage}% full."
		else
			echo "<ok>: $mount is ${usage}% full"
		fi

	done
}

check_memory(){
	local limit=80
	local usage
	usage=$(free -m | awk '/Mem:/ {printf "%.0f", (($2-$7)/$2)*100}')

	if [ "$usage" -ge "$limit" ]; then 
		echo "<WARNING>: Memory is ${usage}% used."
	else 
		echo "<ok>: Memory is ${usage}% used."
	fi
}

