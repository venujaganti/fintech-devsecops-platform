resource "aws_cloudwatch_log_group" "application" {
  name              = "/fintech/${var.name}/application"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "rds_postgresql" {
  count             = var.rds_identifier == null ? 0 : 1
  name              = "/aws/rds/instance/${var.rds_identifier}/postgresql"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "rds_upgrade" {
  count             = var.rds_identifier == null ? 0 : 1
  name              = "/aws/rds/instance/${var.rds_identifier}/upgrade"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn
  tags              = var.tags
}
