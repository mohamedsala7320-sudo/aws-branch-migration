output "vpc_id" {
  value = module.network.vpc_id
}

output "subnet_ids" {
  value = module.network.subnet_ids
}

output "alb_dns" {
  value = module.app.alb_dns
}

output "db_host" {
  value = module.app.db_host
}

output "db_secret_arn" {
  value     = module.app.db_secret_arn
  sensitive = true
}
output "hub_instance_id" {
  value = module.vpn.hub_instance_id
}

output "branch_instance_id" {
  value = module.vpn.branch_instance_id
}
