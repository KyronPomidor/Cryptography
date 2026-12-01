#!/usr/bin/env bash
# Shared settings and helper functions (used by the other scripts via "source")
set -euo pipefail
CA=./ca
USERS=./users
CNF=$CA/openssl.cnf

die() { echo "ERROR: $*" >&2; exit 1; }

# Regenerate the certificate revocation list (CRL)
gen_crl() { openssl ca -config "$CNF" -gencrl -out "$CA/crl/ca.crl" 2>/dev/null; }

# Configuration file needed by "openssl ca" (issue / revoke)
write_config() {
cat > "$CNF" <<'EOF'
[ ca ]
default_ca = CA_default
[ CA_default ]
dir               = ./ca
database          = $dir/index.txt
new_certs_dir     = $dir/newcerts
certificate       = $dir/certs/ca.crt
private_key       = $dir/private/ca.key
serial            = $dir/serial
crlnumber         = $dir/crlnumber
default_md        = sha256
default_days      = 365
default_crl_days  = 30
unique_subject    = no
policy            = policy_any
x509_extensions   = user_ext
[ policy_any ]
commonName = supplied
[ user_ext ]
basicConstraints = CA:FALSE
keyUsage = digitalSignature, nonRepudiation
[ req ]
distinguished_name = req_dn
[ req_dn ]
EOF
}
