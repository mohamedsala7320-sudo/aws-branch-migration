output "hub_instance_id" {
  value = aws_instance.hub.id
}

output "branch_instance_id" {
  value = aws_instance.branch.id
}
