# Website Mirror - AI-Powered Web Cloner

A powerful bash script that downloads and archives complete websites locally for offline use, with support for modern frameworks like Framer, Next.js, and custom web applications.

## Features

✨ **Complete Website Archival**
- Downloads entire website structure to local directory
- Extracts and downloads all resources automatically
- Converts all external URLs to local file paths

📦 **Supports All Asset Types**
- HTML pages
- JavaScript (ES6 modules, CommonJS)
- CSS stylesheets
- Images (PNG, JPG, GIF, SVG, WebP)
- Web fonts (WOFF2, WOFF, TTF, OTF)
- Videos (MP4, WebM, OGG)
- JSON data files

🔧 **Smart Processing**
- Automatically detects and downloads nested resources
- Handles CDN-hosted assets
- Updates all paths in HTML to point to local files
- Creates organized directory structure
- Backs up original HTML

## Installation

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/website-mirror.git
cd website-mirror

# Make script executable
chmod +x mirror-website.sh

# (Optional) Add to PATH
export PATH="$PATH:$(pwd)"
```

## Usage

### Basic Usage

```bash
./mirror-website.sh <URL> [output-directory]
```

### Examples

**Mirror a website with auto-generated directory name:**
```bash
./mirror-website.sh https://example.com
# Creates: example.com-mirror/
```

**Mirror with custom directory name:**
```bash
./mirror-website.sh https://example.com my-site
# Creates: my-site/
```

**From parent directory:**
```bash
cd /Users/markorester/apps
./website-mirror/mirror-website.sh https://another-site.com
```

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

## What It Does

1. ✅ Downloads the main HTML page
2. ✅ Extracts and downloads all JavaScript files (.js, .mjs)
3. ✅ Extracts and downloads all CSS files
4. ✅ Extracts and downloads all images (PNG, JPG, GIF, SVG, WebP)
5. ✅ Extracts and downloads all fonts (WOFF2, WOFF, TTF, OTF)
6. ✅ Extracts and downloads all videos (MP4, WebM, OGG)
7. ✅ Extracts and downloads JSON data files
8. ✅ Updates all paths in the HTML to point to local files
9. ✅ Creates a README with instructions
10. ✅ Backs up the original HTML

## View Your Mirrored Site

After mirroring, serve the site with a local HTTP server:

```bash
cd your-site-mirror/
python3 -m http.server 8000
open http://localhost:8000
```

### Other Options

**Node.js (http-server):**
```bash
npx http-server -p 8000
```

**PHP:**
```bash
php -S localhost:8000
```

## Tips & Configuration

### Add to PATH (Optional)

```bash
# Add to ~/.zshrc or ~/.bashrc
echo 'export PATH="$PATH:/Users/markorester/apps/website-mirror"' >> ~/.zshrc
source ~/.zshrc

# Now run from anywhere:
mirror-website.sh https://mysite.com
```

### Create an Alias (Optional)

```bash
# Add to ~/.zshrc or ~/.bashrc
echo 'alias mirror="/Users/markorester/apps/website-mirror/mirror-website.sh"' >> ~/.zshrc
source ~/.zshrc

# Usage:
mirror https://mysite.com
```

## Limitations

- Works best with modern websites that use CDN-hosted assets
- Some websites with complex dynamic loading may require manual work
- Authentication-protected resources won't be downloaded
- External 3rd party integrations (analytics, chat widgets) will still try to load from remote URLs
- Client-side rendered pages may not capture all content

## Troubleshooting

### "Failed" Messages During Download

Some assets may fail to download if:
- They're behind authentication
- They've been moved or deleted
- The CDN blocks automated requests
- They require specific headers

The script will continue and download what it can.

### Site Doesn't Work Properly

- Make sure to serve it via HTTP server (not just opening index.html)
- Check browser console for missing resources (F12 → Console)
- Some sites may have additional dependencies not captured by the script
- Try adjusting the script to extract additional resource types

## Supported Websites

This script works best with:
- Framer websites
- Next.js applications
- Static site generators (Hugo, Jekyll, etc.)
- Single Page Applications (SPAs)
- Standard HTML/CSS/JS websites

## Requirements

- `curl` - for downloading files
- `grep` / `sed` - for text processing
- `bash` - shell interpreter
- Standard Unix utilities (sort, uniq, etc.)

All are included by default on macOS and Linux.

## Performance Notes

- Large websites (100+MB) may take 5-30 minutes to download
- Network speed significantly affects download time
- Consider running on a fast connection for best results

## License

MIT License - feel free to use and modify

## Contributing

Contributions welcome! Feel free to:
- Report bugs
- Suggest features
- Submit pull requests
- Improve documentation

## Support

For issues, questions, or suggestions, please open an issue on GitHub.

---

**Happy archiving!** 📚
