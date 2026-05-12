# Legacy WordPress Hosting Environments - Complete Guide

## What You'll Encounter in the Real World

When clients hire you for WordPress migrations, they're coming from **legacy shared hosting** environments. Understanding these systems is critical because:
- You'll need to extract their data safely
- You'll need to understand their current limitations
- You'll need to explain why AWS is better
- **You're handling their business-critical data**

---

## The LAMP Stack (Foundation of Legacy WordPress)

### What is LAMP?
- **L**inux (Operating System)
- **A**pache (Web Server)
- **M**ySQL (Database)
- **P**HP (Programming Language)

This is the traditional stack that 90% of legacy WordPress sites run on.

### Why It Matters
- WordPress is written in PHP
- WordPress stores everything in MySQL
- Apache serves the PHP files to visitors
- All running on a Linux server

---

## Common Legacy Hosting Providers

### Shared Hosting (Most Common)
**Popular Providers:**
- Bluehost
- HostGator
- GoDaddy
- SiteGround
- DreamHost
- A2 Hosting

**What "Shared" Means:**
- 100+ websites on the same physical server
- Everyone shares CPU, RAM, disk I/O
- One bad neighbor can slow down everyone
- Limited resources per site
- **This is why clients want to migrate to AWS**

### Characteristics of Shared Hosting
- **Control Panel:** cPanel or Plesk (web-based management)
- **FTP/SFTP Access:** For file uploads/downloads
- **phpMyAdmin:** Web interface for MySQL database
- **File Manager:** Browser-based file editing (dangerous!)
- **Email Hosting:** Often bundled with website hosting
- **Backups:** Usually automated but limited retention (7-30 days)

---

## cPanel - The Control Panel You'll See Everywhere

### What is cPanel?
The most popular web hosting control panel. It's the interface clients use to manage their hosting.

### Key cPanel Sections for WordPress Migration

#### 1. **File Manager**
- Browser-based file explorer
- Navigate to `/public_html/` (where WordPress lives)
- Download entire WordPress installation
- **Critical Files to Grab:**
  - `wp-config.php` (database credentials, security keys)
  - `/wp-content/uploads/` (all media files)
  - `/wp-content/themes/` (custom themes)
  - `/wp-content/plugins/` (installed plugins)

#### 2. **phpMyAdmin**
- Web interface for MySQL database
- Export WordPress database as `.sql` file
- **Export Settings:**
  - Format: SQL
  - Compression: gzip (for large databases)
  - Include: Structure + Data
  - **CRITICAL:** Check "Add DROP TABLE" option

#### 3. **MySQL Databases**
- Shows database name, username, password
- **You need these credentials:**
  - Database Host (usually `localhost`)
  - Database Name (e.g., `username_wp123`)
  - Database Username (e.g., `username_wpuser`)
  - Database Password
  - **These match what's in wp-config.php**

#### 4. **Backup Wizard**
- Full account backups (files + databases)
- Download as `.tar.gz` file
- **Pros:** Everything in one file
- **Cons:** Huge file size, slow download

#### 5. **File Transfer (FTP)**
- FTP/SFTP credentials
- Hostname, username, password, port
- **Better than File Manager for large sites**

---

## The WordPress File Structure on Legacy Hosting

### Typical Directory Layout
```
/home/username/
├── public_html/              ← WordPress root (document root)
│   ├── wp-admin/             ← WordPress admin files (don't touch)
│   ├── wp-content/           ← YOUR FOCUS - custom content
│   │   ├── uploads/          ← All media files (images, PDFs, etc.)
│   │   ├── themes/           ← Active theme + any custom themes
│   │   ├── plugins/          ← All installed plugins
│   │   ├── mu-plugins/       ← Must-use plugins (auto-activated)
│   │   └── upgrade/          ← Temporary upgrade files
│   ├── wp-includes/          ← WordPress core files (don't touch)
│   ├── wp-config.php         ← DATABASE CREDENTIALS (critical!)
│   ├── .htaccess             ← Apache rewrite rules (permalinks)
│   ├── index.php             ← WordPress entry point
│   └── xmlrpc.php            ← Remote publishing (often disabled)
├── logs/                     ← Error logs, access logs
├── tmp/                      ← Temporary files
└── mail/                     ← Email data (if email hosted here)
```

