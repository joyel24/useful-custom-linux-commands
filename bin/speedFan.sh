#!/bin/bash
TEMP_STEP1=60
TEMP_STEP2=76
DISABLE_BIOS=0
SPEED=0
ATTEMPTS_TO_TURN_ON=0
MIN_ATTEMPTS=4

sudo dellfan disable 0
while true
do

    #temp=`expr $(cat /sys/class/thermal/thermal_zone10/temp | awk '{print $1/1000}')`
    dir=/sys/class/thermal
    for zone in `find $dir -name thermal_zone* -exec basename {} \; `
    do
        type=$(</$dir/$zone/type)
        temp=$(<$dir/$zone/temp)
        if  [[ "$type" =~ x86_pkg_temp ]]
        then
            if [ ! -z $temp ]; then
            temp=${temp:0:2}
            printf "%s : %s -> " $type $temp
            break
            fi
        fi
    done

    echo $temp
    echo attemts $ATTEMPTS_TO_TURN_ON -- speed $SPEED -- disable $DISABLE_BIOS
    if [ $temp -lt $TEMP_STEP1 ]
    then
        ATTEMPTS_TO_TURN_ON=0
        if [ $DISABLE_BIOS -ne 0 ]
        then
            sudo dellfan disable 0
            DISABLE_BIOS=0
            SPEED=0
        fi
    elif [ $temp -lt $TEMP_STEP2 ]
    then
        ATTEMPTS_TO_TURN_ON=$((ATTEMPTS_TO_TURN_ON+1))
        if [ $DISABLE_BIOS -ne 1 ] && [ $ATTEMPTS_TO_TURN_ON -gt $MIN_ATTEMPTS ]
        then
            DISABLE_BIOS=1
            sudo dellfan disable 1
        fi
        if [ $SPEED -ne 1 ] && [ $ATTEMPTS_TO_TURN_ON -gt $MIN_ATTEMPTS ]
        then
            SPEED=1
            sudo dellfan 1
        fi
    else
        ATTEMPTS_TO_TURN_ON=$(($MIN_ATTEMPTS-1))
        if [ $DISABLE_BIOS -ne 1 ]
        then
            DISABLE_BIOS=1
            sudo dellfan disable 1
        fi
        if [ $SPEED -ne 2 ]

        then
            SPEED=2
            sudo dellfan 2
        fi
    fi
    sleep 5
    echo -- -- --
done
