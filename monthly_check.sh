#!/bin/bash

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
last="$project_dir/last_run.txt"
analyzer="$project_dir/log_analyzer.sh"

check_monthly(){

	day=$(date +%d)
	end_date=$(date +%Y-%m-25)
	if (( 10#$day < 25 )); then
		end_date=$(date -d "$end_date -1 month" +%F)
	fi
	saved=$(cat "$last" 2> /dev/null)

	if  [[ "$saved" != "$end_date" ]]; then
		echo 
		echo "--------------------------------"
		echo "Monthly login analyzsis is due."
		echo "--------------------------------"

		if bash "$analyzer"; then
			echo "$end_date" > "$last"
			echo "-----------------------"
			echo "Month report is ready!"
			echo "-----------------------"
		else
			echo "--------------------------"
			echo "Monthly analysis failed!!"
			echo "--------------------------"
			return 1
		fi
	
	fi
}

check_monthly

