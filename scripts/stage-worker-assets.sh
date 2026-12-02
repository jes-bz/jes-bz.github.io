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
  vids/code-hd_1920_1080_25fps.mp4
  vids/code-hd_1920_1080_25fps.webm
  vids/code_720p.mp4
  vids/code_720p.webm
  vids/fly-hd_1920_1080_30fps.mp4
  vids/fly-hd_1920_1080_30fps.webm
  vids/fly_720p.mp4
  vids/fly_720p.webm
  vids/work-hd_1920_1080_30fps.mp4
  vids/work-hd_1920_1080_30fps.webm
  vids/work_720p.mp4
  vids/work_720p.webm
)

for asset in "${assets[@]}"; do
  destination="$stage/$asset"
  mkdir -p -- "$(dirname -- "$destination")"
  cp -- "$asset" "$destination"
done

# Serve both / and /index.html with the same status as GitHub Pages.
printf '%s\n' '/ /index.html 200' > "$stage/_redirects"

node --input-type=module - "$stage/vids" > .cloudflare/video-sizes.json <<'JS'
import { readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';

const directory = process.argv[2];
const sizes = Object.fromEntries(readdirSync(directory).map(name => [
  `/vids/${name}`, statSync(join(directory, name)).size,
]));
console.log(JSON.stringify(sizes));
JS
