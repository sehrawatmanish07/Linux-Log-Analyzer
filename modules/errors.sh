#!/bin/bash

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
