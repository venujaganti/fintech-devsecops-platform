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

  name                         = "${local.name_prefix}-storage"
  alias_name                   = "${local.name_prefix}/storage"
  description                  = "Encryption key for ${local.name_prefix} storage"
  deletion_window_in_days      = 30
  key_admin_role_arns          = var.kms_admin_role_arns
  key_user_role_arns           = var.kms_user_role_arns
  service_principal_arns       = ["logs.${var.aws_region}.amazonaws.com", "eks.amazonaws.com"]
  grant_service_principal_arns = ["eks.amazonaws.com"]
  tags                         = local.common_tags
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

resource "terraform_data" "validate_private_node_egress" {
  lifecycle {
    precondition {
      condition = var.enable_nat_gateway || (var.enable_vpc_endpoints && alltrue([
        for service in ["ecr.api", "ecr.dkr", "ec2", "sts", "logs"] : contains(var.interface_endpoint_services, service)
      ]))
      error_message = "Private EKS nodes require a NAT gateway or VPC endpoints for ECR API, ECR Docker, EC2, STS, CloudWatch Logs, and the S3 gateway endpoint."
    }
  }
}

module "eks" {
  source = "../../modules/eks"

  depends_on = [terraform_data.validate_private_node_egress]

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
  cluster_encryption_key_arn           = module.storage_kms.key_arn
  tags                                 = local.common_tags
}

module "rds" {
  count  = var.enable_rds ? 1 : 0
  source = "../../modules/rds"

  depends_on = [module.cloudwatch]

  name                       = "${local.name_prefix}-postgres"
  database_subnet_ids        = module.network.database_subnet_ids
  database_security_group_id = module.network.database_security_group_id
  database_name              = var.database_name
  master_username            = var.database_master_username
  instance_class             = var.database_instance_class
  allocated_storage          = var.database_allocated_storage
  max_allocated_storage      = var.database_max_allocated_storage
  engine_version             = var.database_engine_version
  kms_key_arn                = module.storage_kms.key_arn
  backup_retention_period    = var.database_backup_retention_days
  multi_az                   = var.database_multi_az
  deletion_protection        = true
  skip_final_snapshot        = false
  tags                       = local.common_tags
}

module "application_secrets" {
  source = "../../modules/secrets_manager"

  name                    = local.name_prefix
  kms_key_arn             = module.application_kms.key_arn
  recovery_window_in_days = 30
  secret_names            = var.application_secret_names
  tags                    = local.common_tags
}

module "workload_iam" {
  source = "../../modules/iam"

  name                 = local.name_prefix
  oidc_issuer_url      = module.eks.oidc_issuer_url
  oidc_provider_arn    = module.eks.oidc_provider_arn
  namespace            = var.workload_namespace
  service_account_name = var.workload_service_account_name
  secrets_manager_arns = concat(var.workload_secret_arns, values(module.application_secrets.secret_arns))
  kms_key_arns         = concat(var.workload_kms_key_arns, [module.application_kms.key_arn])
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


resource "terraform_data" "validate_public_ingress" {
  count = var.enable_public_ingress ? 1 : 0

  lifecycle {
    precondition {
      condition     = var.api_domain_name != null && var.route53_hosted_zone_id != null
      error_message = "Public ingress requires api_domain_name and route53_hosted_zone_id for ACM DNS validation."
    }
  }
}

module "acm" {
  count  = var.enable_public_ingress ? 1 : 0
  source = "../../modules/acm"

  depends_on = [terraform_data.validate_public_ingress]

  domain_name               = var.api_domain_name
  subject_alternative_names = var.api_subject_alternative_names
  hosted_zone_id            = var.route53_hosted_zone_id
  tags                      = local.common_tags
}

module "alb" {
  count  = var.enable_public_ingress ? 1 : 0
  source = "../../modules/alb"

  name                = "${local.name_prefix}-api"
  vpc_id              = module.network.vpc_id
  public_subnet_ids   = module.network.public_subnet_ids
  certificate_arn     = module.acm[0].certificate_arn
  target_port         = var.api_target_port
  health_check_path   = "/api/v1/health/live"
  waf_log_kms_key_arn = module.storage_kms.key_arn
  internal            = false
  tags                = local.common_tags
}

module "route53" {
  count  = var.enable_public_ingress ? 1 : 0
  source = "../../modules/route53"

