output "repository_urls" {
  description = "Map of repository suffix to ECR repository URL."
  value       = { for key, repository in aws_ecr_repository.this : key => repository.repository_url }
}

output "repository_arns" {
  description = "Map of repository suffix to ECR repository ARN."
  value       = { for key, repository in aws_ecr_repository.this : key => repository.arn }
}

output "repository_names" {
  description = "Map of repository suffix to ECR repository name."
  value       = { for key, repository in aws_ecr_repository.this : key => repository.name }
}
