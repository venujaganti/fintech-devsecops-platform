output "workload_role_name" {
  description = "IAM role name for the Kubernetes workload."
  value       = aws_iam_role.workload.name
}
