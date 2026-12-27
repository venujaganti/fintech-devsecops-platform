output "workload_role_arn" {
  description = "IAM role ARN annotated on the Kubernetes workload service account."
  value       = aws_iam_role.workload.arn
}

output "oidc_provider_arn" {
  description = "IAM OIDC provider ARN associated with the EKS cluster."
  value       = aws_iam_openid_connect_provider.eks.arn
}
