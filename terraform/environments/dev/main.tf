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

module "eks" {
  source = "../../modules/eks"

  name                                 = "${local.name_prefix}-eks"
  kubernetes_version                   = var.kubernetes_version
  vpc_id                               = module.network.vpc_id
  private_subnet_ids                   = module.network.private_subnet_ids
  cluster_endpoint_public_access       = var.cluster_endpoint_public_access
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  cluster_endpoint_private_access      = true
  cluster_admin_role_arn               = var.cluster_admin_role_arn
  node_instance_types                  = var.node_instance_types
  node_capacity_type                   = var.node_capacity_type
  node_desired_size                    = var.node_desired_size
  node_min_size                        = var.node_min_size
  node_max_size                        = var.node_max_size
  node_disk_size                       = var.node_disk_size
  cluster_log_retention_days           = var.cluster_log_retention_days
  tags                                 = local.common_tags
}

module "workload_iam" {
  source = "../../modules/iam"

  name                = local.name_prefix
  oidc_issuer_url     = module.eks.oidc_issuer_url
  oidc_provider_arn   = module.eks.oidc_provider_arn
  namespace           = var.workload_namespace
  service_account_name = var.workload_service_account_name
  secrets_manager_arns = var.workload_secret_arns
  kms_key_arns         = var.workload_kms_key_arns
  tags                 = local.common_tags
}

module "ecr" {
  source = "../../modules/ecr"

  project_name                   = local.name_prefix
  repository_names               = var.ecr_repository_names
  image_tag_mutability           = "IMMUTABLE"
  kms_key_arn                    = null
  tagged_image_retention_count   = var.ecr_tagged_image_retention_count
  untagged_image_expiration_days = var.ecr_untagged_image_expiration_days
  tags                           = local.common_tags
}
