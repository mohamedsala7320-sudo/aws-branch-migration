#!/usr/bin/env bash
set -euo pipefail
REGION=eu-north-1

put() {
  aws ssm put-parameter --region "$REGION" --name "$1" --type "$2" --value "$3" --overwrite >/dev/null
}

for side in hub branch; do
  private=$(wg genkey)
  public=$(echo "$private" | wg pubkey)
  put "/niletech/vpn/$side/private" SecureString "$private"
  put "/niletech/vpn/$side/public" String "$public"
done

aws ssm describe-parameters --region "$REGION" \
  --query "Parameters[?starts_with(Name, '/niletech/vpn/')].[Name,Type]" --output table
