locals {
  name = "expense-tracker-${var.environment}"
}

module "network" {
  source             = "../../modules/network"
  name               = local.name
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  single_nat_gateway = var.single_nat_gateway
  environment        = var.environment
  region             = var.aws_region
}

module "compute" {
  source                     = "../../modules/compute"
  name                       = local.name
  vpc_id                     = module.network.vpc_id
  public_subnet_ids          = module.network.public_subnet_ids
  app_subnet_ids             = module.network.app_subnet_ids
  instance_type              = var.instance_type
  min_size                   = var.min_size
  max_size                   = var.max_size
  desired_capacity           = var.desired_capacity
  enable_deletion_protection = var.enable_deletion_protection
  environment                = var.environment
  region                     = var.aws_region
}