resource "aws_route53_zone" "internal" {
  name = "niletech.internal"

  vpc {
    vpc_id = var.vpc_id
  }

  vpc {
    vpc_id = aws_vpc.branch.id
  }
}

resource "aws_route53_record" "portal" {
  zone_id = aws_route53_zone.internal.zone_id
  name    = "portal.niletech.internal"
  type    = "A"

  alias {
    name                   = var.alb_dns
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}
