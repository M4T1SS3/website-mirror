# MONO AI Website Mirror

This is a complete mirror of the MONO AI website (monoai.framer.website).

## Structure

```
monoai-mirror/
├── index.html           # Main HTML file (all paths updated to local)
├── css/                 # CSS stylesheets
├── fonts/               # Web fonts (8 files)
├── images/              # Images and icons (17 files)
├── js/                  # JavaScript modules (20 files)
├── search/              # Search index files
└── videos/              # Video assets (2 files)
```

## How to Use

### Option 1: Open Directly
Simply open `index.html` in your web browser:
```bash
open index.html
```

### Option 2: Use a Local Server (Recommended)
For the best experience, serve the site using a local web server:

**Using Python:**
```bash
# Python 3
python3 -m http.server 8000

# Python 2
python -m SimpleHTTPServer 8000
```

**Using Node.js (http-server):**
```bash
npx http-server -p 8000
```

**Using PHP:**
```bash
php -S localhost:8000
```

Then open your browser to: `http://localhost:8000`

## What's Included

All assets have been downloaded and localized:
- ✅ HTML structure
- ✅ JavaScript modules (React, Framer Motion, custom components)
- ✅ Images and graphics
- ✅ Web fonts
- ✅ Video files
- ✅ Search indexes

## External Dependencies

The site still relies on some external resources for optimal functionality:
- Google Fonts CDN (for additional font variants)
- External links to social media and other websites

## Notes

- Original URL: https://monoai.framer.website/
- Mirrored on: January 23, 2026
- All framerusercontent.com assets have been localized
- The site is fully functional offline (except for external links)

## Backup

A backup of the original HTML file is saved as `index.html.backup`
