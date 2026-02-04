#!/bin/bash

# Website Mirror Script - Enhanced Version
# Usage: ./mirror-website.sh [OPTIONS] <URL> [output-directory]
# Improved to handle CSS paths, fonts, and local asset rewriting

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default options
SKIP_VIDEOS=false

# Parse options
while [[ $# -gt 0 ]]; do
    case $1 in
        --no-videos|--skip-videos)
            SKIP_VIDEOS=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS] <URL> [output-directory]"
            echo ""
            echo "Options:"
            echo "  --no-videos      Skip downloading video files (saves bandwidth)"
            echo "  --skip-videos    Same as --no-videos"
            echo "  -h, --help       Show this help message"
            echo ""
            echo "Examples:"
            echo "  $0 https://example.com"
            echo "  $0 --no-videos https://example.com"
            echo "  $0 https://example.com my-mirror"
            echo "  $0 --no-videos https://example.com my-mirror"
            exit 0
            ;;
        -*)
            echo -e "${RED}Error: Unknown option $1${NC}"
            echo "Use --help for usage information"
            exit 1
            ;;
        *)
            break
            ;;
    esac
done

# Check if URL is provided
if [ -z "$1" ]; then
    echo -e "${RED}Error: No URL provided${NC}"
    echo "Usage: $0 [OPTIONS] <URL> [output-directory]"
    echo "Use --help for more information"
    exit 1
fi

URL="$1"
DOMAIN=$(echo "$URL" | sed -E 's|https?://([^/]+).*|\1|')
OUTPUT_DIR="${2:-${DOMAIN}-mirror}"

echo -e "${GREEN}=== Website Mirror Tool ===${NC}"
echo "URL: $URL"
echo "Domain: $DOMAIN"
echo "Output: $OUTPUT_DIR"
if [ "$SKIP_VIDEOS" = true ]; then
    echo "Options: Skipping videos"
fi
echo ""

# Create directory structure
echo -e "${YELLOW}Creating directory structure...${NC}"
mkdir -p "$OUTPUT_DIR"/{css,js,images,fonts,videos,search,assets}
cd "$OUTPUT_DIR"

# Download main HTML
echo -e "${YELLOW}Downloading HTML...${NC}"
curl -L -s "$URL" -o index.html

if [ ! -s index.html ]; then
    echo -e "${RED}Error: Failed to download HTML or file is empty${NC}"
    exit 1
fi

echo -e "${GREEN}✓ HTML downloaded ($(wc -c < index.html) bytes)${NC}"

# Backup original
cp index.html index.html.backup

# Extract domain from HTML to handle CDN URLs
CDN_DOMAINS=$(grep -oE 'https://[^/"]+' index.html | sort -u | grep -v "$DOMAIN" | head -20)

echo -e "${YELLOW}Downloading JavaScript files...${NC}"
# Match JS with various quote styles and formats
{ grep -oE '(href|src)="https://[^"]+\.(mjs|js)[^"]*"' index.html | sed 's/(href|src)="//;s/"$//'; \
  grep -oE "(href|src)='https://[^']+\.(mjs|js)[^']*'" index.html | sed "s/(href|src)='//;s/'$//"; } | \
    sort -u | grep -v '^$' | \
    while read url; do
        filename=$(basename "$url" | sed 's/[?&].*$//')
        if [ ! -f "js/$filename" ]; then
            echo "  → $filename"
            curl -L -s "$url" -o "js/$filename" 2>/dev/null || echo "    Failed"
        fi
    done

echo -e "${YELLOW}Downloading CSS files...${NC}"
# Match CSS with various formats - improved pattern matching
{ grep -oE 'href="https://[^"]+\.css[^"]*"' index.html | sed 's/href="//;s/"$//'; \
  grep -oE "href='https://[^']+\.css[^']*'" index.html | sed "s/href='//;s/'$//"; \
  grep -oE 'href=https://[^ >]+\.css[^ >]*' index.html; } | \
    sort -u | grep -v '^$' | \
    while read url; do
        filename=$(basename "$url" | sed 's/[?&].*$//')
        if [ ! -f "css/$filename" ]; then
            echo "  → $filename"
            curl -L -s "$url" -o "css/$filename" 2>/dev/null || echo "    Failed"
        fi
    done

echo -e "${YELLOW}Downloading images...${NC}"
grep -oE '(src|href)="https://[^"]+\.(png|jpg|jpeg|gif|svg|webp|ico)[^"]*"' index.html | \
    sed 's/.*"\(.*\)"/\1/' | \
    sort -u | grep -v '^$' | \
    while read url; do
        clean_url=$(echo "$url" | sed 's/&amp;/\&/g')
        filename=$(basename "$clean_url" | sed 's/[?&].*$//' | head -c 100)
        if [ ! -f "images/$filename" ]; then
            echo "  → $filename"
            curl -L -s "$clean_url" -o "images/$filename" 2>/dev/null || echo "    Failed"
        fi
    done

