#!/usr/bin/env bash
# Integrity tripwire for English Chunks.
# Fails if the app starts talking to new hosts, loosens its
# Content-Security-Policy, gains risky code patterns, or the repo
# gains files outside the allowlist. Run from the repository root.
set -euo pipefail

fail=0
report() { echo "::error::$1"; fail=1; }

APP="index.html"

# 1. Only these hosts may appear anywhere in the app.
ALLOWED_HOSTS="api.anthropic.com api.elevenlabs.io cdn.tailwindcss.com"
while read -r host; do
  [ -z "$host" ] && continue
  case " $ALLOWED_HOSTS " in
    *" $host "*) ;;
    *) report "Unexpected host in $APP: $host" ;;
  esac
done < <(grep -oE "https?://[A-Za-z0-9.-]+" "$APP" | sed -E 's#https?://##' | sort -u)

# 2. The Content-Security-Policy must stay exactly as reviewed.
EXPECTED_CSP="default-src 'none'; script-src 'self' 'unsafe-inline' https://cdn.tailwindcss.com; style-src 'self' 'unsafe-inline'; connect-src https://api.anthropic.com https://api.elevenlabs.io; img-src 'self' data: blob:; media-src blob:; font-src 'self'; base-uri 'none'; form-action 'none'; object-src 'none'"
csp_count=$(grep -c 'http-equiv="Content-Security-Policy"' "$APP" || true)
if [ "$csp_count" != "1" ]; then
  report "Expected exactly one Content-Security-Policy meta tag, found $csp_count"
elif ! grep -qF "content=\"$EXPECTED_CSP\"" "$APP"; then
  report "Content-Security-Policy differs from the reviewed policy"
fi

# 3. Code patterns that have no place in this app.
for pattern in 'eval(' 'new Function(' 'atob(' 'document.write(' 'sendBeacon(' 'new WebSocket(' 'import(' '<iframe' '<object' '<embed' 'String.fromCharCode(0x'; do
  if grep -qF -- "$pattern" "$APP"; then
    report "Forbidden pattern in $APP: $pattern"
  fi
done

# 4. Only reviewed files may exist in the repository.
ALLOWED_FILES="index.html README.md AGENTS.md SECURITY.md .github/CODEOWNERS .github/workflows/integrity.yml .github/integrity/check.sh"
while read -r f; do
  case " $ALLOWED_FILES " in
    *" $f "*) ;;
    *) report "File outside the allowlist: $f" ;;
  esac
done < <(git ls-files)

if [ "$fail" -ne 0 ]; then
  echo "Integrity check FAILED. This change needs the owner's review."
  exit 1
fi
echo "Integrity check passed."
