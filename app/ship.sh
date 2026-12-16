#!/bin/zsh
# Build and deploy the static export to Cloudflare Pages (project passionate-learning).
set -e
cd "$(dirname "$0")"
npx tsx scripts/validate-content.ts
npx vitest run > /tmp/pl-test.log 2>&1 || { tail -20 /tmp/pl-test.log; echo "TESTS FAILED: not deploying"; exit 1; }
npx next build > /tmp/pl-build.log 2>&1 || { tail -30 /tmp/pl-build.log; exit 1; }
cat > out/vercel.json <<'JSON'
{ "cleanUrls": false, "trailingSlash": true,
  "headers": [ { "source": "/(.*)", "headers": [
    { "key": "Content-Security-Policy", "value": "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self' data:; connect-src 'self'; media-src 'self' blob:; worker-src 'self'; frame-src 'self'; frame-ancestors 'self' https://jamesdare.com https://www.jamesdare.com; base-uri 'self'; form-action 'self'; object-src 'none'" },
    { "key": "Strict-Transport-Security", "value": "max-age=63072000; includeSubDomains; preload" },
    { "key": "X-Content-Type-Options", "value": "nosniff" },
    { "key": "Referrer-Policy", "value": "strict-origin-when-cross-origin" },
    { "key": "Permissions-Policy", "value": "camera=(), microphone=(), geolocation=()" } ] },
    { "source": "/sw.js", "headers": [ { "key": "Cache-Control", "value": "no-cache" } ] } ] }
JSON
# Cloudflare Pages since 2026-12-04: the header file above is converted to _headers, then dropped.
python3 "$HOME/.claude/skills/cloudflare-pages-deploy/scripts/vercel-json-to-pages.py" out/vercel.json out
rm out/vercel.json
npx --yes wrangler@4 pages deploy out --project-name=passionate-learning --branch=main > /tmp/pl-deploy.log 2>&1 || { tail -20 /tmp/pl-deploy.log; exit 1; }
tail -2 /tmp/pl-deploy.log
