# WordPress Search-Replace Guide - The Serialized Data Problem

## The Migration Scenario

**Current Site:** http://localhost:8080 (legacy hosting)
**New Site:** http://limezero.com (AWS hosting)

**The Problem:** URLs are embedded EVERYWHERE in WordPress, and some are in serialized PHP data that will BREAK if you do a simple find-replace.

---

## Where URLs Hide in WordPress

### 1. wp_options Table (CRITICAL)
- `siteurl` - WordPress installation URL
- `home` - Site homepage URL
- Theme settings (serialized)
- Widget settings (serialized)
- Plugin settings (serialized)

### 2. wp_posts Table
- Post content (HTML links, images, iframes)
- Page content (same as posts)
- Post excerpts

### 3. wp_postmeta Table
- Custom fields (often serialized)
- Page builder data (serialized)
- SEO plugin data (serialized)

### 4. wp_comments Table
- Comment content (user-submitted URLs)
- Comment author URLs

### 5. wp_users and wp_usermeta
- User profile URLs
- User metadata (serialized)

---

## The Serialized Data Problem

### What is PHP Serialized Data?

PHP serialized data is a way to store complex data structures (arrays, objects) as strings in the database.

**Example:**
```php
// Original PHP array
$data = array(
    'site_url' => 'http://localhost:8080',
    'api_endpoint' => 'http://localhost:8080/api/v1/data'
);

// Serialized (stored in database)
a:2:{s:8:"site_url";s:21:"http://localhost:8080";s:12:"api_endpoint";s:32:"http://localhost:8080/api/v1/data";}
```

### The Length Count Problem

Notice the `s:21:` and `s:32:` in the serialized string?

- `s:21:` means "string with 21 characters"
- `s:32:` means "string with 32 characters"

**Let's count:**
- `http://localhost:8080` = 21 characters ✅
- `http://localhost:8080/api/v1/data` = 32 characters ✅

### What Happens with Simple Find-Replace?

If you do a simple find-replace:
- Find: `http://localhost:8080`
- Replace: `http://limezero.com`

**Result:**
```
a:2:{s:8:"site_url";s:21:"http://limezero.com";s:12:"api_endpoint";s:32:"http://limezero.com/api/v1/data";}
```

**Problem:**
- `s:21:` says "expect 21 characters"
- But `http://limezero.com` is only 19 characters!
- PHP tries to read 21 characters, gets confused, and **breaks**

**Result:** White screen of death, broken widgets, lost settings

---

## The Solution: Serialization-Aware Search-Replace

You need a tool that:
1. Finds serialized data
2. Unserializes it
3. Replaces the URLs
4. Re-serializes it with correct length counts
5. Updates the database

---

## Method 1: WP-CLI (Professional Standard)

### What is WP-CLI?
WordPress Command Line Interface - the professional tool for WordPress management.

### Installation
```bash
# Download WP-CLI
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar

# Make it executable
chmod +x wp-cli.phar

# Move to system path
sudo mv wp-cli.phar /usr/local/bin/wp

# Test
wp --info
```

### Search-Replace Command
```bash
wp search-replace 'http://localhost:8080' 'http://limezero.com' \
  --dry-run \
  --all-tables \
  --report-changed-only

# Without --dry-run to actually make changes
wp search-replace 'http://localhost:8080' 'http://limezero.com' \
  --all-tables \
  --report-changed-only
```

### Flags Explained
- `--dry-run` - Test without making changes (ALWAYS USE FIRST)
- `--all-tables` - Search all tables (not just WordPress core)
- `--report-changed-only` - Only show rows that changed
- `--skip-columns=guid` - Skip post GUID (recommended)
- `--precise` - More accurate but slower

---

## Method 2: Better Search Replace Plugin

### Installation
1. Download from wordpress.org/plugins/better-search-replace
2. Upload to `/wp-content/plugins/`
3. Activate in WordPress admin

### Usage
1. Go to Tools > Better Search Replace
2. Search for: `http://localhost:8080`
3. Replace with: `http://limezero.com`
4. Select tables (or select all)
5. Check "Run as dry run" (ALWAYS FIRST)
6. Click "Run Search/Replace"
7. Review results
8. Uncheck "Run as dry run"
9. Run again for real

### Pros
- User-friendly GUI
- Built-in dry run
- Shows exactly what will change

### Cons
- Requires WordPress to be working
- Slower than WP-CLI
- Can timeout on large databases

---

## Method 3: Search-Replace-DB Script (Emergency)

