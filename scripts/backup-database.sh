#!/bin/bash

# WordPress Database Backup Script
# Creates timestamped backup of WordPress database

# Usage: ./backup-database.sh USERNAME DATABASE_NAME
# Example: ./backup-database.sh root wordpress

if [ $# -lt 2 ]; then
    echo "Usage: $0 USERNAME DATABASE_NAME"
    echo "Example: $0 root wordpress"
    exit 1
fi

USERNAME=$1
DATABASE=$2
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR="backups"
BACKUP_FILE="${BACKUP_DIR}/${DATABASE}-backup-${TIMESTAMP}.sql"

# Create backup directory if it doesn't exist
mkdir -p $BACKUP_DIR

echo "Starting backup of database: $DATABASE"
echo "Backup file: $BACKUP_FILE"

# Run mysqldump (will prompt for password)
mysqldump -u $USERNAME -p $DATABASE > $BACKUP_FILE

if [ $? -eq 0 ]; then
    FILE_SIZE=$(ls -lh $BACKUP_FILE | awk '{print $5}')
    echo "✅ Backup complete: $BACKUP_FILE ($FILE_SIZE)"
    
    # Compress the backup
    gzip $BACKUP_FILE
    COMPRESSED_SIZE=$(ls -lh ${BACKUP_FILE}.gz | awk '{print $5}')
    echo "✅ Compressed: ${BACKUP_FILE}.gz ($COMPRESSED_SIZE)"
else
    echo "❌ Backup failed"
    exit 1
fi
