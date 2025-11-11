#!/bin/bash

TIMEOUT=100
SLEEP=0.1
echo -n "Waiting up to $(($TIMEOUT/10)) seconds for snapd startup "
while [ "$(systemctl status snapd.socket >/dev/null 2>&1; echo $?)" != "0" ]; do
    echo -n "."
    sleep $SLEEP
    if [ "$TIMEOUT" -le "0" ]; then
        echo " Timed out!"
    fi
    TIMEOUT=$(($TIMEOUT-1))
done
echo " done"

snap install core --edge

snap install hello-world

echo "container started ..."

/snap/bin/hello-world