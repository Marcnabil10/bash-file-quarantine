#!/bin/bash
folder="$1"
malicious="$2"
if [ "$#" -ne 2 ]; then
    echo "Error: must have 2 arguments"
    exit 1
fi
if [ ! -d "$folder" ] || [ ! -d "$malicious" ]; then
echo "folder not found"
exit 1 
fi
scan_files() {
for file in "$folder"/*; do
if [ -f "$file" ]; then #-f= checking if it is a regular file
if [ -f whitelist.txt ] && grep -Fxq "${file##*/}" whitelist.txt; then
    continue #-f search for the string exactly
             #-x lazem el satr kolo yetabe2 esm el malaf bezabt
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