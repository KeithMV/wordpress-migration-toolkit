#!/bin/bash

# WordPress Database Restore Script
# Restores database from backup file

# Usage: ./restore-database.sh USERNAME DATABASE_NAME BACKUP_FILE
# Example: ./restore-database.sh root wordpress backups/wordpress-backup-20260511-143022.sql.gz

if [ $# -lt 3 ]; then
    echo "Usage: $0 USERNAME DATABASE_NAME BACKUP_FILE"
    echo "Example: $0 root wordpress backups/wordpress-backup-20260511-143022.sql.gz"
    exit 1
fi

USERNAME=$1
DATABASE=$2
BACKUP_FILE=$3

# Check if backup file exists
if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ Backup file not found: $BACKUP_FILE"
    exit 1
fi

echo "⚠️  WARNING: This will overwrite database: $DATABASE"
echo "Backup file: $BACKUP_FILE"
read -p "Are you sure? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Restore cancelled"
    exit 0
fi

echo "Starting restore..."

# Check if file is compressed
if [[ $BACKUP_FILE == *.gz ]]; then
    echo "Decompressing and restoring..."
    gunzip < $BACKUP_FILE | mysql -u $USERNAME -p $DATABASE
else
    echo "Restoring..."
    mysql -u $USERNAME -p $DATABASE < $BACKUP_FILE
fi

if [ $? -eq 0 ]; then
    echo "✅ Restore complete"
else
    echo "❌ Restore failed"
    exit 1
fi
