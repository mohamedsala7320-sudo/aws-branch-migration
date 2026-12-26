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
