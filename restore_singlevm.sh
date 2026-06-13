#!/bin/bash

# -----------------------------------------
# VMware Fusion Single VM Restore Script
# Author: Copilot for S
# -----------------------------------------

# VM name to restore (must match folder name)
VM_NAME="$1"

if [ -z "$VM_NAME" ]; then
    echo "Usage: ./restore_single_vm.sh \"My VM.vmwarevm\""
    exit 1
fi

# Destination directory
DEST_DIR="$HOME/Documents/Virtual Machines"

# Backup sources
BACKUP_DRIVES=(
    "/Volumes/BlackSea/Backups/Fusion"
    "/Volumes/GrayGate/Backups/Fusion"
)

# Logging
LOGFILE="$HOME/fusion_restore_single.log"

echo "=== Single VM Restore Started: $(date) ===" | tee -a "$LOGFILE"

# Detect backup source
SRC=""
for d in "${BACKUP_DRIVES[@]}"; do
    if [ -d "$d/$VM_NAME" ]; then
        SRC="$d/$VM_NAME"
        break
    fi
done

if [ -z "$SRC" ]; then
    echo "VM not found on any backup drive." | tee -a "$LOGFILE"
    exit 1
fi

# Ensure no VMs are running
if pgrep -f "vmware-vmx" >/dev/null; then
    echo "⚠️  One or more VMs are still running. Shut them down before restoring." | tee -a "$LOGFILE"
    exit 1
fi

TARGET="$DEST_DIR/$VM_NAME"
mkdir -p "$TARGET"

echo "Restoring VM: $VM_NAME" | tee -a "$LOGFILE"
echo "From: $SRC" | tee -a "$LOGFILE"
echo "To:   $TARGET" | tee -a "$LOGFILE"

rsync -avh --delete \
    "$SRC/" "$TARGET/" | tee -a "$LOGFILE"

echo "✔ Single VM Restore Completed: $VM_NAME" | tee -a "$LOGFILE"
echo "=== Restore Finished: $(date) ===" | tee -a "$LOGFILE"
