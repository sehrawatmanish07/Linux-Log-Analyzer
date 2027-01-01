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
