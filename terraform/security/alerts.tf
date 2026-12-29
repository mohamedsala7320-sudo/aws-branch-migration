variable "alert_email" {
  type        = string
  description = "Security alerts recipient (set via TF_VAR_alert_email)"
}

locals {
  # Regional events -> EventBridge
  event_rules = {
    sg-change = {
      source = "aws.ec2"
      events = ["AuthorizeSecurityGroupIngress", "RevokeSecurityGroupIngress"]
    }
    trail-tampering = {
      source = "aws.cloudtrail"
      events = ["StopLogging", "DeleteTrail", "UpdateTrail"]
    }
    bucket-policy-change = {
      source = "aws.s3"
      events = ["PutBucketPolicy", "DeleteBucketPolicy"]
    }
  }

  # IAM/root events come from us-east-1 -> CloudWatch Logs metric filters
  log_alarms = {
    iam-changes = "{ ($.eventSource = \"iam.amazonaws.com\") && (($.eventName = \"Create*\") || ($.eventName = \"Delete*\") || ($.eventName = \"Attach*\") || ($.eventName = \"Detach*\") || ($.eventName = \"Put*\") || ($.eventName = \"Update*\")) }"
    root-usage  = "{ $.userIdentity.type = \"Root\" && $.userIdentity.invokedBy NOT EXISTS && $.eventType != \"AwsServiceEvent\" }"
  }
}

resource "aws_sns_topic" "alerts" {
  name = "niletech-security-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_sns_topic_policy" "alerts" {
  arn = aws_sns_topic.alerts.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = ["events.amazonaws.com", "cloudwatch.amazonaws.com"] }
      Action    = "sns:Publish"
      Resource  = aws_sns_topic.alerts.arn
    }]
  })
}

resource "aws_cloudwatch_event_rule" "security" {
  for_each = local.event_rules
  name     = "niletech-${each.key}"
  event_pattern = jsonencode({
    source      = [each.value.source]
    detail-type = ["AWS API Call via CloudTrail"]
    detail      = { eventName = each.value.events }
  })
}

resource "aws_cloudwatch_event_target" "sns" {
  for_each = local.event_rules
  rule     = aws_cloudwatch_event_rule.security[each.key].name
  arn      = aws_sns_topic.alerts.arn

  input_transformer {
    input_paths = {
      event  = "$.detail.eventName"
      time   = "$.detail.eventTime"
      region = "$.detail.awsRegion"
      ip     = "$.detail.sourceIPAddress"
    }
    input_template = "\"NileTech security alert: <event> at <time> in <region> from IP <ip>\""
  }
}

resource "aws_cloudwatch_log_metric_filter" "security" {
  for_each       = local.log_alarms
  name           = "niletech-${each.key}"
  log_group_name = aws_cloudwatch_log_group.trail.name
  pattern        = each.value

  metric_transformation {
    name      = each.key
    namespace = "NileTech/Security"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "security" {
  for_each            = local.log_alarms
  alarm_name          = "niletech-${each.key}"
  namespace           = "NileTech/Security"
  metric_name         = each.key
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
}
