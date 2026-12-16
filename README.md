# Antivirus Lab

## Overview

This project is a simple antivirus system written in Bash for Linux. It monitors a folder and checks files for suspicious extensions or keywords. If a malicious file is found, it is moved to a quarantine folder.

The project also includes a restore tool, a Makefile to simplify running the scripts, and two bonus features: a cron job for scheduled scanning and a whitelist for safe files.

## Project Structure

```text
9321-lab2/
├── antivirusd.sh
├── restore.sh
├── antivirus-cron.sh
├── Makefile
├── README.md
├── whitelist.txt
├── cron.log
├── directory-info.last
├── directory-info.new
├── files/
└── quarantine/
```

- **antivirusd.sh:** Monitors the files folder and detects malicious files.
- **restore.sh:** Allows the user to restore or permanently delete quarantined files.
- **antivirus-cron.sh:** Runs a single antivirus scan using a cron job.
- **Makefile:** Makes running the scripts easier.
- **whitelist.txt:** Stores the names of safe files.
- **cron.log:** Stores the output from cron scans.
- **directory-info.last / directory-info.new:** Store directory information to detect changes.
- **files/:** The folder monitored by the antivirus.
- **quarantine/:** Stores detected malicious files.
- **README.md:** Explains how to set up and use the project.

`cron.log`, `directory-info.last`, and `directory-info.new` are generated during execution and may not exist before the first run.

## Prerequisites

This project was developed and tested on Ubuntu Linux.

The following tools are needed:

- **Bash:** To run the shell scripts.
- **Make:** To run the antivirus and restore tools easily.
- **Cron:** To schedule automatic antivirus scans.
- **Linux commands:** Such as grep, cp, rm, ls, and cmp.

To install Make and Cron on Ubuntu:

1. Update the package list: `sudo apt update`
2. Install the tools: `sudo apt install make cron`
3. Start and enable the Cron service: `sudo systemctl enable --now cron`

Bash and the basic Linux commands are normally available on Ubuntu.

## How to Run

Open a terminal and go to the project directory:

```bash
cd ~/9321-lab2
```

Create the monitored folder if it does not already exist:

```bash
mkdir -p files
```

The Makefile creates the `quarantine/` folder automatically when running the main targets.

### 1. Run the Antivirus

Use:

```bash
make antivirus
```

This runs `antivirusd.sh` with the arguments `files quarantine 5`.

The script checks files for malicious extensions or keywords. If a malicious file is found, it is copied to the quarantine folder and removed from the original folder.

The script checks for changes every 5 seconds.

Press `Ctrl + C` to stop the antivirus.

### 2. Run the Restore Tool

First, stop the antivirus daemon if it is running.

If the cron job is enabled, temporarily disable it as well by placing `#` at the beginning of its line in `crontab -e`.

This prevents an automatic scan while files are being restored.

Re-enable cron after finishing.

Use:

```bash
make restore
```

The script displays the files inside the quarantine folder and asks the user to select one.

The user has three options:

1. Restore the file to its original folder.
2. Permanently delete the file.
3. Return to the file list without making changes.

### 3. Detection Rules

The malicious file detection rules are defined inside the `scan_files()` function in `antivirusd.sh` and `antivirus-cron.sh`.

**Flagged extensions:** `.exe`, `.bat`, `.vbs`, `.scr`, `.ps1`

**Flagged keywords:** `virus`, `trojan`, `malware`, `worm`, `ransomware`

Keyword detection is case-insensitive.

A file is considered malicious if it matches at least one of these rules, unless it is whitelisted.

## Bonus 1 — Cron Job

The `antivirus-cron.sh` script performs one antivirus scan without an infinite loop.

Cron is used to run it automatically every minute at approximately second 23.

### Cron Setup

1. Make sure Cron is installed and running.
2. Make sure `antivirus-cron.sh`, `files/`, and `quarantine/` exist.
3. Open the Cron editor using `crontab -e`.
4. Add the following entry as one line:

```cron
* * * * * sleep 23 && cd /home/vboxuser/9321-lab2 && bash antivirus-cron.sh files quarantine >> /home/vboxuser/9321-lab2/cron.log 2>&1
```

5. Save and exit the editor.
6. Check the configuration using `crontab -l`.
7. Check scan results using `cat cron.log`.

The `sleep 23` command delays execution by 23 seconds because standard Cron schedules jobs by minute, not by second.

The path `/home/vboxuser/9321-lab2` is the path used in this setup. Update it if the project is moved or installed for another user.

Cron runs while the Ubuntu system and Cron service are running.

To disable the job, place `#` at the beginning of its Crontab line.

Remove `#` to enable it again.

### Third Friday of Every Month

To run the scan on the third Friday of each month at 12:31 AM, the following Crontab entry can be used:

```cron
31 0 15-21 * * [ "$(date +\%u)" -eq 5 ] && cd /home/vboxuser/9321-lab2 && bash antivirus-cron.sh files quarantine
```

Days 15–21 contain the third Friday of each month.

The additional condition checks that the current day is Friday (`5` in ISO weekday numbering).

In a crontab entry, the percent sign in `date +\%u` must be escaped.

This is an alternative schedule, not an additional job required for the every-minute configuration.

## Bonus 2 — Whitelist

The whitelist prevents restored files from being detected as malicious again.

When the user restores a file successfully using `restore.sh`, its filename is added to `whitelist.txt`.

Before scanning a file, the antivirus checks if its name exists in the whitelist using `grep -Fxq`.

If the filename is found, the antivirus skips that file even if its extension or contents match the malicious detection rules.

The whitelist is stored in a text file, so the saved filenames remain available after restarting the scripts.

The scripts use `whitelist.txt` from the current working directory, so they should be run from the project directory as shown in the instructions above.