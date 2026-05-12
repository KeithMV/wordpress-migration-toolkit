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

## Tech Stack

- WordPress 6.9+
- MySQL 8.0
- WP-CLI
- Docker
- Bash
- AWS (RDS, EC2, S3, CloudFront)

## Contact

Keith Vose | kmvose@gmail.com | [GitHub](https://github.com/KeithMV)
