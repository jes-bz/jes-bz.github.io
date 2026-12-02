#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

stage=.cloudflare/site-assets
rm -rf -- "$stage"
mkdir -p -- "$stage"

assets=(
  index.html
  style.css
  favicon.ico
  images/JesseLogo.png
  images/JesseLogo.svg
  images/github-icon.png
  images/instagram-icon.png
  images/linkedin-icon.png
  images/optimized/JesseLogo.png
  images/optimized/JesseLogo.svg
  images/optimized/github-icon.png
  images/optimized/instagram-icon.png
  images/optimized/linkedin-icon.png
  pdf/JesseBrizziResume.pdf
)

for asset in "${assets[@]}"; do
  destination="$stage/$asset"
  mkdir -p -- "$(dirname -- "$destination")"
  cp -- "$asset" "$destination"
done

# Serve both / and /index.html with the same status as GitHub Pages.
printf '%s\n' '/ /index.html 200' > "$stage/_redirects"

