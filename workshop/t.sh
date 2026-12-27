#!/bin/sh
# t.sh Addon tabs [steps] [before]: build, test, draw to /tmp/a.png
cd "$(dirname "$0")"; rm -f /tmp/a.png; python3 tools/build.py $1 && python3 tools/run.py $1; [ -n "$2" ] && python3 tools/look.py $1 /tmp/a.png "$4" "$2" ${3:+"$3"}
