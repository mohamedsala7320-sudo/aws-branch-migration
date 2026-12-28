variable "region" { type = string }
variable "vpc_id" { type = string }
variable "hub_subnet_id" { type = string }
variable "app_route_table_id" { type = string }
variable "alb_dns" { type = string }
variable "alb_zone_id" { type = string }

variable "cloud_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "branch_cidr" {
  type    = string
  default = "192.168.1.0/24"
}

variable "branch_ip" {
  type    = string
  default = "192.168.1.10"
}
