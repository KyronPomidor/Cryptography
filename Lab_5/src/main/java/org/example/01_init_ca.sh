#!/usr/bin/env bash
# Create the Certification Authority: RSA 4096 key + self-signed certificate (3650 days)
# Usage: ./01_init_ca.sh
source "$(dirname "$0")/common.sh"

[ -f "$CA/private/ca.key" ] && die "CA already exists"
mkdir -p "$CA"/{certs,newcerts,crl,private} "$USERS"
: > "$CA/index.txt"; echo 1000 > "$CA/serial"; echo 1000 > "$CA/crlnumber"
write_config

openssl genrsa -out "$CA/private/ca.key" 4096 2>/dev/null
chmod 600 "$CA/private/ca.key"
openssl req -x509 -new -key "$CA/private/ca.key" -sha256 -days 3650 \
    -subj "/CN=My Root CA" \
    -addext "basicConstraints=critical,CA:TRUE" \
    -addext "keyUsage=critical,keyCertSign,cRLSign" \
    -out "$CA/certs/ca.crt"
gen_crl
echo "CA created: $CA/certs/ca.crt"
