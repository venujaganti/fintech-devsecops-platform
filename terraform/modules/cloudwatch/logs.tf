resource "aws_cloudwatch_log_group" "application" {
  name              = "/fintech/${var.name}/application"
  retention_in_days = var.log_retention_days

  tags = var.tags
}
