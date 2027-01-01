#!/bin/bash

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
