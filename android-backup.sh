#!/bin/bash

###############################################################################
# Android Backup Utility
#
# Purpose:
#   Back up the important data from an Android phone to my external drive.
#
# Why this exists:
#   I got tired of manually copying folders every time I wanted a backup.
#   This script detects the phone automatically, creates a dated backup
#   location and only copies files that are new or have changed.
#
# Requirements:
#   - Phone connected via USB (MTP)
#   - Phone unlocked
#   - External Toshiba drive mounted
#   - rsync installed
#
# Created by: George
###############################################################################

# Exit immediately if a command fails.
# Treat unset variables as errors.
# If a command in a pipe fails, fail the whole pipeline.
set -euo pipefail

###############################################################################
# Configuration
###############################################################################

# Root location where all phone backups will live.
DEST_ROOT="/run/media/$USER/TOSHIBA EXT/Phone"

# Timestamp used for both the backup folder and log file.
DATE=$(date +"%Y-%m-%d_%H%M")

# Example:
# /Phone/Backups/2026-07-30_1545
BACKUP_DIR="$DEST_ROOT/Backups/$DATE"

# Store logs separately so they're easy to review later.
LOG_DIR="$DEST_ROOT/Logs"

# Create the folders if they don't already exist.
mkdir -p "$BACKUP_DIR"
mkdir -p "$LOG_DIR"

# Every backup gets its own log.
LOGFILE="$LOG_DIR/backup_$DATE.log"

###############################################################################
# Script Header
###############################################################################

echo "========================================" | tee "$LOGFILE"
echo "        Android Backup Utility" | tee -a "$LOGFILE"
echo "========================================" | tee -a "$LOGFILE"
echo "Started: $(date)" | tee -a "$LOGFILE"

###############################################################################
# Locate the phone
#
# Fedora mounts Android phones under:
#
# /run/user/<UID>/gvfs/mtp:host=...
#
# Rather than hardcoding the device ID, find the first MTP device that's
# currently mounted. This means the script should continue working even if
# I replace my phone in the future.
###############################################################################

PHONE=$(find "/run/user/$UID/gvfs" \
-maxdepth 1 \
-type d \
-name "mtp:*" \
| head -n1)

if [ -z "$PHONE" ]; then
    echo
    echo "No Android phone detected."
    echo "Is it unlocked and mounted?"
    exit 1
fi

# Most Android phones expose the actual storage beneath
# an "Internal storage" folder.
PHONE="$PHONE/Internal storage"

###############################################################################
# Folders to back up
#
# If I decide to add another folder later, I only need to add it here.
###############################################################################

declare -a DIRS=(
"DCIM"
"Pictures"
"Movies"
"Music"
"Download"
"Documents"
"Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Images"
"Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Video"
"Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Audio"
"Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Documents"
"Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Voice Notes"
"Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Stickers"
"Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Animated Gifs"
)

###############################################################################
# Main Backup Loop
###############################################################################

TOTAL=0

for DIR in "${DIRS[@]}"
do

    # Build the full source path on the phone.
    SRC="$PHONE/$DIR"

    # Some folders might not exist depending on the phone or apps installed.
    # That's expected, so skip them rather than treating it as an error.
    if [ -d "$SRC" ]; then

        echo
        echo "Backing up:"
        echo "  $DIR"

        # Mirror the same folder structure on the backup drive.
        mkdir -p "$BACKUP_DIR/$DIR"

        # rsync is used instead of cp because:
        #
        # - It's much faster after the first backup.
        # - It preserves timestamps.
        # - It resumes better if something interrupts the copy.
        # - It shows progress.
        #
        rsync \
            -a \
            -h \
            --delete-delay \
            --info=progress2 \
            "$SRC/" \
            "$BACKUP_DIR/$DIR/" \
            | tee -a "$LOGFILE"

        ((TOTAL++))

    else

        echo "Skipping missing folder:"
        echo "  $DIR" | tee -a "$LOGFILE"

    fi

done

###############################################################################
# Update the "Latest" shortcut.
#
# Rather than remembering the latest backup date, I can always browse:
#
# Phone/Latest
#
# which points to the newest backup.
###############################################################################

ln -sfn "$BACKUP_DIR" "$DEST_ROOT/Latest"

###############################################################################
# Finished
###############################################################################

echo
echo "========================================"
echo "Backup Complete"
echo "========================================"
echo
echo "Folders processed : $TOTAL"
echo "Backup location   : $BACKUP_DIR"
echo "Log file          : $LOGFILE"
echo "Finished          : $(date)"
