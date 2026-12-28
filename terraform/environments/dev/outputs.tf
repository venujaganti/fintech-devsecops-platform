output "vpc_id" {
  description = "Development VPC ID."
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private application subnet IDs."
  value       = module.network.private_subnet_ids
}

output "database_subnet_ids" {
  description = "Isolated database subnet IDs."
  value       = module.network.database_subnet_ids
}

output "application_security_group_id" {
  description = "Application workload security group ID."
  value       = module.network.application_security_group_id
}

output "database_security_group_id" {
  description = "Database security group ID."
  value       = module.network.database_security_group_id
}

output "application_kms_key_arn" {
  description = "Application KMS key ARN."
  value       = module.application_kms.key_arn
}

output "storage_kms_key_arn" {
  description = "Storage KMS key ARN."
  value       = module.storage_kms.key_arn
}

output "eks_cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Private Kubernetes API endpoint."
  value       = module.eks.cluster_endpoint
}

output "eks_node_group_name" {
  description = "EKS managed node group name."
  value       = module.eks.node_group_name
}

output "eks_node_role_arn" {
  description = "EKS worker node IAM role ARN."
  value       = module.eks.node_role_arn
}

output "eks_oidc_provider_arn" {
  description = "EKS OIDC provider ARN for IRSA."
  value       = module.eks.oidc_provider_arn
}

output "workload_irsa_role_arn" {
  description = "Application workload IAM role ARN."
  value       = module.workload_iam.workload_role_arn
}

output "ecr_repository_urls" {
  description = "ECR repository URLs keyed by repository suffix."
  value       = module.ecr.repository_urls
}

output "ecr_repository_arns" {
  description = "ECR repository ARNs keyed by repository suffix."
  value       = module.ecr.repository_arns
}

output "rds_endpoint" {
  description = "Private RDS PostgreSQL endpoint; null when RDS is disabled."
  value       = var.enable_rds ? module.rds[0].endpoint : null
}

output "rds_database_name" {
  description = "RDS database name; null when RDS is disabled."
  value       = var.enable_rds ? module.rds[0].database_name : null
}

output "rds_master_secret_arn" {
  description = "RDS-managed master credential secret ARN. Keep this restricted to administrators."
  value       = var.enable_rds ? module.rds[0].master_secret_arn : null
  sensitive   = true
}

output "application_secret_arns" {
  description = "Application secret container ARNs. Values must be populated out-of-band."
  value       = module.application_secrets.secret_arns
}

output "api_load_balancer_dns_name" {
  description = "Public ALB DNS name; null when public ingress is disabled."
  value       = var.enable_public_ingress ? module.alb[0].load_balancer_dns_name : null
}

output "api_fqdn" {
  description = "API Route 53 hostname; null when public ingress is disabled."
  value       = var.enable_public_ingress ? module.route53[0].api_fqdn : null
}

output "cloudwatch_dashboard_name" {
  description = "CloudWatch operations dashboard."
  value       = module.cloudwatch.dashboard_name
}

output "application_log_group_name" {
  description = "CloudWatch application log group."
  value       = module.cloudwatch.application_log_group_name
}

output "api_waf_acl_arn" {
  description = "WAFv2 ACL ARN; null when public ingress is disabled."
  value       = var.enable_public_ingress ? module.alb[0].web_acl_arn : null
}

output "alb_access_log_bucket_name" {
  description = "ALB access log bucket name; null when public ingress is disabled."
  value       = var.enable_public_ingress ? module.alb[0].access_log_bucket_name : null
}

output "waf_log_group_name" {
  description = "WAF CloudWatch log group; null when public ingress is disabled."
  value       = var.enable_public_ingress ? module.alb[0].waf_log_group_name : null
}

output "admin_ec2_instance_id" {
  description = "Administrator EC2 instance ID; null when disabled."
  value       = var.enable_admin_ec2 ? module.admin_ec2[0].instance_id : null
}
output "admin_ec2_public_ip" {
  description = "Administrator EC2 public IPv4 address; null when disabled."
  value       = var.enable_admin_ec2 ? module.admin_ec2[0].public_ip : null
}
output "admin_ec2_private_ip" {
  description = "Administrator EC2 private IPv4 address; null when disabled."
  value       = var.enable_admin_ec2 ? module.admin_ec2[0].private_ip : null
}
output "admin_ec2_key_name" {
  description = "Generated EC2 key pair name."
  value       = var.enable_admin_ec2 ? module.admin_ec2[0].key_name : null
}
output "admin_ec2_private_key_path" {
  description = "Local path to the generated PEM file. Never commit this file."
  value       = var.enable_admin_ec2 ? module.admin_ec2[0].private_key_path : null
}
