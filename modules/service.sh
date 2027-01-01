#!/bin/bash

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
