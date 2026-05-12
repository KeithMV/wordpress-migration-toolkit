# WordPress Extraction Simulation - LimeZero Blog

## Client Information
- **Site Name:** LimeZero Blog
- **Current URL:** http://localhost:8080
- **WordPress Version:** 6.9.4
- **Database:** MySQL 8.0
- **Access Method:** Docker (simulating cPanel/phpMyAdmin access)

---

## Pre-Extraction Checklist

### Step 1: Document Current State
- [ ] WordPress version
- [ ] Active theme
- [ ] Active plugins
- [ ] Number of posts
- [ ] Number of pages
- [ ] Number of media files
- [ ] Database size
- [ ] Total file size

### Step 2: Access Verification
- [ ] Can access WordPress admin (http://localhost:8080/wp-admin)
- [ ] Can access phpMyAdmin (http://localhost:8081)
- [ ] Can access file system (Docker volume)

### Step 3: Create Extraction Directory
- [ ] Create `/Users/keith/wordpress-lab/extractions/limezero-[date]/`
- [ ] Subdirectories: `files/`, `database/`, `documentation/`

---

## Extraction Process

### Phase 1: Database Extraction (ALWAYS FIRST)

**Why First?** Database is most critical. If something goes wrong with files, you can re-download. If database export fails mid-way, you need to know immediately.

#### Method 1: phpMyAdmin Export
1. Open http://localhost:8081
2. Login (root / rootpassword)
3. Select `wordpress` database
4. Click "Export" tab
5. Export method: Quick
6. Format: SQL
7. Click "Go"
8. Save as: `limezero-database-[timestamp].sql`

#### Method 2: mysqldump (Command Line - FASTER)
```bash
docker exec wordpress-lab-db-1 mysqldump -u root -prootpassword wordpress > limezero-database-[timestamp].sql
```

#### Verify Database Export
```bash
# Check file size (should be > 0 bytes)
ls -lh limezero-database-[timestamp].sql

# Check first few lines (should see SQL commands)
head -n 20 limezero-database-[timestamp].sql

# Check last few lines (should see "Dump completed")
tail -n 5 limezero-database-[timestamp].sql

# Count tables (should see 12+ WordPress tables)
grep "CREATE TABLE" limezero-database-[timestamp].sql | wc -l
```

---

### Phase 2: Critical Files Extraction

#### Extract wp-config.php (Database Credentials)
```bash
docker exec wordpress-lab-wordpress-1 cat /var/www/html/wp-config.php > wp-config-backup.php
```

**Document from wp-config.php:**
- Database name
- Database user
- Database password
- Database host
- Table prefix
- Security keys (don't share these!)

#### Extract .htaccess (Permalink Rules)
```bash
docker exec wordpress-lab-wordpress-1 cat /var/www/html/.htaccess > htaccess-backup.txt
```

---

### Phase 3: WordPress Content Extraction

#### Extract /wp-content/ Directory (Custom Content)
```bash
# Create local directory
mkdir -p extractions/limezero-$(date +%Y%m%d)/files/wp-content

# Copy entire wp-content directory
docker cp wordpress-lab-wordpress-1:/var/www/html/wp-content/. extractions/limezero-$(date +%Y%m%d)/files/wp-content/
```

**What's Included:**
- `/uploads/` - All media files (images, PDFs, etc.)
- `/themes/` - Active theme + any custom themes
- `/plugins/` - All installed plugins
- `/mu-plugins/` - Must-use plugins (if any)

#### Verify Extraction
```bash
# Check directory structure
ls -la extractions/limezero-$(date +%Y%m%d)/files/wp-content/

# Count files in uploads
find extractions/limezero-$(date +%Y%m%d)/files/wp-content/uploads/ -type f | wc -l

# Check themes
ls extractions/limezero-$(date +%Y%m%d)/files/wp-content/themes/

# Check plugins
ls extractions/limezero-$(date +%Y%m%d)/files/wp-content/plugins/
```

---

### Phase 4: Documentation

Create `extraction-report.md` with:

```markdown
# WordPress Extraction Report - LimeZero Blog

**Extraction Date:** [DATE]
**Extracted By:** Keith Vose
**Client:** LimeZero Blog

## Site Information
- **WordPress Version:** 6.9.4
- **PHP Version:** [CHECK]
- **MySQL Version:** 8.0
- **Site URL:** http://localhost:8080
- **Admin URL:** http://localhost:8080/wp-admin

## Database Information
- **Database Name:** wordpress
- **Database Size:** [CHECK] MB
- **Table Prefix:** wp_
- **Number of Tables:** [CHECK]
- **Character Set:** utf8mb4
- **Collation:** utf8mb4_unicode_ci

## Content Inventory
- **Posts:** [CHECK]
- **Pages:** [CHECK]
- **Comments:** [CHECK]
- **Media Files:** [CHECK]
- **Users:** [CHECK]

## Active Theme
- **Name:** [CHECK]
- **Version:** [CHECK]
- **Author:** [CHECK]

## Active Plugins
[LIST ALL ACTIVE PLUGINS WITH VERSIONS]

## File Structure
- **Total Size:** [CHECK] MB
- **wp-content/uploads/:** [CHECK] MB
- **wp-content/themes/:** [CHECK] MB
- **wp-content/plugins/:** [CHECK] MB

## Extraction Files
- ✅ Database: `limezero-database-[timestamp].sql`
- ✅ wp-config.php: `wp-config-backup.php`
- ✅ .htaccess: `htaccess-backup.txt`
- ✅ wp-content/: `files/wp-content/`

## Verification Checklist
- [ ] Database export opens without errors
- [ ] Database contains all 12+ WordPress tables
- [ ] wp-config.php contains database credentials
- [ ] All media files extracted
- [ ] All themes extracted
- [ ] All plugins extracted
- [ ] File permissions documented

## Notes
[ANY ISSUES, WARNINGS, OR SPECIAL CONSIDERATIONS]

## Next Steps
1. Test database import in staging environment
2. Test file restoration in staging environment
3. Verify site functionality
4. Document any issues
```

---

## Post-Extraction Verification

### Test Database Import (Dry Run)
```bash
# Create test database
docker exec -it wordpress-lab-db-1 mysql -u root -prootpassword -e "CREATE DATABASE wordpress_test;"

# Import backup
docker exec -i wordpress-lab-db-1 mysql -u root -prootpassword wordpress_test < limezero-database-[timestamp].sql

# Verify tables exist
docker exec -it wordpress-lab-db-1 mysql -u root -prootpassword -e "SHOW TABLES FROM wordpress_test;"

# Check critical data
docker exec -it wordpress-lab-db-1 mysql -u root -prootpassword -e "SELECT option_name, option_value FROM wordpress_test.wp_options WHERE option_name IN ('siteurl', 'home');"

# Cleanup test database
docker exec -it wordpress-lab-db-1 mysql -u root -prootpassword -e "DROP DATABASE wordpress_test;"
```

---

## Backup Storage (CRITICAL)

### Rule: 3-2-1 Backup Strategy
- **3** copies of data
- **2** different storage types
- **1** offsite backup

### For This Extraction:
1. **Primary:** Local extraction directory
2. **Secondary:** Compressed archive
3. **Offsite:** Cloud storage (S3, Google Drive, Dropbox)

### Create Compressed Archive
```bash
cd extractions/
tar -czf limezero-$(date +%Y%m%d)-complete.tar.gz limezero-$(date +%Y%m%d)/

# Verify archive
tar -tzf limezero-$(date +%Y%m%d)-complete.tar.gz | head -20
```

---

## Red Flags to Check During Extraction

### Database Red Flags
- [ ] Database > 500MB (investigate why)
- [ ] Spam comments (wp_comments table bloated)
- [ ] Post revisions (wp_posts table bloated)
- [ ] Transients not cleaned (wp_options table bloated)

### File Red Flags
- [ ] wp-content/uploads/ > 5GB (unoptimized images?)
- [ ] Plugins in /wp-content/mu-plugins/ (must-use, auto-activated)
- [ ] Custom code in /wp-includes/ or /wp-admin/ (BAD PRACTICE)
- [ ] .php files in /uploads/ (SECURITY RISK)

### Security Red Flags
- [ ] Outdated WordPress version
- [ ] Outdated plugins
- [ ] Suspicious files (shell scripts, backdoors)
- [ ] Weak database passwords
- [ ] Debug mode enabled in production

---

## Extraction Complete Checklist

- [ ] Database exported and verified
- [ ] wp-config.php backed up
- [ ] .htaccess backed up
- [ ] wp-content/ directory extracted
- [ ] Extraction report created
- [ ] Test import successful
- [ ] Compressed archive created
- [ ] Offsite backup stored
- [ ] Client notified of successful extraction
- [ ] Extraction files secured (not publicly accessible)

---

## What NOT to Extract

- `/wp-admin/` - WordPress core, will be fresh install
- `/wp-includes/` - WordPress core, will be fresh install
- `index.php`, `wp-login.php`, etc. - WordPress core files
- `/wp-content/cache/` - Temporary cache files
- `/wp-content/upgrade/` - Temporary upgrade files

**Why?** You want a clean WordPress installation on AWS, then migrate only custom content and database.

---

## Timeline Estimate

- **Small Site** (< 1GB): 15-30 minutes
- **Medium Site** (1-5GB): 30-60 minutes
- **Large Site** (5-20GB): 1-3 hours
- **Enterprise Site** (20GB+): 3-8 hours

**Your Docker Lab:** ~5 minutes (small, fresh install)

---

## Ready to Execute?

Follow this checklist step-by-step. Document everything. Take your time.

**Remember:** In the real world, you only get one shot at this. The client's site is still live. You're creating a snapshot for migration.
