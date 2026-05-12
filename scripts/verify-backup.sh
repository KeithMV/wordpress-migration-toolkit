#!/bin/bash

# Verify WordPress Database Backup
# Checks if backup file is valid and can be imported

# Usage: ./verify-backup.sh BACKUP_FILE
# Example: ./verify-backup.sh backups/wordpress-backup-20260511-143022.sql.gz

if [ $# -lt 1 ]; then
    echo "Usage: $0 BACKUP_FILE"
    echo "Example: $0 backups/wordpress-backup-20260511-143022.sql.gz"
    exit 1
fi

BACKUP_FILE=$1

# Check if file exists
if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ File not found: $BACKUP_FILE"
    exit 1
fi

echo "Verifying backup: $BACKUP_FILE"
echo ""

# Check file size
FILE_SIZE=$(ls -lh $BACKUP_FILE | awk '{print $5}')
echo "File size: $FILE_SIZE"

# Check if compressed
if [[ $BACKUP_FILE == *.gz ]]; then
    echo "Format: Compressed (gzip)"
    
    # Test gzip integrity
    gzip -t $BACKUP_FILE 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✅ Compression valid"
    else
        echo "❌ Compression corrupted"
        exit 1
    fi
    
    # Check SQL content
    echo ""
    echo "First 10 lines:"
    gunzip < $BACKUP_FILE | head -n 10
    
    echo ""
    echo "Last 5 lines:"
    gunzip < $BACKUP_FILE | tail -n 5
    
    # Count tables
    TABLE_COUNT=$(gunzip < $BACKUP_FILE | grep "CREATE TABLE" | wc -l)
    echo ""
    echo "Tables found: $TABLE_COUNT"
    
else
    echo "Format: Uncompressed SQL"
    
    # Check SQL content
    echo ""
    echo "First 10 lines:"
    head -n 10 $BACKUP_FILE
    
    echo ""
    echo "Last 5 lines:"
    tail -n 5 $BACKUP_FILE
    
    # Count tables
    TABLE_COUNT=$(grep "CREATE TABLE" $BACKUP_FILE | wc -l)
    echo ""
    echo "Tables found: $TABLE_COUNT"
fi

# Check for completion marker
if [[ $BACKUP_FILE == *.gz ]]; then
    COMPLETED=$(gunzip < $BACKUP_FILE | tail -n 5 | grep -c "Dump completed")
else
    COMPLETED=$(tail -n 5 $BACKUP_FILE | grep -c "Dump completed")
fi

if [ $COMPLETED -gt 0 ]; then
    echo "✅ Backup completed successfully"
else
    echo "⚠️  Warning: No completion marker found (backup may be incomplete)"
fi

echo ""
echo "Verification complete"
