#!/usr/bin/env bash
# Fail-closed check that a keystore or a signed APK carries exactly the expected signing certificate.
#   verify-cert.sh keystore <file>   (needs KEYSTORE_PASSWORD and KEY_ALIAS in the environment)
#   verify-cert.sh apk <file>
# EXPECTED_CERT_SHA256 comes from the GitHub environment variable of the same name.
# Fingerprints are compared after removing colons and spaces and lower-casing.
set -euo pipefail

mode="${1:-}"; file="${2:-}"
fail() { echo "::error::$*"; exit 1; }
norm() { printf '%s' "$1" | tr -d ' :\t\r\n' | tr 'A-F' 'a-f'; }

expected="$(norm "${EXPECTED_CERT_SHA256:-}")"
[[ "$expected" =~ ^[0-9a-f]{64}$ ]] || fail "EXPECTED_CERT_SHA256 is missing or is not a SHA-256 fingerprint. Set it as a variable on this workflow's environment."
[[ -s "$file" ]] || fail "$mode file '$file' is missing or empty."

case "$mode" in
  keystore)
    [[ -n "${KEYSTORE_PASSWORD:-}" && -n "${KEY_ALIAS:-}" ]] || fail "KEYSTORE_PASSWORD or KEY_ALIAS is missing."
    out="$(keytool -list -v -storetype PKCS12 -keystore "$file" -storepass:env KEYSTORE_PASSWORD -alias "$KEY_ALIAS" 2>&1)" \
      || fail "keytool could not open the keystore or find alias '$KEY_ALIAS'."
    actual="$(norm "$(printf '%s\n' "$out" | sed -n 's/^[[:space:]]*SHA256:[[:space:]]*//p' | head -1)")"
    ;;
  apk)
    [[ -n "${ANDROID_HOME:-}" ]] || fail "ANDROID_HOME is not set; apksigner is unavailable."
    bt="$(ls -d "$ANDROID_HOME"/build-tools/* 2>/dev/null | sort -V | tail -1)"
    [[ -x "$bt/apksigner" ]] || fail "apksigner not found under $ANDROID_HOME/build-tools."
    out="$("$bt/apksigner" verify --verbose --print-certs "$file" 2>&1)" || { printf '%s\n' "$out"; fail "apksigner rejected the APK signature."; }
    printf '%s\n' "$out" | grep -q '^Verified using v2 scheme (APK Signature Scheme v2): true$' || fail "APK is not signed with APK Signature Scheme v2."
    signers="$(printf '%s\n' "$out" | grep -c '^Signer #[0-9]* certificate SHA-256 digest:' || true)"
    [[ "$signers" == 1 ]] || fail "Expected exactly one signer, found $signers."
    actual="$(norm "$(printf '%s\n' "$out" | sed -n 's/^Signer #1 certificate SHA-256 digest:[[:space:]]*//p')")"
    ;;
  *) fail "usage: verify-cert.sh keystore|apk <file>" ;;
esac

[[ "$actual" =~ ^[0-9a-f]{64}$ ]] || fail "Could not read a SHA-256 fingerprint from the $mode."
[[ "$actual" == "$expected" ]] || fail "Signing certificate mismatch for the $mode: got $actual, expected $expected."
echo "Signing certificate OK ($mode): $actual"
