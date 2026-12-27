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