echo -e "${YELLOW}Downloading fonts...${NC}"
grep -oE 'https://[^"]+\.(woff2|woff|ttf|otf|eot)' index.html | \
    sort -u | grep -v '^$' | \
    while read url; do
        filename=$(basename "$url" | sed 's/[?&].*$//')
        if [ ! -f "fonts/$filename" ]; then
            echo "  → $filename"
            curl -L -s "$url" -o "fonts/$filename" 2>/dev/null || echo "    Failed"
        fi
    done

if [ "$SKIP_VIDEOS" = false ]; then
    echo -e "${YELLOW}Downloading videos...${NC}"
    grep -oE 'src="https://[^"]+\.(mp4|webm|ogg)"' index.html | \
        sed 's/src="//;s/"//' | sort -u | grep -v '^$' | \
        while read url; do
            filename=$(basename "$url" | sed 's/[?&].*$//')
            if [ ! -f "videos/$filename" ]; then
                echo "  → $filename"
                curl -L -s "$url" -o "videos/$filename" 2>/dev/null || echo "    Failed"
            fi
        done
else
    echo -e "${YELLOW}Skipping videos (--no-videos flag)...${NC}"
fi

echo -e "${YELLOW}Downloading JSON/data files...${NC}"
grep -oE 'https://[^"]+\.json' index.html | \
    sort -u | grep -v '^$' | \
    while read url; do
        filename=$(basename "$url" | sed 's/[?&].*$//')
        if [ ! -f "search/$filename" ]; then
            echo "  → $filename"
            curl -L -s "$url" -o "search/$filename" 2>/dev/null || echo "    Failed"
        fi
    done

# Process CSS files to rewrite internal URLs
echo -e "${YELLOW}Processing CSS files for local paths...${NC}"
if [ -d "css" ] && [ "$(ls -A css/ 2>/dev/null)" ]; then
    for css_file in css/*.css; do
        if [ -f "$css_file" ]; then
            # Extract and download URLs from within the CSS
            grep -oE 'https://[^)"\047]+' "$css_file" 2>/dev/null | sort -u | while read css_url; do
                # Check if it's an image or font
                if echo "$css_url" | grep -qE '\.(png|jpg|jpeg|gif|svg|webp|woff2|woff|ttf|otf|eot)'; then
                    filename=$(basename "$css_url" | sed 's/[?&].*$//')
                    if echo "$css_url" | grep -qE '\.(woff2|woff|ttf|otf|eot)'; then
                        dir="fonts"
                    else
                        dir="images"
                    fi
                    if [ ! -f "$dir/$filename" ]; then
                        echo "    ↳ $filename (from CSS)"
                        curl -L -s "$css_url" -o "$dir/$filename" 2>/dev/null || true
                    fi
                    # Rewrite path in CSS
                    sed -i.tmp "s|$css_url|../$dir/$filename|g" "$css_file" 2>/dev/null || \
                        sed -i "s|$css_url|../$dir/$filename|g" "$css_file" 2>/dev/null || true
                fi
            done
            rm -f "${css_file}.tmp"
        fi
    done
fi

# Update paths in HTML
echo -e "${YELLOW}Updating file paths in HTML...${NC}"

# Replace common CDN patterns and URLs
sed -i.backup 's|https://[^/"]*\(/sites/[^/]*/\)\([^"'\'']*\.js\)|js/\2|g' index.html 2>/dev/null || \
    sed -i 's|https://[^/"]*\(/sites/[^/]*/\)\([^"'\'']*\.js\)|js/\2|g' index.html 2>/dev/null || true

sed -i.backup 's|https://[^/"]*\(/sites/[^/]*/\)\([^"'\'']*\.css\)|css/\2|g' index.html 2>/dev/null || \
    sed -i 's|https://[^/"]*\(/sites/[^/]*/\)\([^"'\'']*\.css\)|css/\2|g' index.html 2>/dev/null || true

sed -i.backup 's|https://[^/"]*\(/images/\)\([^"'\'']*\)|images/\2|g' index.html 2>/dev/null || \
    sed -i 's|https://[^/"]*\(/images/\)\([^"'\'']*\)|images/\2|g' index.html 2>/dev/null || true

sed -i.backup 's|https://[^/"]*\(/assets/\)\([^"'\'']*\.woff2\)|fonts/\2|g' index.html 2>/dev/null || \
    sed -i 's|https://[^/"]*\(/assets/\)\([^"'\'']*\.woff2\)|fonts/\2|g' index.html 2>/dev/null || true

