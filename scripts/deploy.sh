#!/bin/sh
# Copy only the public site files into dist/ and deploy them to Cloudflare Pages.
# Content/ (raw photos, transcripts, purchased source art) and scripts/ are never uploaded.
# presentation/ (sales deck, login-only via functions/_middleware.js) ships with its git-ignored local files:
# two sprig PNGs and the presenter photo (presentation/img/).
# functions/ (login gate + auth API) is picked up from the repo root; bindings live in wrangler.toml.
# Run from the repo root: sh scripts/deploy.sh
set -e
rm -rf dist && mkdir dist
cp *.html _headers robots.txt dist/
cp -R assets modules presentation dist/
rm -f dist/presentation/.gitignore
rm -f dist/assets/illustrations/sprig-*.png
find dist -name .DS_Store -delete
# wrangler OAuth no longer works here: use the API token from Keychain (claude-cloudflare, needs Account > Cloudflare Pages: Edit)
export CLOUDFLARE_ACCOUNT_ID="${CLOUDFLARE_ACCOUNT_ID:-ced23afdf7ed19fad632c8efed59bb6f}"
export CLOUDFLARE_API_TOKEN="${CLOUDFLARE_API_TOKEN:-$(security find-generic-password -s claude-cloudflare -w)}"
npx --yes wrangler@4 pages deploy dist --project-name siorbaty-mozhna --branch main --commit-dirty=true
