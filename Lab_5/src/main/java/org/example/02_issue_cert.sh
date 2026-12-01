#!/usr/bin/env bash
# Issue a key (RSA 2048) and a certificate (365 days) for a user
# Usage: ./02_issue_cert.sh <user>
source "$(dirname "$0")/common.sh"
u=${1:?usage: $0 <user>}

[ -f "$CA/private/ca.key" ] || die "CA not found, run ./01_init_ca.sh first"
[ -f "$USERS/$u.crt" ] && die "user $u already has a certificate"

openssl genrsa -out "$USERS/$u.key" 2048 2>/dev/null
chmod 600 "$USERS/$u.key"
openssl req -new -key "$USERS/$u.key" -subj "/CN=$u" -out "$USERS/$u.csr"
openssl ca -config "$CNF" -batch -notext -days 365 \
    -in "$USERS/$u.csr" -out "$USERS/$u.crt" 2>/dev/null
echo "Issued: $USERS/$u.crt (valid 365 days)"
