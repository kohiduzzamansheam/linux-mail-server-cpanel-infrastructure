
#!/usr/bin/env bash

# ==========================================================
# Mail Server TLS Certificate Checker
# Dependency: openssl
# ==========================================================

set -u

HOST="${1:-}"
PORT="${2:-993}"
PROTOCOL="${3:-auto}"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [[ -z "$HOST" ]]; then
    echo "Usage: $0 <hostname> [port] [smtp|imap|auto]"
    echo
    echo "Examples:"
    echo "$0 mail.example.com 993"
    echo "$0 mail.example.com 587 smtp"
    echo "$0 mail.example.com 465"
    exit 2
fi

if [[ ! "$PORT" =~ ^[0-9]+$ ]] ||
   (( PORT < 1 || PORT > 65535 )); then
    echo "[ERROR] Invalid port: $PORT"
    exit 2
fi

if ! command -v openssl >/dev/null 2>&1; then
    echo "[ERROR] OpenSSL is not installed."
    exit 2
fi

# Automatically determine the TLS connection method
if [[ "$PROTOCOL" == "auto" ]]; then
    case "$PORT" in
        25|587)
            PROTOCOL="smtp"
            ;;
        143)
            PROTOCOL="imap"
            ;;
        *)
            PROTOCOL="implicit"
            ;;
    esac
fi

case "$PROTOCOL" in
    smtp)
        TLS_ARGS=(-starttls smtp)
        ;;
    imap)
        TLS_ARGS=(-starttls imap)
        ;;
    implicit)
        TLS_ARGS=()
        ;;
    *)
        echo "[ERROR] Unsupported protocol: $PROTOCOL"
        echo "Use smtp, imap, or auto."
        exit 2
        ;;
esac

echo "=================================================="
echo "        MAIL SERVER TLS CERTIFICATE CHECK"
echo "=================================================="
echo "Hostname : $HOST"
echo "Port     : $PORT"
echo "Protocol : $PROTOCOL"
echo

# Retrieve certificate details
CERT_OUTPUT=$(
    timeout 15 openssl s_client \
        -connect "${HOST}:${PORT}" \
        -servername "$HOST" \
        "${TLS_ARGS[@]}" \
        -verify_hostname "$HOST" \
        -verify_return_error \
        </dev/null 2>&1
)

CERT_PEM=$(
    printf '%s\n' "$CERT_OUTPUT" |
    sed -n '/-----BEGIN CERTIFICATE-----/,/-----END CERTIFICATE-----/p'
)

if [[ -z "$CERT_PEM" ]]; then
    echo -e "${RED}[FAIL] Could not retrieve TLS certificate.${NC}"
    echo
    echo "$CERT_OUTPUT" | tail -n 10
    exit 1
fi

CERT_FILE=$(mktemp)
trap 'rm -f "$CERT_FILE"' EXIT

printf '%s\n' "$CERT_PEM" > "$CERT_FILE"

echo "Certificate details:"
echo "--------------------"

openssl x509 -in "$CERT_FILE" -noout \
    -subject -issuer -dates

echo
echo "Hostname:"
openssl x509 -in "$CERT_FILE" -noout \
    -checkhost "$HOST"

echo
echo "Remaining validity:"

EXPIRY_DATE=$(openssl x509 -in "$CERT_FILE" \
    -noout -enddate | cut -d= -f2)

EXPIRY_EPOCH=$(date -d "$EXPIRY_DATE" +%s 2>/dev/null || true)

if [[ -z "$EXPIRY_EPOCH" ]]; then
    echo -e "${YELLOW}[WARNING] Unable to calculate expiration.${NC}"
else
    NOW_EPOCH=$(date +%s)
    REMAINING_SECONDS=$((EXPIRY_EPOCH - NOW_EPOCH))
    REMAINING_DAYS=$((REMAINING_SECONDS / 86400))

    if (( REMAINING_SECONDS < 0 )); then
        echo -e "${RED}[EXPIRED] Certificate has expired.${NC}"
    elif (( REMAINING_DAYS <= 30 )); then
        echo -e "${YELLOW}[WARNING] Expires in ${REMAINING_DAYS} days.${NC}"
    else
        echo -e "${GREEN}[VALIDITY] ${REMAINING_DAYS} days remaining.${NC}"
    fi
fi

echo
echo "TLS verification:"

if printf '%s\n' "$CERT_OUTPUT" |
    grep -q "Verification: OK"; then
    echo -e "${GREEN}[PASS] Certificate chain verified.${NC}"
elif printf '%s\n' "$CERT_OUTPUT" |
    grep -q "Verify return code: 0"; then
    echo -e "${GREEN}[PASS] Certificate chain verified.${NC}"
else
    echo -e "${RED}[FAIL] Certificate verification failed or was incomplete.${NC}"
    printf '%s\n' "$CERT_OUTPUT" |
        grep -E 'verify error|Verify return code|Verification error' |
        tail -n 5
    exit 1
fi

if (( REMAINING_SECONDS < 0 )); then
    exit 1
fi

echo
echo "TLS certificate check completed."
