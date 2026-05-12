# WordPress Database Structure - Core Tables

## The 12 Core WordPress Tables

### Content Tables (The Important Ones)

**1. wp_posts**
- Stores ALL content: posts, pages, custom post types, revisions
- Most important table for content migration
- Key columns: ID, post_author, post_date, post_content, post_title, post_status, post_type

**2. wp_postmeta**
- Stores metadata for posts (custom fields, featured images, SEO data)
- Key-value pairs linked to post IDs
- Key columns: meta_id, post_id, meta_key, meta_value

**3. wp_comments**
- All comments on posts/pages
- Key columns: comment_ID, comment_post_ID, comment_author, comment_content

**4. wp_commentmeta**
- Metadata for comments
- Similar structure to wp_postmeta

### User Tables

**5. wp_users**
- User accounts (username, email, password hash)
- Key columns: ID, user_login, user_email, user_registered

**6. wp_usermeta**
- User metadata (roles, capabilities, profile info)
- Key columns: umeta_id, user_id, meta_key, meta_value

### Taxonomy Tables (Categories/Tags)

**7. wp_terms**
- Stores category/tag names
- Key columns: term_id, name, slug

**8. wp_term_taxonomy**
- Defines what type each term is (category, tag, custom taxonomy)
- Key columns: term_taxonomy_id, term_id, taxonomy

**9. wp_term_relationships**
- Links posts to their categories/tags
- Key columns: object_id (post ID), term_taxonomy_id

### System Tables

**10. wp_options**
- **CRITICAL FOR MIGRATION** - Site settings, URLs, plugin settings
- Key columns: option_id, option_name, option_value
- Important options: siteurl, home, active_plugins

**11. wp_links**
- Blogroll/link manager (rarely used anymore)

**12. wp_termmeta**
- Metadata for taxonomy terms
- Added in WordPress 4.4

## Critical Migration Points

### 1. Site URL Changes
When migrating, you MUST update these in wp_options:
- `siteurl` - WordPress installation URL
- `home` - Site homepage URL

### 2. Serialized Data
WordPress stores PHP serialized data in:
- wp_options (option_value)
- wp_postmeta (meta_value)
- wp_usermeta (meta_value)

**Problem:** Serialized data contains string lengths. If you change URLs, you must update the lengths!

Example:
```
# Before (domain.com = 10 chars)
s:10:"domain.com";

# After (newdomain.com = 13 chars) - MUST update the number!
s:13:"newdomain.com";
```

### 3. File Paths
Check for hardcoded paths in:
- wp_posts.post_content (image URLs in content)
- wp_postmeta (featured images, gallery data)
- wp_options (upload paths)

## Common Migration Issues

1. **Broken images** - Old domain URLs in content
2. **White screen of death** - Wrong siteurl/home in wp_options
3. **Missing plugins** - Serialized data corruption
4. **Broken links** - Internal links with old domain
5. **Missing media** - Files not migrated from wp-content/uploads/

## Next Steps

1. Explore these tables in phpMyAdmin
2. Practice mysqldump exports
3. Learn search-replace techniques
4. Understand wp-config.php database connection