### When to Use
- WordPress is broken (can't login)
- WP-CLI not available
- Need direct database access

### Installation
```bash
# Download from interconnectit.com
wget https://github.com/interconnectit/Search-Replace-DB/archive/master.zip
unzip master.zip
mv Search-Replace-DB-master search-replace-db
```

### Usage
1. Upload to web server (e.g., `/public_html/search-replace-db/`)
2. Visit in browser: `http://yoursite.com/search-replace-db/`
3. Enter database credentials
4. Search for: `http://localhost:8080`
5. Replace with: `http://limezero.com`
6. Click "Dry run"
7. Review results
8. Click "Live run"
9. **DELETE THE SCRIPT IMMEDIATELY** (security risk)

### Security Warning
This script has full database access. Delete it after use or someone could destroy your database.

---

## Method 4: Manual SQL (Advanced)

### Simple Replace (Non-Serialized Data Only)
```sql
-- Update siteurl and home (safe, not serialized)
UPDATE wp_options 
SET option_value = REPLACE(option_value, 'http://localhost:8080', 'http://limezero.com')
WHERE option_name IN ('siteurl', 'home');

-- Update post content (safe, not serialized)
UPDATE wp_posts 
SET post_content = REPLACE(post_content, 'http://localhost:8080', 'http://limezero.com');

-- Update post excerpts (safe, not serialized)
UPDATE wp_posts 
SET post_excerpt = REPLACE(post_excerpt, 'http://localhost:8080', 'http://limezero.com');

-- Update comments (safe, not serialized)
UPDATE wp_comments 
SET comment_content = REPLACE(comment_content, 'http://localhost:8080', 'http://limezero.com');

-- Update comment author URLs (safe, not serialized)
UPDATE wp_comments 
SET comment_author_url = REPLACE(comment_author_url, 'http://localhost:8080', 'http://limezero.com');
```

### WARNING: DO NOT USE REPLACE() ON SERIALIZED DATA
```sql
-- ❌ WRONG - This will break serialized data
UPDATE wp_options 
SET option_value = REPLACE(option_value, 'http://localhost:8080', 'http://limezero.com')
WHERE option_name = 'widget_text';

-- ❌ WRONG - This will break serialized data
UPDATE wp_postmeta 
SET meta_value = REPLACE(meta_value, 'http://localhost:8080', 'http://limezero.com');
```

---

## Our Practice Scenario

### Current State
- **Site URL:** http://localhost:8080
- **Content:** 5 posts, 3 pages, 2 comments
- **Serialized Data:** 
  - Post meta (custom_settings)
  - Widget settings (widget_text)
  - Theme settings (theme_mods_twentytwentyfive)

### Migration Goal
- **New URL:** http://limezero.com
- **Challenge:** Fix all URLs including serialized data
- **Method:** WP-CLI (we'll install it in Docker)

---

## Step-by-Step Practice

### Step 1: Backup (Already Done)
✅ Created backup: `backups/pre-migration/production-backup-20260511-114101.sql`

### Step 2: Install WP-CLI in Docker Container
```bash
docker exec -it wordpress-lab-wordpress-1 bash
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
chmod +x wp-cli.phar
mv wp-cli.phar /usr/local/bin/wp
wp --info
exit
```

### Step 3: Dry Run (Test First)
```bash
docker exec -it wordpress-lab-wordpress-1 wp search-replace \
  'http://localhost:8080' \
  'http://limezero.com' \
  --dry-run \
  --all-tables \
  --allow-root
```

### Step 4: Review Results
- Check how many rows will be changed
- Verify tables affected
- Look for any errors

### Step 5: Live Run (Make Changes)
```bash
docker exec -it wordpress-lab-wordpress-1 wp search-replace \
  'http://localhost:8080' \
  'http://limezero.com' \
  --all-tables \
  --allow-root
```

### Step 6: Verify Changes
```bash
# Check wp_options
docker exec -i wordpress-lab-db-1 mysql -u root -prootpassword \
  -e "SELECT option_name, option_value FROM wordpress.wp_options WHERE option_name IN ('siteurl', 'home');"

# Check serialized data
docker exec -i wordpress-lab-db-1 mysql -u root -prootpassword \
  -e "SELECT meta_value FROM wordpress.wp_postmeta WHERE meta_key = 'custom_settings';"
```

### Step 7: Test Site
- Visit http://localhost:8080 (should still work, but show new URL in settings)
- Check posts for broken links
- Check widgets
- Check theme settings

---

## Common Mistakes to Avoid

### 1. Forgetting to Backup
**Always** create a backup before search-replace. One mistake = lost data.

### 2. Not Using Dry Run First
Always test with `--dry-run` before making real changes.

### 3. Wrong URL Format
- ❌ `http://localhost:8080/` (trailing slash)
- ✅ `http://localhost:8080` (no trailing slash)
- Be consistent with what's actually in the database

### 4. Forgetting HTTPS vs HTTP
- Old site: `http://localhost:8080`
- New site: `https://limezero.com` (note the 's')
- You may need two search-replaces

### 5. Not Checking Serialized Data
After search-replace, always verify serialized data wasn't corrupted.

### 6. Changing Post GUIDs
WordPress post GUIDs should never change. Use `--skip-columns=guid` flag.

---

## Verification Checklist

After search-replace:

- [ ] Site loads without errors
- [ ] wp_options siteurl and home updated
- [ ] Post content links work
- [ ] Images load correctly
- [ ] Widgets still work
- [ ] Theme settings intact
- [ ] Comments display correctly
- [ ] Serialized data not corrupted
- [ ] No white screen of death
- [ ] Admin panel accessible

---

## Troubleshooting

### White Screen of Death
**Cause:** Corrupted serialized data
**Fix:** Restore from backup, use proper search-replace tool

### Images Not Loading
**Cause:** URLs in post content not updated
**Fix:** Run search-replace again, check for variations (http vs https, www vs non-www)

### Widgets Disappeared
**Cause:** Corrupted serialized widget data
**Fix:** Restore from backup, use WP-CLI or Better Search Replace plugin

### Redirect Loop
**Cause:** Mismatch between siteurl and home in wp_options
**Fix:** Manually update both to same value

---

## Real-World Considerations

### Multiple URL Variations
You may need to replace:
- `http://localhost:8080`
- `https://localhost:8080`
- `http://www.localhost:8080`
- `//localhost:8080` (protocol-relative)

### Staging to Production
- Staging: `http://staging.limezero.com`
- Production: `https://limezero.com`
- Run search-replace during final cutover

### Large Databases
- 1GB+ databases can take 10-30 minutes
- Use WP-CLI (faster than plugins)
- Consider running on database server directly

---

## Next Steps

Ready to practice? Let's:
1. Install WP-CLI in your Docker container
2. Run dry-run search-replace
3. Examine the serialized data before/after
4. Intentionally break it with wrong method
5. Restore and fix it properly

This is where you'll really understand the serialized data problem!
