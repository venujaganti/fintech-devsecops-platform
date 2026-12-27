output "master_secret_arn" {
  description = "RDS-managed Secrets Manager ARN containing the generated master credential."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
  sensitive   = true
}
