# WordPress Migration Cheat Sheet
**Print this and keep it with you during migrations**

---

## PRE-MIGRATION CHECKLIST

```
□ Get full cPanel/hosting credentials
□ Get FTP/SFTP credentials  
□ Get database credentials (from wp-config.php)
□ Document WordPress version
□ Document PHP version
□ Document MySQL version
□ Document active theme and plugins
□ Check DNS records (A, MX, CNAME)
□ Create BACKUP (files + database)
□ Store backup in 2 separate locations
□ Test backup by restoring locally
□ Get client approval before proceeding
```

---

## CRITICAL COMMANDS (MEMORIZE THESE)

### 1. DATABASE BACKUP (mysqldump)

**Basic Command:**
```bash
mysqldump -u USERNAME -p DATABASE_NAME > backup.sql
```

**Breaking It Down:**
```bash
mysqldump -u USERNAME -p DATABASE_NAME > backup.sql
│         │  │        │  │             │
│         │  │        │  │             └─ Output file (redirect with >)
│         │  │        │  └─ Database name to backup
│         │  │        └─ Password flag (will prompt securely)
│         │  └─ Username flag
│         └─ MySQL backup utility
```

**Each Part Explained:**
- `mysqldump` = MySQL backup program (creates SQL dump file)
- `-u USERNAME` = Database username (e.g., `-u root` or `-u cpanel_user`)
- `-p` = Password flag (SPACE after -p = secure prompt)
- `DATABASE_NAME` = Name of database to backup (e.g., `wordpress`)
- `> backup.sql` = Redirect output to file (creates backup.sql)

