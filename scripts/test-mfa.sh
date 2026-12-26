#!/usr/bin/env bash
set -euo pipefail
USER_NAME="omar.it"
TMP=$(mktemp -d)
KEY_ID="" SERIAL=""

cleanup() {
  echo "== cleanup"
  if [ -n "$SERIAL" ]; then
    aws iam deactivate-mfa-device --user-name "$USER_NAME" --serial-number "$SERIAL" 2>/dev/null || true
    aws iam delete-virtual-mfa-device --serial-number "$SERIAL" || echo "WARN: MFA device not deleted"
  fi
  if [ -n "$KEY_ID" ]; then
    aws iam delete-access-key --user-name "$USER_NAME" --access-key-id "$KEY_ID" || echo "WARN: key not deleted"
  fi
  rm -rf "$TMP"
}
trap cleanup EXIT

ROLE_ARN=$(aws iam get-role --role-name niletech-IT-Admins --query Role.Arn --output text)
CREDS=$(aws iam create-access-key --user-name "$USER_NAME" \
  --query 'AccessKey.[AccessKeyId,SecretAccessKey]' --output text)
read -r KEY_ID SECRET <<< "$CREDS"
sleep 15

as_user() {
  env -u AWS_PROFILE -u AWS_SESSION_TOKEN \
    AWS_ACCESS_KEY_ID="$KEY_ID" AWS_SECRET_ACCESS_KEY="$SECRET" aws "$@"
}
assume() {
  as_user sts assume-role --role-arn "$ROLE_ARN" --role-session-name mfa-test \
    --query AssumedRoleUser.Arn --output text "$@"
}

echo "== 0) who am I"
as_user sts get-caller-identity --query Arn --output text

echo "== 1) describe-vpcs without MFA (expect DENY)"
as_user ec2 describe-vpcs --region eu-north-1 && echo "FAIL: allowed" || echo "PASS: denied"

echo "== 2) assume IT-Admins without MFA (expect DENY)"
assume && echo "FAIL: allowed" || echo "PASS: denied"

SERIAL=$(aws iam create-virtual-mfa-device --virtual-mfa-device-name "$USER_NAME" \
  --bootstrap-method Base32StringSeed --outfile "$TMP/seed" \
  --query VirtualMFADevice.SerialNumber --output text)
SEED=$(cat "$TMP/seed")
aws iam enable-mfa-device --user-name "$USER_NAME" --serial-number "$SERIAL" \
  --authentication-code1 "$(oathtool --totp -b --now='30 seconds ago' "$SEED")" \
  --authentication-code2 "$(oathtool --totp -b "$SEED")"
echo "waiting 60s for a fresh code..."
sleep 60

echo "== 3) assume IT-Admins with MFA (expect ALLOW)"
assume --serial-number "$SERIAL" --token-code "$(oathtool --totp -b "$SEED")" \
  && echo "PASS: allowed" || echo "FAIL: denied"
