variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = map(string)
}

variable "vpc_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "branch_cidr" {
  type    = string
  default = "192.168.0.0/16"
}

variable "db_multi_az" {
  type = bool
}
