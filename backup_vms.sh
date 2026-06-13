#!/bin/bash

# -----------------------------------------
# VMware Fusion VM Backup Script (macOS)
# Author: Copilot for S
# -----------------------------------------

# Source location of VMware Fusion VMs
SOURCE_DIR="$HOME/Documents/Virtual Machines"

# Backup destinations
DEST_DRIVES=(
    "/Volumes/BlackSea/Backups/Fusion"
    "/Volumes/GrayGate/Backups/Fusion"
)

# Logging
LOGFILE="$HOME/fusion_backup.log"

echo "=== Fusion Backup Started: $(date) ===" | tee -a "$LOGFILE"

# Detect available backup drive
DEST=""
for d in "${DEST_DRIVES[@]}"; do
    if [ -d "$(dirname "$d")" ]; then
        DEST="$d"
        break
    fi
done

if [ -z "$DEST" ]; then
    echo "No backup drive found. Please mount BlackSea or GrayGate." | tee -a "$LOGFILE"
    exit 1
fi

mkdir -p "$DEST"
echo "Backup destination: $DEST" | tee -a "$LOGFILE"

# Ensure no VMs are running
if pgrep -f "vmware-vmx" >/dev/null; then
    echo "⚠️  One or more VMs are still running. Shut them down before backing up." | tee -a "$LOGFILE"
    exit 1
fi

# Perform backup
for vm in "$SOURCE_DIR"/*.vmwarevm; do
    [ -e "$vm" ] || continue

    VM_NAME=$(basename "$vm")
    TARGET="$DEST/$VM_NAME"

    echo "→ Backing up: $VM_NAME" | tee -a "$LOGFILE"

    rsync -avh --delete \
        --exclude="*.lck" \
        "$vm/" "$TARGET/" | tee -a "$LOGFILE"

    echo "✔ Completed: $VM_NAME" | tee -a "$LOGFILE"
done

echo "=== Backup Finished: $(date) ===" | tee -a "$LOGFILE"
