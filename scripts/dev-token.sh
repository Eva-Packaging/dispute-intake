
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
    echo "Missing .env. Copy .env.example to .env first."
    exit 1
fi

set -a
source .env
set +a

ROLE="${1:-CUSTOMER}"

case "$ROLE" in
    CUSTOMER|OPS) ;;
    *)
        echo "Usage: bash scripts/dev-token.sh CUSTOMER|OPS"
        exit 1
        ;;
esac

: "${JWT_SECRET:?JWT_SECRET is required}"

base64url() {
    openssl base64 -A | tr '+/' '-_' | tr -d '='
}

NOW=$(date +%s)
EXP=$((NOW + 3600))

HEADER=$(printf '%s' '{"alg":"HS256","typ":"JWT"}' | base64url)

PAYLOAD=$(printf '{"sub":"dev-%s","role":"%s","iat":%s,"exp":%s}' \
    "$ROLE" "$ROLE" "$NOW" "$EXP" | base64url)

SIGNATURE=$(printf '%s' "$HEADER.$PAYLOAD" |
    openssl dgst -sha256 -hmac "$JWT_SECRET" -binary |
    base64url)

printf '%s\n' "$HEADER.$PAYLOAD.$SIGNATURE"
