module "application_kms" {
  source = "../../modules/kms"

  name                    = "${local.name_prefix}-application"
  alias_name              = "${local.name_prefix}/application"
  description             = "Encryption key for ${local.name_prefix} application data"
  deletion_window_in_days = 30
  key_admin_role_arns     = var.kms_admin_role_arns
  key_user_role_arns      = var.kms_user_role_arns
  tags                    = local.common_tags
}

module "storage_kms" {
  source = "../../modules/kms"

  name                    = "${local.name_prefix}-storage"
  alias_name              = "${local.name_prefix}/storage"
  description             = "Encryption key for ${local.name_prefix} storage"
  deletion_window_in_days = 30
  key_admin_role_arns     = var.kms_admin_role_arns
  key_user_role_arns      = var.kms_user_role_arns
  service_principal_arns  = ["logs.${var.aws_region}.amazonaws.com"]
  tags                    = local.common_tags
}

module "network" {
  source = "../../modules/vpc"

  name                        = local.name_prefix
  aws_region                  = var.aws_region
  vpc_cidr                    = var.vpc_cidr
  availability_zones          = var.availability_zones
  public_subnet_cidrs         = var.public_subnet_cidrs
  private_subnet_cidrs        = var.private_subnet_cidrs
  database_subnet_cidrs       = var.database_subnet_cidrs
  enable_nat_gateway          = var.enable_nat_gateway
  single_nat_gateway          = var.single_nat_gateway
  enable_vpc_endpoints        = var.enable_vpc_endpoints
  interface_endpoint_services = var.interface_endpoint_services
  database_port               = var.database_port
  flow_log_kms_key_arn        = module.storage_kms.key_arn
  tags                        = local.common_tags
}
