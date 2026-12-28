output "workload_role_arn" {
  description = "IAM role ARN annotated on the Kubernetes workload service account."
  value       = aws_iam_role.workload.arn
}
