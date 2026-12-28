module "network" {
  source = "../modules/network"
  region = var.region
}

module "app" {
  source      = "../modules/app"
  vpc_id      = module.network.vpc_id
  subnet_ids  = module.network.subnet_ids
  db_multi_az = var.db_multi_az
  depends_on  = [module.network]
}
module "vpn" {
  source             = "../modules/vpn"
  region             = var.region
  vpc_id             = module.network.vpc_id
  hub_subnet_id      = module.network.subnet_ids["public-a"]
  app_route_table_id = module.network.private_app_route_table_id
  alb_dns            = module.app.alb_dns
  alb_zone_id        = module.app.alb_zone_id
  depends_on         = [module.network]
}
