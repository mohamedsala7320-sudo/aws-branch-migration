data "aws_caller_identity" "current" {}

locals {
  peers      = { hub = "branch", branch = "hub" }
  param_base = "arn:aws:ssm:${var.region}:${data.aws_caller_identity.current.account_id}:parameter/niletech/vpn"
}

resource "aws_iam_role" "vpn" {
  for_each = local.peers
  name     = "niletech-vpn-${each.key}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  for_each   = local.peers
  role       = aws_iam_role.vpn[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# The SSM managed policy allows GetParameter on *, so deny the peer's private key
resource "aws_iam_role_policy" "keys" {
  for_each = local.peers
  name     = "wireguard-keys"
  role     = aws_iam_role.vpn[each.key].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "ssm:GetParameter"
        Resource = [
          "${local.param_base}/${each.key}/private",
          "${local.param_base}/${each.value}/public",
        ]
      },
      {
        Effect   = "Deny"
        Action   = ["ssm:GetParameter", "ssm:GetParameters"]
        Resource = "${local.param_base}/${each.value}/private"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "vpn" {
  for_each = local.peers
  name     = "niletech-vpn-${each.key}"
  role     = aws_iam_role.vpn[each.key].name
}
