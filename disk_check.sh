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


