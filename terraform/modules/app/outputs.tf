output "alb_dns" {
  value = aws_lb.this.dns_name
}

output "db_host" {
  value = aws_db_instance.this.address
}

output "db_secret_arn" {
  value = aws_db_instance.this.master_user_secret[0].secret_arn
}
