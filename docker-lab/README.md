# Docker Lab

Practice environment for WordPress migrations. Safe to break things and start over.

## Setup

```bash
docker-compose up -d
```

This starts:
- WordPress 6.9.4 on http://localhost:8080
- MySQL 8.0 on port 3306
- phpMyAdmin on http://localhost:8081

## Access

**WordPress Admin:**
- URL: http://localhost:8080/wp-admin
- Username: admin
- Password: password

**phpMyAdmin:**
- URL: http://localhost:8081
- Server: db
- Username: root
- Password: rootpassword

**MySQL Direct:**
```bash
docker exec -it wordpress-lab-db-1 mysql -u root -prootpassword wordpress
```

## Practice Scenarios

### 1. Database Backup
```bash
docker exec wordpress-lab-db-1 mysqldump -u root -prootpassword wordpress > backup.sql
```

### 2. Database Restore
```bash
cat backup.sql | docker exec -i wordpress-lab-db-1 mysql -u root -prootpassword wordpress
```

### 3. File Extraction
```bash
docker cp wordpress-lab-wordpress-1:/var/www/html/wp-content/ ./wp-content-backup/
```

### 4. Search-Replace
```bash
docker exec wordpress-lab-wordpress-1 wp search-replace \
  'http://localhost:8080' \
  'http://newsite.com' \
  --dry-run \
  --all-tables \
  --allow-root \
  --path=/var/www/html
```

## Reset Everything

```bash
docker-compose down -v
docker-compose up -d
```

This deletes all data and starts fresh.

## Extraction Checklist

See `extraction-checklist.md` for step-by-step extraction workflow.
