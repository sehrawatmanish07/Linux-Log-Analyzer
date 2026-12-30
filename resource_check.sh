#!/bin/bash

check_disk(){
	local limit=80
	local percentage mount usage output
	if ! output=$(df --output=pcent,target -x tmpfs -x devtmpfs | tail -n +2);then
	        echo "Disk check failed!!"
       		return 1
	fi

	if [ -z "$output" ];then
		echo "Disck check failed. NO file system found."
		return 1
	fi

	while read -r percentage mount; do
		
		usage="${percentage%\%}"	

		if [ "$usage" -ge "$limit" ]; then
			echo "<WARNING>: $mount is ${usage}% full."
		else
			echo "<ok>: $mount is ${usage}% full"
		fi

	done <<< "$output"
}

check_memory(){
	local limit=80
	local usage
	if ! usage=$(free -m | awk '/Mem:/ {printf "%.0f", (($2-$7)/$2)*100}'); then
		echo "Memory check failed!!"
		return 1
	fi

	if [ -z "$usage" ]; then
		echo "Memory check failed: no data"
		return 1
	fi

	if [ "$usage" -ge "$limit" ]; then 
		echo "<WARNING>: Memory is ${usage}% used."
	else 
		echo "<ok>: Memory is ${usage}% used."
	fi
}

check_service(){
	local failed
	if ! failed=$(systemctl --failed --legend=false --type=service --plain | awk '{print $1}'); then
		echo "Service check failed!"
		return 1
	fi
	
	if [ -z "$failed" ]; then 
		echo "<ok>: No failed services."
	else
		echo "<WARNING>: Failed service found and is ${failed}."
	fi
}

