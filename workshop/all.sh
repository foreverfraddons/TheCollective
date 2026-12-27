cd "$(dirname "$0")"; python3 tools/build.py; for a in $(ls addons); do python3 tools/run.py $a > /tmp/r.txt 2>&1 || cat /tmp/r.txt; done; echo checked