**What Happens:**
1. Command runs
2. Prompts: `Enter password:` (type password, won't show on screen)
3. Connects to MySQL
4. Exports entire database as SQL statements
5. Saves to backup.sql file

**Real Examples:**
```bash
# Shared hosting (typical)
mysqldump -u cpanel_user -p cpanel_wordpress > backup.sql
# Will prompt for password

# With timestamp (recommended)
mysqldump -u cpanel_user -p cpanel_wordpress > backup-$(date +%Y%m%d-%H%M%S).sql
# Creates: backup-20260511-143022.sql

# Docker lab (insecure but fast for testing)
mysqldump -u root -prootpassword wordpress > backup.sql
# No space after -p = password in command (NOT for production!)
```

**With Compression (Large Databases):**
```bash
mysqldump -u USERNAME -p DATABASE_NAME | gzip > backup.sql.gz
│                                       │      │
│                                       │      └─ Compressed output file
│                                       └─ Pipe to gzip (compress)
```

**Advanced Options:**
```bash
mysqldump -u USERNAME -p \
  --single-transaction \     # For InnoDB tables (no table lock)
  --quick \                  # Don't buffer, faster for large DBs
  --lock-tables=false \      # Don't lock tables (site stays live)
  DATABASE_NAME > backup.sql
```

**⚠️ CRITICAL: -p Flag Rules**
```bash
# SECURE (Production) - Space after -p
mysqldump -u root -p wordpress > backup.sql
                  ^^  
                  Space = will prompt for password

# INSECURE (Lab only) - No space after -p
mysqldump -u root -prootpassword wordpress > backup.sql
                  ^^^^^^^^^^^^^
                  No space = password visible in command
```

---

### 2. DATABASE RESTORE (mysql)

**Basic Command:**
```bash
mysql -u USERNAME -p DATABASE_NAME < backup.sql
```

**Breaking It Down:**
```bash
mysql -u USERNAME -p DATABASE_NAME < backup.sql
│     │  │        │  │             │
│     │  │        │  │             └─ Input file (redirect with <)
│     │  │        │  └─ Database name to restore into
│     │  │        └─ Password flag (will prompt)
│     │  └─ Username flag
│     └─ MySQL client program
```

**Each Part Explained:**
- `mysql` = MySQL client (executes SQL commands)
- `-u USERNAME` = Database username
- `-p` = Password flag (will prompt securely)
- `DATABASE_NAME` = Target database (must exist!)
- `< backup.sql` = Read SQL commands from file (input redirect)

**What Happens:**
1. Command runs
2. Prompts: `Enter password:`
3. Connects to MySQL
4. Reads backup.sql file line by line
5. Executes each SQL statement (CREATE TABLE, INSERT, etc.)
6. Restores entire database

**Real Examples:**
```bash
# Basic restore
mysql -u cpanel_user -p cpanel_wordpress < backup.sql

# Restore from compressed backup
gunzip < backup.sql.gz | mysql -u cpanel_user -p cpanel_wordpress
│                      │
│                      └─ Pipe decompressed data to mysql
└─ Decompress file to stdout

# Alternative for .gz files
zcat backup.sql.gz | mysql -u cpanel_user -p cpanel_wordpress
```

**⚠️ IMPORTANT: Database Must Exist First**
```bash
# Create database if it doesn't exist
mysql -u root -p -e "CREATE DATABASE wordpress;"
│              │  │
│              │  └─ Execute this SQL command
│              └─ Password prompt
└─ MySQL client

# Then restore
mysql -u root -p wordpress < backup.sql
```

**Restore with Progress (Large Databases):**
```bash
# Install pv (pipe viewer) first: brew install pv
pv backup.sql | mysql -u USERNAME -p DATABASE_NAME
│             │
│             └─ Pipe to mysql
└─ Shows progress bar and speed
```

---

### 3. SEARCH-REPLACE (WP-CLI)

**DRY RUN (Always First!):**
```bash
wp search-replace 'http://oldsite.com' 'http://newsite.com' \
  --dry-run \
  --all-tables \
  --precise
```

**Breaking It Down:**
```bash
wp search-replace 'http://oldsite.com' 'http://newsite.com' \
│  │              │                     │                     │
│  │              │                     │                     └─ Line continuation
│  │              │                     └─ New URL (replacement)
│  │              └─ Old URL (search for this)
│  └─ WP-CLI command
└─ WordPress Command Line Interface

  --dry-run \
  │         │
  │         └─ Line continuation
  └─ Test mode (no actual changes)

  --all-tables \
  │            │
  │            └─ Line continuation  
  └─ Search all database tables (not just WP core)

  --precise
  │
  └─ Handle serialized data carefully (slower but safer)
```

**Each Flag Explained:**

**`--dry-run`** (ALWAYS USE FIRST)
- Tests the search-replace without making changes
- Shows you exactly what will be replaced
- Shows how many replacements in each table
- Safe to run multiple times
- Remove this flag to make actual changes

**`--all-tables`**
- Searches ALL database tables
- Without this: only searches WordPress core tables
- With this: searches plugin tables, custom tables, etc.
- ALWAYS use this for migrations

**`--precise`**
- Treats every field as potentially serialized
- Slower but more accurate
- Properly handles PHP serialized data
- Updates length counts in serialized strings
- Use for migrations with complex data

**`--skip-columns=guid`**
- Don't change post GUIDs (globally unique identifiers)
- WordPress uses GUIDs for RSS feeds
- Changing GUIDs can break feed readers
- Recommended for all migrations

**`--report-changed-only`**
- Only show tables/rows that changed
- Cleaner output
- Easier to verify what changed

**`--allow-root`**
- Required when running as root user
- Common in Docker containers
- WP-CLI normally prevents root execution

**Complete Command (Production):**
```bash
# Step 1: DRY RUN (test first)
wp search-replace 'http://oldsite.com' 'http://newsite.com' \
  --dry-run \
  --all-tables \
  --precise \
  --skip-columns=guid \
  --report-changed-only

# Step 2: Review output, verify it looks correct

# Step 3: LIVE RUN (remove --dry-run)
wp search-replace 'http://oldsite.com' 'http://newsite.com' \
  --all-tables \
  --precise \
  --skip-columns=guid \
  --report-changed-only
```

**What the Output Means:**
```
Table           Column          Replacements    Type
wp_options      option_value    3               PHP
wp_posts        post_content    10              SQL
wp_postmeta     meta_value      1               PHP

Success: Made 14 replacements.
```

- **Table** = Database table name
- **Column** = Column within that table
- **Replacements** = Number of times URL was replaced
- **Type: PHP** = Serialized data (WP-CLI handled it properly)
- **Type: SQL** = Regular text (simple find-replace)

**Common URL Variations (You May Need Multiple):**
```bash
# HTTP to HTTPS
wp search-replace 'http://oldsite.com' 'https://newsite.com' --all-tables --precise

# With www
wp search-replace 'http://www.oldsite.com' 'https://newsite.com' --all-tables --precise

# Without www
wp search-replace 'http://oldsite.com' 'https://www.newsite.com' --all-tables --precise

# Protocol-relative URLs
wp search-replace '//oldsite.com' '//newsite.com' --all-tables --precise
```

---

### 4. CHECK CRITICAL SETTINGS (SQL Query)

**Command:**
```bash
mysql -u USERNAME -p -e "SELECT option_name, option_value FROM wp_options WHERE option_name IN ('siteurl', 'home');"
```

**Breaking It Down:**
```bash
mysql -u USERNAME -p -e "SELECT option_name, option_value FROM wp_options WHERE option_name IN ('siteurl', 'home');"
│     │  │        │  │  │
│     │  │        │  │  └─ SQL query to execute
│     │  │        │  └─ Execute flag (run this SQL command)
│     │  │        └─ Password prompt
│     │  └─ Username
│     └─ MySQL client
```

**Each Part Explained:**
- `mysql` = MySQL client
- `-u USERNAME` = Database username
- `-p` = Password prompt
- `-e "SQL"` = Execute this SQL command and exit
- `SELECT` = SQL command to retrieve data
- `option_name, option_value` = Columns to display
- `FROM wp_options` = Table to query
- `WHERE option_name IN ('siteurl', 'home')` = Filter for these two settings

**What It Shows:**
```
option_name    option_value
siteurl        http://newsite.com
home           http://newsite.com
```

**Why This Matters:**
- `siteurl` = WordPress installation URL (where WP files are)
- `home` = Site homepage URL (what visitors see)
- These MUST match after migration
- If different = redirect loops or broken site

**Alternative (Inside MySQL):**
```bash
# Connect to MySQL
mysql -u USERNAME -p DATABASE_NAME

# Then run query
SELECT option_name, option_value 
FROM wp_options 
WHERE option_name IN ('siteurl', 'home');

# Exit
exit;
```

---

### 5. MANUAL UPDATE (Emergency)

**Command:**
```bash
mysql -u USERNAME -p -e "UPDATE wp_options SET option_value = 'http://newsite.com' WHERE option_name IN ('siteurl', 'home');"
```

**Breaking It Down:**
```bash
mysql -u USERNAME -p -e "UPDATE wp_options SET option_value = 'http://newsite.com' WHERE option_name IN ('siteurl', 'home');"
│     │  │        │  │  │
│     │  │        │  │  └─ SQL UPDATE command
│     │  │        │  └─ Execute flag
│     │  │        └─ Password prompt
│     │  └─ Username
│     └─ MySQL client
```

**Each Part Explained:**
- `UPDATE wp_options` = Modify rows in wp_options table
- `SET option_value = 'http://newsite.com'` = Change this column to this value
- `WHERE option_name IN ('siteurl', 'home')` = Only change these two rows

**When to Use:**
- WordPress admin is broken
- Can't login to fix settings
- Site is in redirect loop
- Emergency fix needed immediately

**⚠️ WARNING:**
- This only fixes wp_options table
- URLs in posts, pages, comments still wrong
- You still need to run full search-replace after
- This is a temporary fix to get site working

**Alternative: wp-config.php Override (Even More Emergency):**

Add these lines to wp-config.php (above "That's all, stop editing!"):
```php
define('WP_HOME','http://newsite.com');
define('WP_SITEURL','http://newsite.com');
```

**What This Does:**
- Overrides database settings
- WordPress uses these values instead of wp_options
- Temporary fix to access admin
- Remove after fixing database properly

---

## ADDITIONAL ESSENTIAL COMMANDS

### 6. FILE PERMISSIONS (Critical for WordPress)

**Check Current Permissions:**
```bash
ls -la /path/to/wordpress/
```

**Breaking It Down:**
```bash
ls -la /path/to/wordpress/
│  ││  │
│  ││  └─ Directory to list
│  │└─ Show hidden files (files starting with .)
│  └─ Long format (shows permissions, owner, size, date)
└─ List directory contents
```

**Output Explained:**
```
drwxr-xr-x  5 www-data www-data  4096 May 11 10:30 wp-content
-rw-r--r--  1 www-data www-data  3156 May 11 10:30 wp-config.php
││││││││││  │  │        │        │     │
││││││││││  │  │        │        │     └─ Filename
││││││││││  │  │        │        └─ Date modified
││││││││││  │  │        └─ Group owner
││││││││││  │  └─ File owner
││││││││││  └─ Number of links
│││││││││└─ Execute (x) or not (-)
││││││││└─ Write (w) or not (-)
│││││││└─ Read (r) or not (-)
││││││└─ Others permissions (everyone else)
│││││└─ Execute
││││└─ Write  
│││└─ Read
││└─ Group permissions
│└─ Execute
└─ d=directory, -=file
```

**WordPress Recommended Permissions:**
```bash
# Directories: 755 (rwxr-xr-x)
find /path/to/wordpress/ -type d -exec chmod 755 {} \;
│                        │      │         │   │
│                        │      │         │   └─ End of -exec
│                        │      │         └─ Placeholder for found items
│                        │      └─ Change permissions to 755
│                        └─ Only directories
└─ Find files/directories

# Files: 644 (rw-r--r--)
find /path/to/wordpress/ -type f -exec chmod 644 {} \;
│                        │      │         │
│                        │      └─ Change permissions to 644
│                        └─ Only files
└─ Find files/directories

# wp-config.php: 600 (rw-------) - Extra secure
chmod 600 /path/to/wordpress/wp-config.php
```

**Permission Numbers Explained:**
```
755 = rwxr-xr-x
│││   │││││││││
│││   ││││││││└─ Others: execute
│││   │││││││└─ Others: read
│││   ││││││└─ Others: no write
│││   │││││└─ Group: execute
│││   ││││└─ Group: read
│││   │││└─ Group: no write
│││   ││└─ Owner: execute
│││   │└─ Owner: write
│││   └─ Owner: read
││└─ 5 = r(4) + x(1) = 5
│└─ 5 = r(4) + x(1) = 5  
└─ 7 = r(4) + w(2) + x(1) = 7

Permission values:
r (read) = 4
w (write) = 2
x (execute) = 1
```

**Change Ownership:**
```bash
chown -R www-data:www-data /path/to/wordpress/
│     │  │        │        │
│     │  │        │        └─ Directory to change
│     │  │        └─ Group name
│     │  └─ User name
│     └─ Recursive (all files and subdirectories)
└─ Change owner command
```

---

### 7. DISK SPACE CHECK

**Check Available Space:**
```bash
df -h
```

**Breaking It Down:**
```bash
df -h
│  │
│  └─ Human-readable (shows GB, MB instead of bytes)
└─ Disk free (show disk space)
```

**Output:**
```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1       100G   45G   50G  48% /
│               │     │    │    │    │
│               │     │    │    │    └─ Mount point
│               │     │    │    └─ Percentage used
│               │     │    └─ Available space
│               │     └─ Used space
│               └─ Total size
└─ Device name
```

**Check Specific Directory Size:**
```bash
du -sh /path/to/wordpress/
│  ││  │
│  ││  └─ Directory to check
│  │└─ Human-readable (GB, MB)
│  └─ Summarize (total only, not each file)
└─ Disk usage
```

**Check Subdirectories:**
```bash
du -h --max-depth=1 /path/to/wordpress/ | sort -hr
│  │  │            │                   │  │
│  │  │            │                   │  └─ Reverse (largest first)
│  │  │            │                   └─ Human-readable sort
│  │  │            └─ Directory to check
│  │  └─ Only 1 level deep
│  └─ Human-readable
└─ Disk usage
```

---

### 8. FIND FILES

**Find Large Files:**
```bash
find /path/to/wordpress/ -type f -size +10M
│                        │      │      │
│                        │      │      └─ Larger than 10 megabytes
│                        │      └─ Size filter
│                        └─ Only files (not directories)
└─ Find command
```

**Find by Name:**
```bash
find /path/to/wordpress/ -name "wp-config.php"
│                        │      │
│                        │      └─ Filename to search for
│                        └─ Name filter
└─ Find command
```

**Find Modified in Last 7 Days:**
```bash
find /path/to/wordpress/ -type f -mtime -7
│                        │      │       │
│                        │      │       └─ Last 7 days (- means less than)
│                        │      └─ Modification time
│                        └─ Only files
└─ Find command
```

**Find and Delete (DANGEROUS!):**
```bash
find /path/to/wordpress/wp-content/cache/ -type f -delete
│                                         │      │
│                                         │      └─ Delete found files
│                                         └─ Only files
└─ Find in cache directory
```

---

### 9. GREP (Search File Contents)

**Search for Text in Files:**
```bash
grep -r "localhost:8080" /path/to/wordpress/
│     │  │                │
│     │  │                └─ Directory to search
│     │  └─ Text to search for
│     └─ Recursive (search subdirectories)
└─ Global regular expression print
```

**Search with Line Numbers:**
```bash
grep -rn "localhost:8080" /path/to/wordpress/
│     ││  │
│     ││  └─ Text to find
│     │└─ Show line numbers
│     └─ Recursive
└─ Grep command
```

**Search Specific File Types:**
```bash
grep -r --include="*.php" "localhost:8080" /path/to/wordpress/
│     │  │                │                │
│     │  │                │                └─ Directory
│     │  │                └─ Search text
│     │  └─ Only .php files
│     └─ Recursive
└─ Grep
```

**Case-Insensitive Search:**
```bash
grep -ri "localhost" /path/to/wordpress/
│     ││  │
│     ││  └─ Search text
│     │└─ Ignore case (finds localhost, LOCALHOST, LocalHost)
│     └─ Recursive
└─ Grep
```

---

### 10. TAR (Archive/Extract)

**Create Archive:**
```bash
tar -czf backup.tar.gz /path/to/wordpress/
│   ││││  │              │
│   ││││  │              └─ Directory to archive
│   ││││  └─ Output filename
│   │││└─ File (create archive)
│   ││└─ Gzip (compress)
│   │└─ Create
│   └─ Tape archive
```

**Extract Archive:**
```bash
tar -xzf backup.tar.gz -C /destination/path/
│   ││││  │              │  │
│   ││││  │              │  └─ Extract to this directory
│   ││││  │              └─ Change directory flag
│   ││││  └─ Archive to extract
│   │││└─ File
│   ││└─ Gzip
│   │└─ Extract
│   └─ Tar
```

**List Archive Contents (Don't Extract):**
```bash
tar -tzf backup.tar.gz
│   │││  │
│   │││  └─ Archive to list
│   ││└─ File
│   │└─ Gzip
│   └─ List (table of contents)
└─ Tar
```

**Tar Flags Explained:**
- `c` = Create new archive
- `x` = Extract from archive
- `t` = List contents (table)
- `z` = Gzip compression (.gz)
- `j` = Bzip2 compression (.bz2)
- `f` = File (must be followed by filename)
- `v` = Verbose (show progress)
- `C` = Change to directory before extracting

---

### 11. SCP (Secure Copy Between Servers)

**Copy File TO Remote Server:**
```bash
scp backup.sql user@remote-server.com:/path/to/destination/
│   │          │   │                 │
│   │          │   │                 └─ Destination path on remote
│   │          │   └─ Remote server hostname/IP
│   │          └─ Username on remote server
│   └─ Local file to copy
└─ Secure copy
```

**Copy File FROM Remote Server:**
```bash
scp user@remote-server.com:/path/to/backup.sql ./local-directory/
│   │   │                 │                  │
│   │   │                 │                  └─ Local destination
│   │   │                 └─ Remote file path
│   │   └─ Remote server
│   └─ Username
└─ Secure copy
```

**Copy Entire Directory:**
```bash
scp -r /local/directory/ user@remote-server.com:/remote/path/
│   │  │                 │   │                 │
│   │  │                 │   │                 └─ Remote destination
│   │  │                 │   └─ Remote server
│   │  │                 └─ Username
│   │  └─ Local directory
│   └─ Recursive (copy directory and contents)
└─ Secure copy
```

---

### 12. RSYNC (Sync Files Between Locations)

**Basic Sync:**
```bash
rsync -avz /source/ user@remote:/destination/
│     │││  │        │   │       │
│     │││  │        │   │       └─ Remote destination
│     │││  │        │   └─ Remote server
│     │││  │        └─ Username
│     │││  └─ Source directory
│     ││└─ Compress during transfer
│     │└─ Verbose (show progress)
│     └─ Archive mode (preserves permissions, timestamps)
└─ Remote sync
```

**Dry Run (Test First):**
```bash
rsync -avz --dry-run /source/ user@remote:/destination/
│     │││  │         │
│     │││  │         └─ Paths
│     │││  └─ Test without making changes
│     ││└─ Compress
│     │└─ Verbose
│     └─ Archive
└─ Rsync
```

**With Progress Bar:**
```bash
rsync -avz --progress /source/ user@remote:/destination/
│     │││  │          │
│     │││  │          └─ Paths
│     │││  └─ Show transfer progress
│     ││└─ Compress
│     │└─ Verbose
│     └─ Archive
└─ Rsync
```

**Exclude Files:**
```bash
rsync -avz --exclude='*.log' --exclude='cache/' /source/ /destination/
│     │││  │                │                │
│     │││  │                │                └─ Paths
│     │││  │                └─ Exclude cache directory
│     │││  └─ Exclude .log files
│     ││└─ Compress
│     │└─ Verbose
│     └─ Archive
└─ Rsync
```

---

### 13. SSH (Secure Shell)

**Connect to Remote Server:**
```bash
ssh user@remote-server.com
│   │   │
│   │   └─ Server hostname or IP
│   └─ Username
└─ Secure shell
```

**Connect with Specific Port:**
```bash
ssh -p 2222 user@remote-server.com
│   │  │    │
│   │  │    └─ Server
│   │  └─ Port number (default is 22)
│   └─ Port flag
└─ SSH
```

**Connect with SSH Key:**
```bash
ssh -i /path/to/private-key.pem user@remote-server.com
│   │  │                      │
│   │  │                      └─ Server
│   │  └─ Path to private key file
│   └─ Identity file (key)
└─ SSH
```

**Execute Command Without Logging In:**
```bash
ssh user@remote-server.com "ls -la /var/www/html/"
│   │                   │
│   │                   └─ Command to execute remotely
│   └─ Server
└─ SSH
```

---

### 14. WGET (Download Files)

**Download File:**
```bash
wget https://wordpress.org/latest.zip
│    │
│    └─ URL to download
└─ Web get
```

**Download with Custom Filename:**
```bash
wget -O wordpress.zip https://wordpress.org/latest.zip
│    │  │             │
│    │  │             └─ URL
│    │  └─ Save as this filename
│    └─ Output filename flag
└─ Wget
```

**Resume Interrupted Download:**
```bash
wget -c https://wordpress.org/latest.zip
│    │  │
│    │  └─ URL
│    └─ Continue (resume)
└─ Wget
```

---

### 15. CURL (Transfer Data)

**Download File:**
```bash
curl -O https://wordpress.org/latest.zip
│    │  │
│    │  └─ URL
│    └─ Output to file (use remote filename)
└─ Client URL
```

**Download with Custom Filename:**
```bash
curl -o wordpress.zip https://wordpress.org/latest.zip
│    │  │             │
│    │  │             └─ URL
│    │  └─ Save as this filename
│    └─ Output filename flag (lowercase)
└─ Curl
```

**Follow Redirects:**
```bash
curl -L https://wordpress.org/latest.zip
│    │  │
│    │  └─ URL
│    └─ Follow redirects (Location header)
└─ Curl
```

---

## WP-CLI FLAGS

| Flag | Purpose |
|------|---------|
| `--dry-run` | Test without making changes (ALWAYS USE FIRST) |
| `--all-tables` | Search all tables (not just WP core) |
| `--precise` | More accurate with serialized data (slower) |
| `--skip-columns=guid` | Don't change post GUIDs (recommended) |
| `--report-changed-only` | Only show rows that changed |
| `--allow-root` | Required when running as root user |

---

## FILE EXTRACTION

### Via FTP/SFTP
```bash
# Download entire WordPress directory
# Use FileZilla, Cyberduck, or command line:
sftp user@hostname
get -r /public_html/wp-content/ ./wp-content-backup/
```

### Via SSH (faster)
```bash
# Create archive on server
cd /public_html
tar -czf wordpress-backup.tar.gz wp-content/

# Download
scp user@hostname:/public_html/wordpress-backup.tar.gz ./
```

### Via Docker (lab practice)
```bash
docker cp container_name:/var/www/html/wp-content/ ./wp-content-backup/
```

---

## CRITICAL FILES TO EXTRACT

```
✅ MUST HAVE:
  - wp-config.php (database credentials)
  - .htaccess (permalink rules)
  - /wp-content/uploads/ (all media)
  - /wp-content/themes/ (custom themes only)
  - /wp-content/plugins/ (all plugins)
  - Database dump (.sql file)

❌ SKIP (WordPress core):
  - /wp-admin/
  - /wp-includes/
  - index.php, wp-login.php, etc.
```

---

## WORDPRESS DATABASE TABLES (12 Core)

```
wp_commentmeta      - Comment metadata
wp_comments         - All comments
wp_links            - Blogroll links (rarely used)
wp_options          - Site settings (CRITICAL!)
wp_postmeta         - Post metadata (custom fields)
wp_posts            - Posts, pages, attachments
wp_term_relationships - Links posts to categories/tags
wp_term_taxonomy    - Category/tag definitions
wp_termmeta         - Term metadata
wp_terms            - Category/tag names
wp_usermeta         - User metadata
wp_users            - User accounts
```

---

## CRITICAL wp_options FIELDS

```sql
-- These two MUST match after migration
siteurl  - WordPress installation URL
home     - Site homepage URL

-- Common serialized data (use WP-CLI to change)
widget_*           - Widget settings
theme_mods_*       - Theme customizer settings
active_plugins     - List of active plugins
```

---

## SERIALIZED DATA PROBLEM

### What It Looks Like
```
a:2:{s:8:"site_url";s:21:"http://localhost:8080";...}
                      ^^^^
                      Length count (21 characters)
```

### The Problem
- Simple find-replace breaks length counts
- `s:21:"http://localhost:8080"` (21 chars) ✅
- `s:21:"http://newsite.com"` (18 chars) ❌ BROKEN!

### The Solution
- Use WP-CLI with `--precise` flag
- Or use Better Search Replace plugin
- NEVER use SQL REPLACE() on serialized data

---

## VERIFICATION CHECKLIST (After Migration)

```
□ Site loads without errors
□ wp_options siteurl and home updated
□ Post content links work
□ Images load correctly
□ Widgets still work
□ Theme settings intact
□ Comments display correctly
□ Admin panel accessible
□ Plugins activate without errors
□ Forms submit correctly
□ No white screen of death
□ No redirect loops
```

---

## COMMON MISTAKES TO AVOID

```
❌ Not creating backup first
❌ Not testing with --dry-run
❌ Wrong URL format (trailing slash inconsistency)
❌ Forgetting HTTPS vs HTTP
❌ Using SQL REPLACE() on serialized data
❌ Changing post GUIDs
❌ Not verifying after search-replace
❌ Not having 2 backup copies
❌ Testing on production (use staging first)
❌ Forgetting to update DNS
```

---

## TROUBLESHOOTING

### White Screen of Death
**Cause:** Corrupted serialized data  
**Fix:** Restore from backup, use proper search-replace tool

### Images Not Loading
**Cause:** URLs in post content not updated  
**Fix:** Run search-replace again, check for URL variations

### Widgets Disappeared
**Cause:** Corrupted serialized widget data  
**Fix:** Restore from backup, use WP-CLI --precise

### Redirect Loop
**Cause:** Mismatch between siteurl and home  
**Fix:** Update both to same value in wp_options

### Can't Login to Admin
**Cause:** siteurl or home incorrect  
**Fix:** Update via SQL or wp-config.php

---

## EMERGENCY wp-config.php FIX

Add these lines to wp-config.php (above "That's all, stop editing!"):

```php
define('WP_HOME','http://newsite.com');
define('WP_SITEURL','http://newsite.com');
```

This overrides database settings. Use temporarily, then fix database.

---

## URL VARIATIONS TO REPLACE

You may need multiple search-replaces:

```bash
# HTTP to HTTPS
wp search-replace 'http://oldsite.com' 'https://newsite.com' --all-tables --precise

# With www
wp search-replace 'http://www.oldsite.com' 'https://newsite.com' --all-tables --precise

# Protocol-relative
wp search-replace '//oldsite.com' '//newsite.com' --all-tables --precise
```

---

## 3-2-1 BACKUP STRATEGY

```
3 copies of data
2 different storage types (local + cloud)
1 offsite backup (S3, Google Drive, etc.)
```

### Example:
1. Local extraction directory
2. Compressed archive (.tar.gz)
3. Upload to S3 or cloud storage

---

## MIGRATION WORKFLOW

```
1. BACKUP (files + database)
2. EXTRACT (download to local)
3. DOCUMENT (versions, plugins, settings)
4. SETUP AWS (RDS, EC2, S3)
5. UPLOAD FILES (wp-content to EC2)
6. IMPORT DATABASE (to RDS)
7. SEARCH-REPLACE (update URLs)
8. UPDATE wp-config.php (new DB credentials)
9. TEST (verify everything works)
10. DNS CUTOVER (point domain to AWS)
11. VERIFY (check live site)
12. MONITOR (watch for issues)
```

---

## QUICK REFERENCE: Database Sizes

| Site Type | Database Size | Migration Time |
|-----------|---------------|----------------|
| Small blog | 10-50 MB | 15-30 min |
| Medium business | 50-200 MB | 30-60 min |
| Large site | 200-500 MB | 1-2 hours |
| Enterprise | 500 MB - 2 GB | 2-4 hours |

---

## DOCKER LAB COMMANDS (Practice)

```bash
# Start lab
docker-compose up -d

# Stop lab
docker-compose down

# Backup database
docker exec wordpress-lab-db-1 mysqldump -u root -prootpassword wordpress > backup.sql

# Restore database
cat backup.sql | docker exec -i wordpress-lab-db-1 mysql -u root -prootpassword wordpress

# Access WordPress container
docker exec -it wordpress-lab-wordpress-1 bash

# Access MySQL
docker exec -it wordpress-lab-db-1 mysql -u root -prootpassword wordpress
```

---

## WHEN TO USE EACH TOOL

### WP-CLI (Best for most migrations)
- Fast and reliable
- Handles serialized data
- Command-line (can be scripted)
- **Use this 90% of the time**

### Better Search Replace Plugin
- User-friendly GUI
- Good for small sites
- Requires WordPress to be working
- Can timeout on large databases

### Search-Replace-DB Script
- Emergency use only
- WordPress is broken
- Direct database access
- **DELETE IMMEDIATELY AFTER USE**

### Manual SQL
- Simple, non-serialized data only
- Emergency siteurl/home updates
- Never use on serialized data

---

## CONTACT INFO FOR EMERGENCIES

**Your Info:**
Keith Vose
kmvose@gmail.com
(702) 630-0412

**Lab Location:**
/Users/keith/wordpress-lab/

**Backup Location:**
/Users/keith/wordpress-lab/backups/

---

## FINAL REMINDER

```
🔴 ALWAYS BACKUP FIRST
🟡 ALWAYS DRY RUN FIRST  
🟢 ALWAYS VERIFY AFTER
```

**You're handling someone's business. Take your time. Double-check everything.**

---

**Last Updated:** May 11, 2026  
**Version:** 1.0  
**For:** WordPress Database Migration Learning (Week 1)