  hosted_zone_id         = var.route53_hosted_zone_id
  record_name            = var.api_domain_name
  load_balancer_dns_name = module.alb[0].load_balancer_dns_name
  load_balancer_zone_id  = module.alb[0].load_balancer_zone_id
  evaluate_target_health = true
}

module "cloudwatch" {
  source = "../../modules/cloudwatch"

  name                    = local.name_prefix
  log_retention_days      = var.application_log_retention_days
  kms_key_arn             = module.storage_kms.key_arn
  rds_identifier          = var.enable_rds ? "${local.name_prefix}-postgres" : null
  alb_arn_suffix          = var.enable_public_ingress ? module.alb[0].load_balancer_arn_suffix : null
  target_group_arn_suffix = var.enable_public_ingress ? module.alb[0].target_group_arn_suffix : null
  alarm_actions           = var.cloudwatch_alarm_actions
  tags                    = local.common_tags
}

resource "aws_vpc_security_group_ingress_rule" "eks_to_rds" {
  count = var.enable_rds ? 1 : 0

  security_group_id            = module.network.database_security_group_id
  referenced_security_group_id = module.eks.cluster_security_group_id
  description                  = "PostgreSQL from EKS managed worker nodes"
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

resource "aws_vpc_security_group_ingress_rule" "alb_to_eks" {
  count = var.enable_public_ingress ? 1 : 0

  security_group_id            = module.eks.cluster_security_group_id
  referenced_security_group_id = module.alb[0].security_group_id
  description                  = "Application traffic from public ALB to EKS targets"
  ip_protocol                  = "tcp"
  from_port                    = var.api_target_port
  to_port                      = var.api_target_port
}

# Dedicated administrator/monitoring host. EKS worker nodes remain private and are accessed through SSM.
module "admin_ec2" {
  count  = var.enable_admin_ec2 ? 1 : 0
  source = "../../modules/ec2"

  name                    = local.name_prefix
  vpc_id                  = module.network.vpc_id
  subnet_id               = module.network.public_subnet_ids[0]
  instance_type           = var.admin_ec2_instance_type
  key_name                = "${local.name_prefix}-admin-key"
  private_key_path        = "${path.root}/${local.name_prefix}-admin.pem"
  admin_access_cidrs      = var.admin_access_cidrs
  tags                    = local.common_tags
}

resource "aws_cloudwatch_metric_alarm" "admin_ec2_cpu" {
  count               = var.enable_admin_ec2 ? 1 : 0
  alarm_name          = "${local.name_prefix}-admin-ec2-high-cpu"
  alarm_description   = "Administrator EC2 CPU utilization is above 80%."
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  dimensions = {
    InstanceId = module.admin_ec2[0].instance_id
  }
  alarm_actions = var.cloudwatch_alarm_actions
  tags          = local.common_tags
}

resource "aws_cloudwatch_metric_alarm" "admin_ec2_status" {
  count               = var.enable_admin_ec2 ? 1 : 0
  alarm_name          = "${local.name_prefix}-admin-ec2-status-check"
  alarm_description   = "Administrator EC2 instance failed a system or instance status check."
  namespace           = "AWS/EC2"
  metric_name         = "StatusCheckFailed"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  dimensions = {
    InstanceId = module.admin_ec2[0].instance_id
  }
  alarm_actions = var.cloudwatch_alarm_actions
  tags          = local.common_tags
}

# Permit the private administrator host to reach dashboard services on EKS nodes.
resource "aws_vpc_security_group_ingress_rule" "admin_to_prometheus" {
  count                        = var.enable_admin_ec2 ? 1 : 0
  security_group_id            = module.eks.cluster_security_group_id
  referenced_security_group_id = module.admin_ec2[0].security_group_id
  description                  = "Prometheus access from the restricted administrator host"
  ip_protocol                  = "tcp"
  from_port                    = 9090
  to_port                      = 9090
}

resource "aws_vpc_security_group_ingress_rule" "admin_to_grafana" {
  count                        = var.enable_admin_ec2 ? 1 : 0
  security_group_id            = module.eks.cluster_security_group_id
  referenced_security_group_id = module.admin_ec2[0].security_group_id
  description                  = "Grafana access from the restricted administrator host"
  ip_protocol                  = "tcp"
  from_port                    = 3000
  to_port                      = 3000
}
