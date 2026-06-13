#!/bin/bash

# -----------------------------------------
# VMware Fusion VM Restore Script (macOS)
# Author: Copilot for S
# -----------------------------------------

# Destination where Fusion stores VMs
DEST_DIR="$HOME/Documents/Virtual Machines"

# Backup sources
BACKUP_DRIVES=(
    "/Volumes/BlackSea/Backups/Fusion"
    "/Volumes/GrayGate/Backups/Fusion"
)

# Logging
LOGFILE="$HOME/fusion_restore.log"

echo "=== Fusion Restore Started: $(date) ===" | tee -a "$LOGFILE"

# Detect backup source
SRC=""
for d in "${BACKUP_DRIVES[@]}"; do
    if [ -d "$d" ]; then
        SRC="$d"
        break
    fi
done

if [ -z "$SRC" ]; then
    echo "No backup drive found. Please mount BlackSea or GrayGate." | tee -a "$LOGFILE"
    exit 1
fi

echo "Restore source: $SRC" | tee -a "$LOGFILE"
mkdir -p "$DEST_DIR"

# Ensure no VMs are running
if pgrep -f "vmware-vmx" >/dev/null; then
    echo "⚠️  One or more VMs are still running. Shut them down before restoring." | tee -a "$LOGFILE"
    exit 1
fi

# Perform restore
for vm in "$SRC"/*.vmwarevm; do
    [ -e "$vm" ] || continue

    VM_NAME=$(basename "$vm")
    TARGET="$DEST_DIR/$VM_NAME"

    echo "→ Restoring: $VM_NAME" | tee -a "$LOGFILE"

    rsync -avh --delete \
        "$vm/" "$TARGET/" | tee -a "$LOGFILE"

    echo "✔ Restored: $VM_NAME" | tee -a "$LOGFILE"
done

echo "=== Restore Finished: $(date) ===" | tee -a "$LOGFILE"
