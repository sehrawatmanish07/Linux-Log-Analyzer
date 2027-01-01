#!/bin/bash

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
                echo "  Load has reached your limit."
        else
                echo "<ok>: 15-minute load is ${usage}% of CPU capacity."
        fi
}
