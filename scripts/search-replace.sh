#!/bin/bash

# WP-CLI Search-Replace Wrapper
# Safer search-replace with dry-run first

# Usage: ./search-replace.sh OLD_URL NEW_URL [WORDPRESS_PATH]
# Example: ./search-replace.sh "http://localhost:8080" "https://newsite.com" /var/www/html

if [ $# -lt 2 ]; then
    echo "Usage: $0 OLD_URL NEW_URL [WORDPRESS_PATH]"
    echo "Example: $0 'http://localhost:8080' 'https://newsite.com' /var/www/html"
    exit 1
fi

OLD_URL=$1
NEW_URL=$2
WP_PATH=${3:-.}

echo "WordPress Search-Replace"
echo "========================"
echo "Old URL: $OLD_URL"
echo "New URL: $NEW_URL"
echo "Path: $WP_PATH"
echo ""

# Check if WP-CLI is installed
if ! command -v wp &> /dev/null; then
    echo "❌ WP-CLI not found. Install from: https://wp-cli.org"
    exit 1
fi

# Run dry-run first
echo "Running dry-run (no changes will be made)..."
echo ""

wp search-replace "$OLD_URL" "$NEW_URL" \
    --dry-run \
    --all-tables \
    --precise \
    --skip-columns=guid \
    --path=$WP_PATH

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Dry-run failed"
    exit 1
fi

echo ""
echo "Dry-run complete. Review the output above."
echo ""
read -p "Run for real? This will change your database. (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Cancelled"
    exit 0
fi

echo ""
echo "Running search-replace..."

wp search-replace "$OLD_URL" "$NEW_URL" \
    --all-tables \
    --precise \
    --skip-columns=guid \
    --report-changed-only \
    --path=$WP_PATH

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Search-replace complete"
    echo ""
    echo "Verify critical settings:"
    echo "wp db query \"SELECT option_name, option_value FROM wp_options WHERE option_name IN ('siteurl', 'home');\" --path=$WP_PATH"
else
    echo ""
    echo "❌ Search-replace failed"
    exit 1
fi
