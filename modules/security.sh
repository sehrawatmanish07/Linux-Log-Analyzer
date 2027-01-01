#!/bin/bash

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
