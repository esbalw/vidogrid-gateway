#!/bin/sh
set -eu
D=$(mktemp -d /tmp/cfsolve.XXXXXX)
trap 'rm -rf "$D"' EXIT HUP INT TERM
exec /usr/local/bin/challenge \
  --page https://vidogrid.ai/ "$D" \
  --solve --blank-page \
  --sitekey 0x4AAAAAAFP77FGFA7z9m71b \
  --fingerprint /opt/cfsolve/profiles/safari-26-ios.json
