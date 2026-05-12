# WordPress Migration Toolkit

Toolkit for migrating WordPress sites from legacy hosting (cPanel, shared hosting) to AWS infrastructure.

Built while learning WordPress migrations. Includes guides, scripts, and a Docker lab for practice.

## What's Here

### Documentation (`/docs`)
Guides I wrote while learning:
- **Database Structure** - The 12 core WordPress tables and what they do
- **Legacy Hosting** - cPanel, shared hosting, LAMP stack
- **Serialized Data** - Why simple find-replace breaks WordPress
- **Cheat Sheet** - Commands I need to know cold

### Scripts (`/scripts`)
Bash scripts for common tasks:
- Database backup with timestamps
- WordPress file extraction
- Backup verification
- Search-replace wrapper for WP-CLI

### Docker Lab (`/docker-lab`)
Practice environment so I don't break real sites:
- WordPress 6.9.4 + MySQL 8.0 + phpMyAdmin
- Sample data for testing migrations
- Extraction checklist

### Case Studies (`/case-studies`)
Real migration scenarios I'm practicing (coming soon)

## Learning Path

**Week 1: Database Fundamentals** ✅
- WordPress database structure
- mysqldump and mysql commands
- Serialized data problem
- Professional extraction workflow

**Week 2: Legacy Hosting** (in progress)
- cPanel deep dive
- FTP/SFTP file transfers
- Shared hosting limitations

**Week 3: AWS Database Services**
- RDS setup and configuration
- Database migration with DMS
- Secrets Manager for credentials

**Week 4: Migration Techniques**
- Search-replace with WP-CLI
- DNS cutover strategies
- Testing and verification

**Week 5: Production WordPress on AWS**
- EC2 + RDS architecture
- CloudFront CDN setup
- S3 for media offloading

## Tech Stack

- WordPress 6.9+
- MySQL 8.0
- WP-CLI
- Docker
- Bash
- AWS (RDS, EC2, S3, CloudFront)

## Contact

Keith Vose | kmvose@gmail.com | [GitHub](https://github.com/KeithMV)
