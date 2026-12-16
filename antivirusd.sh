#!/bin/bash
folder="$1"
malicious="$2"
interval="$3"
if [ "$#" -ne 3 ]; then
echo "error,must have 3 arguments"
exit 1  #ends the script
fi

if [ ! -d "$folder" ]; then
echo "error,folder not found"
exit 1
fi 
if ! mkdir -p "$malicious"; then
    echo "Error: cannot create quarantine directory"
    exit 1
fi
if [[ ! "$interval" =~ ^[0-9]+$ ]]; then
echo "you must enter a number"
exit 1
fi
if [ "$interval" -le 0 ]; then
echo "must be bigger than 0"
exit 1
fi
scan_files() {
for file in "$folder"/*; do
if [ -f "$file" ]; then #-f= checking if it is a regular file
if [ -f whitelist.txt ] && grep -Fxq "${file##*/}" whitelist.txt; then
    continue #-f search for the string exactly
             #-x lazem el satr kolo yetabe2 esm el malaf bezabt
             #-q dont print the result
fi
is_malicious=false
if [[ "$file" == *.exe || "$file" == *.bat || "$file" == *.vbs || "$file" == *.scr ||"$file" == *.ps1  ]]; then
is_malicious=true
fi
if grep -iq "virus" "$file" || grep -iq "trojan" "$file" || grep -iq "malware" "$file" || grep -iq "worm" "$file" || grep -iq "ransomware" "$file"; then
is_malicious=true
fi
if [ "$is_malicious" = true ]; then
if cp "$file" "$malicious/"; then #/ 3ashan lazem folder
if rm "$file"; then
    echo "$file is malicious and it is DELETED"
else
    echo "Failed to delete: $file"
fi
else
echo "copy failed: $file"
fi
fi
fi
done
}
scan_files
ls -l "$folder" > directory-info.last
while true; do 
sleep "$interval"
ls -l "$folder" > directory-info.new
if cmp -s directory-info.last directory-info.new; then
    echo "no changes"
else
    status=$?

    if [ "$status" -eq 1 ]; then
        echo "changed"
        scan_files
       cp directory-info.new directory-info.last
    else
        echo "Error comparing snapshots"
        exit 1
    fi
fi
done













