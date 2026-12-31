#!/bin/bash

check_disk(){
	local limit=80
	local percentage mount usage output
	if ! output=$(df --output=pcent,target -x tmpfs -x devtmpfs | tail -n +2);then
	        echo "Disk check failed!!"
       		return 1
	fi

	if [ -z "$output" ];then
		echo "Disk check failed. NO file system found."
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

check_load(){
	local limit=100
	local usage
	if ! usage=$(cat /proc/loadavg | awk -v cores="$(nproc)" '{printf "%.0f\n", ($3/cores)*100}'); then
		echo "Load check failed"
		return 1
	fi

	if [ -z "$usage" ]; then
		echo "Load check failed: no data."
		return 1
	fi

	if [ "$usage" -ge "$limit" ]; then 
		echo "<WARNING>: 15-minute load is ${usage}% of CPU capacity." 
		echo "	Load has reached your limit."
	else
		echo "<ok>: 15-minute load is ${usage}% of CPU capacity."
	fi
}

check_errors(){
	local output total top

	if [ -z "$start_date" ] || [ -z  "$end_date" ]; then
		echo "Error check failed: dates are not set."
		return 1
	fi

	if ! output=$(sudo journalctl -p err --since "$start_date" --until "$end_date" -q -o json); then
		echo "Error check failed!!"
		return 1
	fi

	if [ -z  "$output" ]; then
		echo "<ok>: No errors found."
		return 0
	fi

	total=$(wc -l <<< "$output")

	if ! top=$(jq -r '.SYSLOG_IDENTIFIER // "unknown"' <<< "$output" | sort | uniq -c | sort -nr  | head -n 5); then
		echo "Error check failed: could not read the journal data."
		return 1
	fi

	echo "<WARNING>: $total error entries found."
	echo "Top 5 Sources: "
	echo "$top"
}

check_security(){
	local output count
	local limit=0
	
	if [ -z "$start_date" ] || [ -z "$end_date" ]; then
		echo "Security check failed: dates not set."
		return 1
	fi
	
	if ! output=$(sudo journalctl -t sudo --since "$start_date" --until "$end_date" -q); then
		echo "Security check failed!!"
		return 1
	fi

	count=$(grep -c "authentication failure" <<< "$output")

	if [ "$count" -gt "$limit" ]; then
		echo "<WARNING>: $count sudo authentication failure message found."
	else 
		echo "<ok>: No sudo authentication failures found."
	fi
}

