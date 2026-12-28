output "vpc_id" {
  value = aws_vpc.main.id
}

output "subnet_ids" {
  value = { for k, s in aws_subnet.this : k => s.id }
}

output "private_app_route_table_id" {
  value = aws_route_table.this["private-app"].id
}
