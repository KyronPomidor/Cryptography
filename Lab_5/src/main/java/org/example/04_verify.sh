#!/usr/bin/env bash
# Verify the certificate of the user (CA + CRL), then verify the signature of the file
# Usage: ./04_verify.sh <user> <file> [signature]      (default signature: <file>.sig)
source "$(dirname "$0")/common.sh"
u=${1:?usage: $0 <user> <file> [signature]}; f=${2:?usage: $0 <user> <file> [signature]}
sig=${3:-$f.sig}

[ -f "$f" ] && [ -f "$sig" ] || die "file or signature not found"
gen_crl
# 1. certificate: signed by our CA, not expired, not revoked
if ! openssl verify -crl_check -CAfile "$CA/certs/ca.crt" -CRLfile "$CA/crl/ca.crl" \
     "$USERS/$u.crt" >/dev/null 2>&1; then
  echo "INVALID: certificate of $u is revoked, expired or not issued by our CA"; exit 1
fi
# 2. signature: public key taken from the certificate
openssl x509 -in "$USERS/$u.crt" -pubkey -noout > "$USERS/$u.pub"
if openssl dgst -sha256 -verify "$USERS/$u.pub" -signature "$sig" "$f" >/dev/null 2>&1; then
  echo "VALID: signature of $u is correct"
else
  echo "INVALID: signature does not match the file"; exit 1
fi
