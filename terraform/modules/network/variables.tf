variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.10.0.0/16"
}

variable "subnets" {
  type = map(object({
    cidr = string
    az   = number
    tier = string
  }))
  default = {
    public-a       = { cidr = "10.10.0.0/24", az = 0, tier = "public" }
    public-b       = { cidr = "10.10.1.0/24", az = 1, tier = "public" }
    private-app-a  = { cidr = "10.10.10.0/24", az = 0, tier = "private-app" }
    private-app-b  = { cidr = "10.10.11.0/24", az = 1, tier = "private-app" }
    private-data-a = { cidr = "10.10.20.0/24", az = 0, tier = "private-data" }
    private-data-b = { cidr = "10.10.21.0/24", az = 1, tier = "private-data" }
  }
}
