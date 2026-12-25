# TASK: NileTech Cloud Migration (4 Branches to AWS)

Assigned to: Mohamed Salah, Cloud DevOps Engineer
Priority: High
Region: eu-north-1

## 1. Background
NileTech has 4 branches: Cairo (HQ), Alexandria, Mansoura, Assiut.
Each runs local servers: internal portal, database and file shares.
Problems: no central backup, shared passwords, no auditing, single points of failure.
Migrate to AWS with a secure, highly available, auditable design.

## 2. Requirements
### Network
- VPC 10.10.0.0/16 across 2 AZs
- Subnets per AZ: public, private-app, private-data
- Branch CIDRs: 192.168.1.0/24 to 192.168.4.0/24
- Site-to-Site VPN. One branch is simulated (separate VPC + strongSwan EC2);
  the other 3 are documented as a repeatable config
- Portal reachable ONLY from branches (internal ALB + private DNS)
- VPC Flow Logs

### Compute and Data
- Internal ALB + Auto Scaling Group (min 2, Multi-AZ)
- RDS MySQL, private, encrypted, Multi-AZ
- S3 department file shares: encrypted, versioned, no public access

### Identity and Access
| Group      | Access                                      |
|------------|---------------------------------------------|
| IT-Admins  | Manage infrastructure, MFA required         |
| Developers | Deploy the app, no IAM or billing changes   |
| HR         | HR folder only                              |
| Finance    | Finance folder + billing read-only          |
| Auditors   | Read-only, cannot delete or disable logs    |

- Least privilege, MFA, password policy, permission boundary
- EC2 uses IAM roles only (no access keys)
- No SSH: use SSM Session Manager
- Users added/removed from one Terraform variable

### Security and Operations
- Security Groups chained: ALB -> App -> DB
- Secrets Manager for DB credentials, KMS encryption
- CloudTrail, GuardDuty, AWS Config rules
- CloudWatch dashboard + alarms with SNS email
- AWS Backup with a tested restore
- Budget alert before building anything

### Delivery
- Terraform modules, S3 remote state with locking
- GitHub Actions with OIDC: fmt, validate, security scan, plan
- GitHub repo: README, architecture diagram, ADRs, screenshots
- No secrets in Git

## 3. Phases and Screenshots
| # | Phase | Screenshots |
|---|-------|-------------|
| 0 | Account prep, budget, repo | 01-budget, 02-mfa, 03-repo |
| 1 | Design and diagram | 04-architecture |
| 2 | Network | 05-vpc-resource-map, 06-route-tables, 07-flow-logs |
| 3 | IAM | 08-groups, 09-users, 10-policy, 11-mfa-deny-test |
| 4 | App and data | 12-asg, 13-alb-healthy, 14-rds-multiaz, 15-ssm-session |
| 5 | Branch VPN | 16-tunnel-up, 17-portal-from-branch |
| 6 | Security and monitoring | 18-cloudtrail, 19-guardduty, 20-config-rules, 21-dashboard, 22-alarm-email |
| 7 | CI pipeline | 23-actions-success |
| 8 | Failure tests | 24-instance-replaced, 25-db-failover, 26-restore-ok |
| 9 | Docs and teardown | 27-readme, 28-destroy |

## 4. Acceptance Criteria
- [ ] Branch host opens the portal; the internet cannot
- [ ] HR user is denied access to the Finance folder
- [ ] Auditor cannot modify anything
- [ ] Terminating an instance causes no lasting outage
- [ ] DB failover and restore are tested
- [ ] `terraform destroy` leaves nothing billable

## 5. Constraints
- Destroy paid resources (NAT, VPN, ALB, RDS, EC2) after each session
- Do NOT create an AWS Organization. Document multi-account as a future design
