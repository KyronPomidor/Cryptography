#!/usr/bin/env bash
# Revoke the certificate of a user and update the CRL
# Usage: ./05_revoke.sh <user>
source "$(dirname "$0")/common.sh"
u=${1:?usage: $0 <user>}

[ -f "$USERS/$u.crt" ] || die "no certificate for $u"
openssl ca -config "$CNF" -revoke "$USERS/$u.crt" 2>/dev/null
gen_crl
echo "Revoked: $u (CRL updated: $CA/crl/ca.crl)"
