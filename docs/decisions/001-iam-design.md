# ADR 001: IAM roles instead of IAM groups

## Context
The AWS account uses the new project-based experience. A managed SCP
denies iam:CreateGroup, AttachGroupPolicy, AddUserToGroup and login
profiles. GuardDuty and Site-to-Site VPN are not supported.

## Decision
Stay on the Free plan; do not activate advanced features (irreversible).

- One IAM role per department, with least-privilege policies.
- Users assume their department role; MFA is required by the trust policy.
- Self-managed WireGuard on EC2 instead of Site-to-Site VPN.
- CloudTrail, EventBridge and SNS alerts instead of GuardDuty.

## Trade-offs
- No console login for IAM users; access is CLI only.
- The alerts cover selected events only and do not replace GuardDuty.
- We operate and patch the VPN instance ourselves.
- Billing access for the Finance role is blocked by the managed SCP.
