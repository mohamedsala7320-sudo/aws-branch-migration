resource "aws_iam_policy" "boundary" {
  name = "niletech-user-boundary"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "*", Resource = "*" },
      {
        Sid    = "DenyIdentityBillingAndLogTampering"
        Effect = "Deny"
        Action = [
          "iam:CreateUser", "iam:DeleteUser", "iam:CreateRole", "iam:DeleteRole",
          "iam:CreateGroup", "iam:DeleteGroup", "iam:AddUserToGroup", "iam:RemoveUserFromGroup",
          "iam:Attach*", "iam:Detach*", "iam:Put*", "iam:CreatePolicy*", "iam:DeletePolicy*",
          "iam:SetDefaultPolicyVersion", "iam:UpdateAssumeRolePolicy", "iam:CreateAccessKey",
          "iam:DeleteUserPermissionsBoundary", "iam:DeleteRolePermissionsBoundary",
          "organizations:*", "account:*", "aws-portal:Modify*", "billing:Put*",
          "billing:Update*", "payments:Create*", "payments:Delete*", "payments:Update*",
          "budgets:Modify*", "cloudtrail:StopLogging", "cloudtrail:DeleteTrail",
          "cloudtrail:UpdateTrail"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_policy" "require_mfa" {
  name = "niletech-require-mfa"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ListForMfaSetup"
        Effect   = "Allow"
        Action   = ["iam:ListUsers", "iam:ListVirtualMFADevices", "iam:GetAccountPasswordPolicy"]
        Resource = "*"
      },
      {
        Sid    = "ManageOwnCredentials"
        Effect = "Allow"
        Action = [
          "iam:ChangePassword", "iam:GetUser", "iam:ListMFADevices", "iam:GetMFADevice",
          "iam:EnableMFADevice", "iam:ResyncMFADevice", "iam:DeactivateMFADevice"
        ]
        Resource = "arn:aws:iam::*:user/$${aws:username}"
      },
      {
        Sid      = "CreateVirtualMfa"
        Effect   = "Allow"
        Action   = "iam:CreateVirtualMFADevice"
        Resource = "arn:aws:iam::*:mfa/*"
      },
      {
        Sid    = "DenyAllWithoutMfa"
        Effect = "Deny"
        NotAction = [
          "iam:ChangePassword", "iam:GetUser", "iam:ListUsers", "iam:ListMFADevices",
          "iam:ListVirtualMFADevices", "iam:GetMFADevice", "iam:CreateVirtualMFADevice",
          "iam:EnableMFADevice", "iam:ResyncMFADevice", "iam:GetAccountPasswordPolicy",
          "sts:GetSessionToken", "sts:AssumeRole"
        ]
        Resource  = "*"
        Condition = { BoolIfExists = { "aws:MultiFactorAuthPresent" = "false" } }
      }
    ]
  })
}

resource "aws_iam_policy" "developers" {
  name = "niletech-developers-deploy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:Describe*", "autoscaling:Describe*", "elasticloadbalancing:Describe*",
          "cloudwatch:Get*", "cloudwatch:List*", "logs:Describe*", "logs:Get*",
          "logs:FilterLogEvents"
        ]
        Resource = "*"
      },
      {
        Effect    = "Allow"
        Action    = "autoscaling:StartInstanceRefresh"
        Resource  = "*"
        Condition = { StringEquals = { "aws:ResourceTag/Project" = "NileTech" } }
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject"]
        Resource = "arn:aws:s3:::niletech-artifacts-${data.aws_caller_identity.current.account_id}/*"
      }
    ]
  })
}

resource "aws_iam_policy" "share" {
  for_each = { HR = "hr", Finance = "finance" }
  name     = "niletech-${each.value}-share"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:ListAllMyBuckets", "s3:GetBucketLocation"]
        Resource = "*"
      },
      {
        Effect    = "Allow"
        Action    = "s3:ListBucket"
        Resource  = local.shares
        Condition = { StringLike = { "s3:prefix" = ["", "${each.value}/*"] } }
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = "${local.shares}/${each.value}/*"
      }
    ]
  })
}
