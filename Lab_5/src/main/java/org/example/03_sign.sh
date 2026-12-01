#!/usr/bin/env bash
# Sign a file with the private key of the user (SHA-256 + RSA)
# Usage: ./03_sign.sh <user> <file>      creates <file>.sig
source "$(dirname "$0")/common.sh"
u=${1:?usage: $0 <user> <file>}; f=${2:?usage: $0 <user> <file>}

[ -f "$USERS/$u.key" ] || die "no private key for $u"
[ -f "$f" ] || die "file $f not found"
openssl dgst -sha256 -sign "$USERS/$u.key" -out "$f.sig" "$f"
echo "Signature: $f.sig"
