#!/usr/bin/env bash
# easyroam-connect: set up eduroam (DFN easyroam) in NetworkManager from the
# PKCS12 file you download yourself, without the official easyroam app.
#
#   1. https://www.easyroam.de -> log in with the university account
#      -> "Manuelle Optionen" -> "PKCS12" -> generate + download the .p12
#   2. easyroam-connect ~/Downloads/<name>.p12
#
# The certificate expires (check `easyroam-connect --status`); then download a
# new .p12 and run the script again, it replaces the old profile.
#
# Works on any Linux with openssl + nmcli. Based on the public scripts
# jahtz/easyroam-linux and the Uni Greifswald/HTW configure-eduroam-with-easyroam:
# EAP-TLS, identity = CN of the client cert, CA = the root shipped in the .p12.
set -euo pipefail

CON_NAME="eduroam"
SSID="eduroam"
CONF_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/easyroam"

die() { echo "easyroam-connect: $*" >&2; exit 1; }

usage() {
  cat <<EOF
usage: easyroam-connect <file.p12>   import the cert and create/replace the eduroam profile
       easyroam-connect --status     show cert identity and expiry date
       easyroam-connect --remove     delete profile and stored certs
EOF
}

case "${1:-}" in
  ""|-h|--help) usage; exit 0 ;;
  --status)
    [[ -f "$CONF_DIR/client_cert.pem" ]] || die "no cert imported yet"
    openssl x509 -noout -subject -enddate -in "$CONF_DIR/client_cert.pem"
    nmcli -f NAME,TYPE,DEVICE connection show | grep -E "^$CON_NAME " || echo "no NetworkManager profile '$CON_NAME'"
    exit 0 ;;
  --remove)
    nmcli connection delete id "$CON_NAME" 2>/dev/null || true
    rm -rf "$CONF_DIR"
    echo "removed profile '$CON_NAME' and $CONF_DIR"
    exit 0 ;;
esac

P12="$1"
[[ -f "$P12" ]] || die "file not found: $P12"
command -v openssl >/dev/null || die "openssl missing"
command -v nmcli   >/dev/null || die "nmcli (NetworkManager) missing"

# easyroam .p12 files use legacy RC2/3DES encryption with an empty password;
# OpenSSL 3 needs -legacy for that, OpenSSL 1.1 doesn't know the flag.
LEGACY=()
if openssl pkcs12 -legacy -in "$P12" -nokeys -passin pass: >/dev/null 2>&1; then
  LEGACY=(-legacy)
elif ! openssl pkcs12 -in "$P12" -nokeys -passin pass: >/dev/null 2>&1; then
  die "cannot read $P12 (not an easyroam PKCS12 file or corrupt)"
fi
p12() { openssl pkcs12 "${LEGACY[@]}" -in "$P12" -passin pass: "$@"; }

# Write into a temp dir first so a failed run never breaks a working setup.
umask 077
mkdir -p "$CONF_DIR"
chmod 700 "$CONF_DIR"
TMP=$(mktemp -d "$CONF_DIR/.import.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

p12 -nokeys -clcerts | openssl x509 -out "$TMP/client_cert.pem"
p12 -nokeys -cacerts -out "$TMP/root_ca.pem"
[[ -s "$TMP/root_ca.pem" ]] || die "no CA certificate in $P12"

# NetworkManager wants an encrypted key: re-encrypt with a random password
# that only lives in the root-owned NM profile.
KEY_PW=$(openssl rand -hex 24)
p12 -nocerts -nodes | openssl pkey -aes256 -passout "pass:$KEY_PW" -out "$TMP/client_key.pem"

IDENTITY=$(openssl x509 -noout -subject -nameopt multiline -in "$TMP/client_cert.pem" \
  | awk -F' = ' '/commonName/ {print $2; exit}')
[[ -n "$IDENTITY" ]] || die "could not read CN from the client certificate"

mv -f "$TMP"/client_cert.pem "$TMP"/root_ca.pem "$TMP"/client_key.pem "$CONF_DIR/"

# Replace any existing eduroam profile (also ones left by the easyroam app).
for old in "$CON_NAME" easyroam; do
  while nmcli -t -f NAME connection show | grep -qx "$old"; do
    nmcli connection delete id "$old" >/dev/null
  done
done

# Profile restricted to this user (the key lives in their home).
nmcli connection add type wifi con-name "$CON_NAME" ssid "$SSID" -- \
  connection.permissions "user:$USER" \
  wifi-sec.key-mgmt wpa-eap \
  802-1x.eap tls \
  802-1x.identity "$IDENTITY" \
  802-1x.ca-cert "$CONF_DIR/root_ca.pem" \
  802-1x.client-cert "$CONF_DIR/client_cert.pem" \
  802-1x.private-key "$CONF_DIR/client_key.pem" \
  802-1x.private-key-password "$KEY_PW" \
  802-1x.private-key-password-flags 0 >/dev/null

echo "profile '$CON_NAME' created for $IDENTITY"
openssl x509 -noout -enddate -in "$CONF_DIR/client_cert.pem" | sed 's/notAfter=/cert valid until: /'
echo "certs stored in $CONF_DIR - you can delete $P12 now"
