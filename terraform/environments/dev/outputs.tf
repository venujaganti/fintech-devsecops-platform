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
