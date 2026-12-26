#!/bin/bash

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
last="$project_dir/last_run.txt"
analyzer="$project_dir/log_analyzer.sh"

check_monthly(){

	current=$(date +%Y-%m)
	day=$(date +%d)
	last_month=$(cat "$last" 2> /dev/null)

	if (( 10#$day >= 25 )) && [[ "$current" != "$last_month" ]]; then
		echo
		echo "--------------------------------"
		echo "Monthly login analyzsis is due."
		echo "--------------------------------"

		if bash "$analyzer"; then
			date +%Y-%m > "$last"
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

