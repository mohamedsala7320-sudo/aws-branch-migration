data "aws_caller_identity" "current" {}

locals {
  departments = toset(["IT-Admins", "Developers", "HR", "Finance", "Auditors"])
  shares      = "arn:aws:s3:::niletech-shares-${data.aws_caller_identity.current.account_id}"
  aws_arn     = "arn:aws:iam::aws:policy"
}

resource "aws_iam_account_password_policy" "this" {
  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  max_password_age               = 90
  password_reuse_prevention      = 5
}

resource "aws_iam_user" "this" {
  for_each             = var.users
  name                 = each.key
  permissions_boundary = aws_iam_policy.boundary.arn
  force_destroy        = true
  tags                 = { Department = each.value }
}

resource "aws_iam_user_policy_attachment" "mfa" {
  for_each   = var.users
  user       = aws_iam_user.this[each.key].name
  policy_arn = aws_iam_policy.require_mfa.arn
}

resource "aws_iam_role" "this" {
  for_each             = local.departments
  name                 = "niletech-${each.key}"
  permissions_boundary = aws_iam_policy.boundary.arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        AWS = [for u, d in var.users : aws_iam_user.this[u].arn if d == each.key]
      }
      Action    = "sts:AssumeRole"
      Condition = { Bool = { "aws:MultiFactorAuthPresent" = "true" } }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = {
    it       = { department = "IT-Admins", arn = "${local.aws_arn}/PowerUserAccess" }
    it_iam   = { department = "IT-Admins", arn = "${local.aws_arn}/IAMReadOnlyAccess" }
    billing  = { department = "Finance", arn = "${local.aws_arn}/AWSBillingReadOnlyAccess" }
    security = { department = "Auditors", arn = "${local.aws_arn}/SecurityAudit" }
    view     = { department = "Auditors", arn = "${local.aws_arn}/job-function/ViewOnlyAccess" }
  }
  role       = aws_iam_role.this[each.value.department].name
  policy_arn = each.value.arn
}

resource "aws_iam_role_policy_attachment" "developers" {
  role       = aws_iam_role.this["Developers"].name
  policy_arn = aws_iam_policy.developers.arn
}

resource "aws_iam_role_policy_attachment" "share" {
  for_each   = aws_iam_policy.share
  role       = aws_iam_role.this[each.key].name
  policy_arn = each.value.arn
}
