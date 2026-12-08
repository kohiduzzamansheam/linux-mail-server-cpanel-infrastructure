
#!/usr/bin/env bash

# ==========================================================
# Mail Server DNS Record Verification
# Checks: A, MX, SPF, DKIM, DMARC
# Dependency: dig (dnsutils)
# ==========================================================

set -u

DOMAIN="${1:-}"
MAIL_HOST="${2:-}"
DKIM_SELECTOR="${3:-mail2026}"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0

if [[ -z "$DOMAIN" || -z "$MAIL_HOST" ]]; then
    echo "Usage: $0 <domain> <mail-hostname> [dkim-selector]"
    echo "Example: $0 example.com mail.example.com mail2026"
    exit 2
fi

if ! command -v dig >/dev/null 2>&1; then
    echo "[ERROR] dig is not installed."
    echo "Install it using: sudo apt install dnsutils"
    exit 2
fi

check_record() {
    local description="$1"
    local query="$2"
    local record_type="$3"

    echo
    echo "Checking ${description}..."

    local result
    result=$(dig +short "$query" "$record_type" 2>/dev/null)

    if [[ -n "$result" ]]; then
        echo -e "${GREEN}[PASS] ${description}${NC}"
        echo "$result"
        ((PASS+=1))
    else
        echo -e "${RED}[FAIL] ${description}: no record found${NC}"
        ((FAIL+=1))
    fi
}

echo "=================================================="
echo "           MAIL DNS CONFIGURATION CHECK"
echo "=================================================="
echo "Domain: $DOMAIN"
echo "Mail Host: $MAIL_HOST"
echo "DKIM Selector: $DKIM_SELECTOR"

# A record
check_record "Mail hostname A record" "$MAIL_HOST" A

# MX record
check_record "Domain MX record" "$DOMAIN" MX

# SPF record
echo
echo "Checking SPF record..."

SPF_RESULT=$(dig +short "$DOMAIN" TXT 2>/dev/null |
    grep -o '"v=spf1[^"]*"' || true)

if [[ -n "$SPF_RESULT" ]]; then
    echo -e "${GREEN}[PASS] SPF record found${NC}"
    echo "$SPF_RESULT"
    ((PASS+=1))
else
    echo -e "${RED}[FAIL] SPF record not found${NC}"
    ((FAIL+=1))
fi

# DKIM record
DKIM_HOST="${DKIM_SELECTOR}._domainkey.${DOMAIN}"

check_record "DKIM record" "$DKIM_HOST" TXT

# DMARC record
DMARC_HOST="_dmarc.${DOMAIN}"

check_record "DMARC record" "$DMARC_HOST" TXT

echo
echo "---------------- SUMMARY ----------------"
echo "Passed : $PASS"
echo "Failed : $FAIL"
echo "-----------------------------------------"

if (( FAIL > 0 )); then
    exit 1
fi

exit 0
