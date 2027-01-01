#!/bin/bash

set -o pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"


for module in "$script_dir"/modules/*.sh; do
	#shellcheck source=/dev/null 
	source "$module" || exit 1
done

check_enviroment(){
		
	echo "Checking enviroment requirements....." 


	if  ! command -v wtmpdb &> /dev/null; then
		echo "[ERROR] wtmpdb command not found"
		return 1
	fi

	echo "[OK] wtmpdb is installed"

	
	if [ ! -f /var/log/wtmp.db ]; then 
		echo "Login database not found"
		return 1
	fi

	echo " Login database found"

	echo "Enviroment check completed"
	return 0
}

getting_records(){
	echo "Now, Extracting the Logs......"

		
	Report_dir="$HOME/log_analyzer/reports"
	log_file="$Report_dir/login_records.json"
	mkdir -p "$Report_dir"

	local day
	day=$(date +%d)
	end_date=$(date +%Y-%m-25)

	if (( 10#$day < 25 )); then
		end_date=$(date -d "$end_date -1 month" +%F)
	fi

	start_date=$(date -d "$end_date -1 month" +%F)

	#shellcheck disable=SC2024

	if ! sudo wtmpdb last -j -s "$start_date" -t "$end_date" > "$log_file"; then
		echo "Log collection failed."
		return 1
	fi

	if [ ! -s "$log_file" ]; then 
		echo "[ERROR] Login records are empty or unavailable."
		return 1
	fi

	if ! jq empty "$log_file" 2> /dev/null; then
		echo "Invalid JSON data"
		return 1
	fi

	echo "Log collection successful!!"

	return 0
}

analysis(){
	
	echo "Starting login records analysis......"

	if [ ! -s "$log_file" ]; then 
		echo "Login records file missing or empty"
		return 1
	fi

	if !  jq empty "$log_file" 2> /dev/null; then
		echo "Invalid JSON data"
		return 1
	fi

	total_login=$(jq '.entries | length' "$log_file")


	if [ "$total_login" -eq 0 ]; then
		echo "No login records available."
		return 1
	fi


	uniq_username=$(jq '.entries[].user' "$log_file" | sort -u | wc -l)
	
	uniq_username_list=$(jq -r '.entries[].user' "$log_file" | sort | uniq -c)
	
	most_frequent_username=$(echo "$uniq_username_list" | sort -nr | head -n 1)
	
	
	uniq_hostname=$(jq '.entries[].hostname' "$log_file" | sort -u | wc -l)

	if ! uniq_hostname_list=$(jq -r '.entries[].hostname' "$log_file" | sort | uniq -c); then 
		echo "Hostname analysis failed."
		return 1
	fi
	
	lightdm_count=$(jq '[.entries[] | select(.user == "lightdm")] | length' "$log_file")

	missing_hostname=$(jq '[.entries[] | select(.hostname == "")] | length' "$log_file") 

	
	missing_percentage=$(awk -v missing="$missing_hostname" -v total="$total_login" 'BEGIN { print  (missing / total)*100}')

	echo "Login Records Analysis Completed."

	return 0
}

generate_report(){
	report_date=$(date +%F)
	report_time=$(date +"%H:%M:%S")
	
	report_file="$Report_dir/login_records_${report_date}.txt"


	local disk memory services load errors security overall_status 
	failed_checks=0

	disk=$(check_disk) || ((failed_checks++))
	memory=$(check_memory) || ((failed_checks++))
	services=$(check_service) || ((failed_checks++))
	load=$(check_load) || ((failed_checks++))
	errors=$(check_errors) || ((failed_checks++))
	security=$(check_security) || ((failed_checks++))

	if (( failed_checks > 0 )); then
		overall_status="INCOMPLETE"
	elif grep -q "<WARNING>" <<< "$disk $memory $services $load $errors $security"; then
		overall_status="WARNING"
	else 
		overall_status="OK"
	fi


	{
		echo "============================================"
		echo "            Linux Login Analysis "
		echo "============================================"

		echo "Report Period  : $start_date to $end_date"
		echo "Report Date    : $report_date"
		echo "Report time    : $report_time"
		echo "Overall Status : $overall_status"
		echo "Failed Checks  : $failed_checks"
		echo "============================================"

		echo 
		echo "1. LOGIN SUMMARY"
		echo "----------------"
		echo
		echo "Total Login Records        :  $total_login"
		echo "Unique Usernames           :  $uniq_username"
		echo "Most Frequent Username     :  $most_frequent_username"

		echo 
		echo "2. HOSTNAME ANALYSIS"
		echo "--------------------"
		echo
		echo "Unique Hostnames           :  $uniq_hostname"
		echo "Hostname Distribution      :"
		echo "$uniq_hostname_list"

		echo 
		echo "3. MISSING HOSTNAME ANALYSIS"
		echo "----------------------------"
		echo 
		echo "Missing Hostnames          :  $missing_hostname"
		echo "Missing Percentage         :  ${missing_percentage}%"

		echo 
		echo "4. SYSTEM OBSERVATION"
		echo "---------------------"
		echo
		if [ "$lightdm_count" -gt 0 ]; then
			echo "LightDM is a graphical display manager."
	        	echo "Its presence in login records is consistent" 
			echo "with graphical login-session bookkeeping."
	        	echo "It should not automatically be classified as suspicious activity."
		else
			echo "No special observation"
		fi
		echo
		echo "5. DISK USAGE"
		echo "-------------"
		echo
		echo "$disk"
		echo
		echo "6. MEMORY USAGE"
		echo "---------------"
		echo
		echo "$memory"
		echo
		echo "7. FAILED SERVICE"
		echo "-----------------"
		echo
		echo "$services"
		echo
		echo "8. SYSTEM LOAD"
		echo "--------------"
		echo
		echo "$load"
		echo
		echo "9. SYSTEM ERRORS"
		echo "----------------"
		echo
		echo "$errors"
		echo
		echo "10. SECURITY EVENTS"
		echo "-------------------"
		echo
		echo "$security"
		echo
		echo "============================================"
		echo "        END OF REPORT"
		echo "============================================"
	} > "$report_file"

	if [ ! -s "$report_file" ]; then
		echo "Report generation failed."
		return 1
	fi

	echo "Report Generated: $report_file"

	cat "$report_file"

	return 0
}

main(){
	echo "==================================="
	echo "     LINUX LOGIN ANALYZER"
	echo "==================================="

	if ! check_enviroment; then
		echo "[ERROR] Enviroment check failed."
		exit 1
	fi

	if ! getting_records; then 
		echo "[ERROR] Failed to collect login records."
		exit 1
	fi

	if ! analysis; then
		echo "[ERROR] Login records analysis failed."
		exit 1
	fi

	if ! generate_report; then 
		echo "[ERROR] Report generation failed."
		exit 1
	fi

	echo


        if (( failed_checks > 0 )); then
		echo "[WARNING] Report created, but $failed_checks check(s) failed."
		exit 2
	else	
		echo "[SUCCESS] All checks ran. See Overall Status in the report."
	fi
	echo "[INFO] Login analysis report is ready."

	exit 0
}

main "$@"