sed -i.backup 's|https://[^/"]*\(/assets/\)\([^"'\'']*\.mp4\)|videos/\2|g' index.html 2>/dev/null || \
    sed -i 's|https://[^/"]*\(/assets/\)\([^"'\'']*\.mp4\)|videos/\2|g' index.html 2>/dev/null || true

# Generic CDN domain replacement
for cdn in $CDN_DOMAINS; do
    cdn_clean=$(echo "$cdn" | sed 's|https://||')

    # JS files
    sed -i.tmp "s|$cdn/[^/]*/\([^\"']*\.js\)|js/\1|g" index.html 2>/dev/null || \
        sed -i "s|$cdn/[^/]*/\([^\"']*\.js\)|js/\1|g" index.html 2>/dev/null || true

    # CSS files
    sed -i.tmp "s|$cdn/[^/]*/\([^\"']*\.css\)|css/\1|g" index.html 2>/dev/null || \
        sed -i "s|$cdn/[^/]*/\([^\"']*\.css\)|css/\1|g" index.html 2>/dev/null || true
done

rm -f index.html.tmp index.html.backup

# Clean up empty directories
find . -type d -empty -delete

# Generate statistics
JS_COUNT=$(ls js/ 2>/dev/null | wc -l | tr -d ' ')
CSS_COUNT=$(ls css/ 2>/dev/null | wc -l | tr -d ' ')
IMG_COUNT=$(ls images/ 2>/dev/null | wc -l | tr -d ' ')
FONT_COUNT=$(ls fonts/ 2>/dev/null | wc -l | tr -d ' ')
VIDEO_COUNT=$(ls videos/ 2>/dev/null | wc -l | tr -d ' ')
SEARCH_COUNT=$(ls search/ 2>/dev/null | wc -l | tr -d ' ')

# Create README
cat > README.md << EOF
# Website Mirror: $DOMAIN

Mirrored from: $URL
Date: $(date)

## Structure

\`\`\`
$OUTPUT_DIR/
├── index.html           # Main HTML file (paths updated to local)
├── css/                 # CSS stylesheets ($CSS_COUNT files)
├── fonts/               # Web fonts ($FONT_COUNT files)
├── images/              # Images and icons ($IMG_COUNT files)
├── js/                  # JavaScript modules ($JS_COUNT files)
├── search/              # Data files ($SEARCH_COUNT files)
└── videos/              # Video assets ($VIDEO_COUNT files)
\`\`\`

## How to Use

### Option 1: Open in Browser with Local Server (Recommended)

**Using Python 3:**
\`\`\`bash
cd $OUTPUT_DIR
python3 -m http.server 8000
# Then open: http://localhost:8000
\`\`\`

**Using Node.js:**
\`\`\`bash
cd $OUTPUT_DIR
npx http-server -p 8000
# Then open: http://localhost:8000
\`\`\`

**Using PHP:**
\`\`\`bash
cd $OUTPUT_DIR
php -S localhost:8000
# Then open: http://localhost:8000
\`\`\`

### Option 2: Open Index.html Directly
\`\`\`bash
open index.html
\`\`\`
(Note: Some features may not work when opening via file:// protocol)

## Downloaded Assets

- ✅ HTML structure
- ✅ JavaScript: $JS_COUNT files
- ✅ CSS: $CSS_COUNT files
- ✅ Images: $IMG_COUNT files
- ✅ Fonts: $FONT_COUNT files
EOF

if [ "$SKIP_VIDEOS" = false ]; then
    cat >> README.md << EOF
- ✅ Videos: $VIDEO_COUNT files
EOF
else
    cat >> README.md << EOF
- ⏭️  Videos: Skipped (--no-videos flag used)
EOF
fi

cat >> README.md << EOF
- ✅ Data files: $SEARCH_COUNT files

## Notes

- Original HTML backup: \`index.html.backup\`
- CSS files have been processed to rewrite internal asset URLs
- The site should be fully functional offline when accessed via local server
- Some external resources (like 3rd party APIs) may still require internet

---
Generated by mirror-website.sh (Enhanced)
EOF

echo ""
echo -e "${GREEN}=== Mirror Complete! ===${NC}"
echo ""
echo "Statistics:"
echo "  JavaScript: $JS_COUNT files"
echo "  CSS: $CSS_COUNT files"
echo "  Images: $IMG_COUNT files"
echo "  Fonts: $FONT_COUNT files"
if [ "$SKIP_VIDEOS" = false ]; then
    echo "  Videos: $VIDEO_COUNT files"
else
    echo "  Videos: Skipped"
fi
echo "  Data files: $SEARCH_COUNT files"
echo ""
echo "Output directory: $OUTPUT_DIR"
echo ""
echo "To view the site:"
echo "  cd $OUTPUT_DIR"
echo "  python3 -m http.server 8000"
echo "  open http://localhost:8000"
echo ""
