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
while true; do
count=1
files=()
for file in "$malicious"/*; do
if [ -f "$file" ]; then
files+=("$file")
echo "$count. ${file##*/}" #{file##*/}"byetba3 esm el malaf men gheir path
((count++))
fi
done
if [ "$count" -eq 1 ]; then
echo "No malicious files to review."
exit 0
fi
echo "Choose a file:"
if ! read -r choice; then
    exit 0
fi

if [[ ! "$choice" =~ ^[0-9]+$ ]]; then
    echo "Invalid choice"
    continue
fi

if [ "$choice" -lt 1 ] || [ "$choice" -ge "$count" ]; then
    echo "Invalid choice"
    continue
fi
index=$((choice - 1))
selected_file="${files[index]}"

echo "1. Restore file"
echo "2. Permanently delete file"
echo "3. Go back to list"

if ! read -r action; then
    exit 0
fi
case "$action" in
1)
if mv "$selected_file" "$folder/"; then
echo "Restored ${selected_file##*/} to $folder."
echo "${selected_file##*/}" >> whitelist.txt
fi
;;
2)
if rm "$selected_file"; then
    echo "${selected_file##*/} permanently deleted."
else
    echo "Failed to delete ${selected_file##*/}"
fi
;;
3)
continue
;;
esac
done

