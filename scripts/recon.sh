#!/bin/bash
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <target>"
    exit 1
fi

# Check required tools
for tool in nmap whatweb; do
	if ! command -v "$tool" &> /dev/null; then
		echo "Error: $tool is not installed."
		exit 1
	fi
done
# Create output directory
mkdir -p scans

# Generate timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Create output filename
OUTPUT="scans/${1}_${TIMESTAMP}"

echo "[+] Target: $1"
echo "[+] Output: $OUTPUT"  

echo "[+] Starting nmap scan..."
nmap -sC -sV -oA "$OUTPUT" "$1"

if [ "$?" -ne 0 ]; then
	echo "[-] Nmap scan failed"
	exit 1
fi

echo "[+] Nmap scan was completed"
echo "[+] Looking for open web ports..."

WEB_PORTS=$(grep -E '^[0-9]+/tcp[[:space:]]+open' "${OUTPUT}.nmap" | grep -E '(^|[[:space:]])(http[^[:space:]]*|https[^[:space:]]*|ssl/http)' | cut -d '/' -f 1)

# Run WhatWeb against discovered web ports
if [ -z "$WEB_PORTS" ]; then
    echo "[!] No open web ports found."
else
    for port in $WEB_PORTS; do
     SERVICE=$(grep -E "^${port}/tcp[[:space:]]+open" "${OUTPUT}.nmap" | awk '{print $3}')

	if [[ "$SERVICE" == *https* || "$SERVICE" == *ssl* ]]; then
   	 URL="https://$1:$port"
	else
    	URL="http://$1:$port"
	fi
        echo "[+] Running WhatWeb on $URL"
        whatweb "$URL"
    done
fi

	
