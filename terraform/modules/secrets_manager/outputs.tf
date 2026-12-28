output "secret_arns" {
  description = "Map of secret name suffix to Secrets Manager ARN."
  value       = { for key, secret in aws_secretsmanager_secret.this : key => secret.arn }
}