### What to Migrate vs. What to Skip

**MUST MIGRATE:**
- `/wp-content/uploads/` - All media files
- `/wp-content/themes/` - Custom themes (not default themes)
- `/wp-content/plugins/` - All plugins
- `wp-config.php` - Database credentials (you'll modify this)
- `.htaccess` - Permalink rules (may need adjustment)
- MySQL database dump

**SKIP (WordPress Core Files):**
- `/wp-admin/` - Fresh install on AWS
- `/wp-includes/` - Fresh install on AWS
- `index.php`, `wp-login.php`, etc. - Fresh install on AWS

**WHY?** You want a clean WordPress installation on AWS, then migrate only the custom content and database.

---

## wp-config.php - The Most Important File

### What It Contains
```php
<?php
// Database credentials
define('DB_NAME', 'username_wordpress');
define('DB_USER', 'username_wpuser');
define('DB_PASSWORD', 'P@ssw0rd123!');
define('DB_HOST', 'localhost');  // ← Will change to RDS endpoint on AWS
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');

// Security keys (unique to each site)
define('AUTH_KEY',         'put your unique phrase here');
define('SECURE_AUTH_KEY',  'put your unique phrase here');
define('LOGGED_IN_KEY',    'put your unique phrase here');
define('NONCE_KEY',        'put your unique phrase here');
// ... more keys ...

// WordPress database table prefix
$table_prefix = 'wp_';  // ← Sometimes changed for security

// WordPress debugging (usually off in production)
define('WP_DEBUG', false);

// Absolute path to WordPress directory
if ( ! defined( 'ABSPATH' ) ) {
    define( 'ABSPATH', __DIR__ . '/' );
}

require_once ABSPATH . 'wp-settings.php';
```

### What You'll Change During Migration
- `DB_HOST` - From `localhost` to AWS RDS endpoint
- `DB_NAME` - New database name on RDS
- `DB_USER` - New RDS username
- `DB_PASSWORD` - New RDS password (from Secrets Manager)

### What You'll Keep
- Security keys (don't regenerate - breaks user sessions)
- Table prefix (must match database)

---

## Common Legacy Hosting Limitations

### 1. **Resource Limits**
- **PHP Memory Limit:** 128MB - 256MB (AWS: unlimited)
- **Max Execution Time:** 30-60 seconds (AWS: configurable)
- **Max Upload Size:** 2MB - 64MB (AWS: configurable)
- **Disk Space:** 10GB - 100GB (AWS: unlimited)

### 2. **Performance Issues**
- **Shared CPU:** Slow during peak hours
- **No Caching:** Or basic caching only
- **No CDN:** All traffic hits one server
- **Slow Database:** Shared MySQL instance

### 3. **Security Concerns**
- **Outdated PHP:** PHP 7.4 or older (security risk)
- **Outdated MySQL:** MySQL 5.6 or 5.7
- **No SSL:** Or shared SSL certificate
- **No Firewall:** Basic server-level firewall only

### 4. **Backup Limitations**
- **Limited Retention:** 7-30 days only
- **No Point-in-Time Recovery:** Daily backups only
- **Slow Restore:** Manual process, can take hours

---

## How to Access Legacy WordPress Sites

### Method 1: FTP/SFTP (File Access)
**Tools:**
- FileZilla (free, cross-platform)
- Cyberduck (macOS)
- WinSCP (Windows)

**Credentials (from cPanel):**
- Host: `ftp.clientdomain.com` or IP address
- Username: cPanel username
- Password: cPanel password
- Port: 21 (FTP) or 22 (SFTP - more secure)

**What to Download:**
- Entire `/public_html/` directory
- Or just `/wp-content/` if doing clean install

### Method 2: SSH (Command Line Access)
**If client has SSH access (not always available on shared hosting):**
```bash
ssh username@clientdomain.com
cd public_html
tar -czf wordpress-backup.tar.gz .
# Download via SFTP
```

### Method 3: cPanel File Manager (Last Resort)
- Slow for large sites
- Browser-based, can timeout
- Good for quick file edits only

### Method 4: WordPress Plugins (Easiest for Clients)
**Popular Migration Plugins:**
- **All-in-One WP Migration** (free, 512MB limit)
- **Duplicator** (free, creates package + installer)
- **UpdraftPlus** (backup plugin, can export to S3)

**Pros:** Client can create backup themselves
**Cons:** File size limits, plugin compatibility issues

---

## Database Access Methods

### Method 1: phpMyAdmin (Most Common)
1. Login to cPanel
2. Click "phpMyAdmin"
3. Select WordPress database
4. Click "Export"
5. Choose "Quick" or "Custom"
6. Format: SQL
7. Compression: gzip (for large databases)
8. Click "Go"

### Method 2: SSH + mysqldump (Faster)
```bash
mysqldump -u username -p database_name > backup.sql
gzip backup.sql  # Compress for faster download
```

### Method 3: cPanel Backup Wizard
- Includes database in full backup
- Slower, but everything in one file

---

## Red Flags to Watch For

### 1. **Outdated WordPress Version**
- WordPress 5.x or older (current is 6.x)
- **Risk:** Security vulnerabilities, plugin incompatibility
- **Action:** Update before migration or immediately after

### 2. **Massive Database Size**
- 500MB+ database (should be 50-200MB for typical site)
- **Cause:** Spam comments, post revisions, transients
- **Action:** Clean database before migration

### 3. **Huge wp-content/uploads/ Directory**
- 10GB+ of media files
- **Cause:** Years of unoptimized images
- **Action:** Consider S3 offloading, image optimization

### 4. **Custom Code in Core Files**
- Modifications to `/wp-admin/` or `/wp-includes/`
- **Risk:** Breaks on WordPress updates
- **Action:** Move custom code to child theme or plugin

### 5. **Hardcoded URLs in Database**
- `http://oldsite.com` in post content, not just wp_options
- **Risk:** Broken links after migration
- **Action:** Search-replace entire database

### 6. **Email Hosted on Same Server**
- MX records point to hosting server
- **Risk:** Email breaks when DNS changes
- **Action:** Migrate email first or update MX records

---

## Pre-Migration Checklist

Before touching any client data:

- [ ] Get full cPanel login credentials
- [ ] Get FTP/SFTP credentials
- [ ] Get database credentials (from wp-config.php)
- [ ] Document current WordPress version
- [ ] Document current PHP version
- [ ] Document current MySQL version
- [ ] Document active theme and plugins
- [ ] Check DNS records (A, MX, CNAME)
- [ ] Check SSL certificate status
- [ ] Create full backup (files + database)
- [ ] Store backup in 2 separate locations
- [ ] Test backup by restoring locally (your Docker lab!)
- [ ] Get client approval before proceeding

---

## Why Clients Want to Migrate to AWS

### Performance
- Dedicated resources (no shared hosting)
- CloudFront CDN (global content delivery)
- RDS optimized for WordPress
- Auto-scaling during traffic spikes

### Security
- Latest PHP and MySQL versions
- AWS WAF (Web Application Firewall)
- DDoS protection
- Secrets Manager for credentials
- Automated security patches

### Reliability
- 99.99% uptime SLA
- Multi-AZ database replication
- Automated backups with point-in-time recovery
- Disaster recovery in minutes, not hours

### Scalability
- Handle traffic spikes (Black Friday, viral posts)
- Add resources on-demand
- No "upgrade your plan" limitations

### Cost (for high-traffic sites)
- Shared hosting: $20-50/month (limited resources)
- AWS: $50-200/month (unlimited resources, pay for what you use)

---

## Next Steps in Your Learning

1. **Practice with your Docker lab:**
   - Simulate a legacy environment
   - Practice extracting files and database
   - Practice restoring to a new environment

2. **Set up a local cPanel environment (optional):**
   - Use cPanel demo or trial
   - Get familiar with the interface

3. **Study real migration scenarios:**
   - Small blog (5GB total)
   - Medium business site (20GB total)
   - Large e-commerce site (100GB+ total)

4. **Learn search-replace tools:**
   - WP-CLI search-replace
   - Better Search Replace plugin
   - Database search-replace scripts

---

## Resources

- **cPanel Documentation:** docs.cpanel.net
- **WordPress Codex:** codex.wordpress.org
- **WP-CLI:** wp-cli.org (command-line WordPress management)
- **FileZilla:** filezilla-project.org
- **phpMyAdmin:** phpmyadmin.net

---

**Remember:** You're handling people's businesses. Always have 2 backups before making any changes. Test everything in your lab first.
