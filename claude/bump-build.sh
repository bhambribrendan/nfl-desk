#!/bin/sh
# Stamp index.html with a fresh BUILD id so open copies of the app reload into the new version.
# Run right before committing a change to index.html.
cd "$(dirname "$0")/.." && sed -i -E "s/const BUILD = '[^']*'/const BUILD = '$(date -u +%Y%m%d-%H%M%S)'/" index.html && grep -o "const BUILD = '[^']*'" index.html
