# Website Mirror Script - Usage Guide

This script allows you to mirror any website you own into a fully offline-capable copy.

## Location

The script is located at: `/Users/markorester/apps/rotqo/monoai-mirror/mirror-website.sh`

You can move it anywhere you like, or add it to your PATH for easy access.

## Basic Usage

```bash
./mirror-website.sh <URL> [output-directory]
```

### Parameters

- `<URL>` (required): The full URL of the website to mirror
- `[output-directory]` (optional): Name of the output directory (default: domain-mirror)

## Examples

### Example 1: Mirror a website (auto-named directory)
```bash
./mirror-website.sh https://example.com
```
This creates a directory called `example.com-mirror/`

### Example 2: Mirror with custom directory name
```bash
./mirror-website.sh https://mysite.framer.website my-awesome-site
```
This creates a directory called `my-awesome-site/`

### Example 3: Mirror from parent directory
```bash
cd /Users/markorester/apps/rotqo
./monoai-mirror/mirror-website.sh https://another-site.com
```

## What It Does

The script will:

1. ✅ Download the main HTML page
2. ✅ Extract and download all JavaScript files (.js, .mjs)
3. ✅ Extract and download all CSS files
4. ✅ Extract and download all images (PNG, JPG, GIF, SVG, WebP)
5. ✅ Extract and download all fonts (WOFF2, WOFF, TTF, OTF)
6. ✅ Extract and download all videos (MP4, WebM, OGG)
7. ✅ Extract and download JSON data files
8. ✅ Update all paths in the HTML to point to local files
9. ✅ Create a README with instructions
10. ✅ Backup the original HTML

## Output Structure

```
your-site-mirror/
├── index.html              # Modified HTML with local paths
├── index.html.backup       # Original HTML
├── README.md               # Auto-generated documentation
├── css/                    # Stylesheets
├── js/                     # JavaScript files
├── images/                 # All images
├── fonts/                  # Web fonts
├── videos/                 # Video files
└── search/                 # JSON data files
```

## After Mirroring

To view your mirrored site:

```bash
cd your-site-mirror/
python3 -m http.server 8000
open http://localhost:8000
```

## Tips

### Add to PATH (Optional)
To use the script from anywhere:

```bash
# Add to ~/.zshrc or ~/.bashrc
echo 'export PATH="$PATH:/Users/markorester/apps/rotqo/monoai-mirror"' >> ~/.zshrc
source ~/.zshrc

# Now you can run from anywhere:
cd ~/Downloads
mirror-website.sh https://mysite.com
```

### Create an Alias (Optional)
```bash
# Add to ~/.zshrc or ~/.bashrc
echo 'alias mirror="/Users/markorester/apps/rotqo/monoai-mirror/mirror-website.sh"' >> ~/.zshrc
source ~/.zshrc

# Now you can use:
mirror https://mysite.com
```

## Limitations

- The script works best with modern websites that use CDN-hosted assets
- Some websites with complex dynamic loading may require additional manual work
- Authentication-protected resources won't be downloaded
- External 3rd party integrations (analytics, chat widgets) will still try to load from remote URLs

## Troubleshooting

### "Failed" messages during download
Some assets may fail to download if:
- They're behind authentication
- They've been moved or deleted
- The CDN blocks automated requests

The script will continue and download what it can.

### Site doesn't work properly
- Make sure to serve it via HTTP server (not just opening index.html)
- Check browser console for missing resources
- Some sites may have additional dependencies not captured by the script

## Support

This script was created to mirror Framer websites and similar modern web apps. It should work with most websites, but may need customization for specific platforms.

---
Created: January 23, 2026
