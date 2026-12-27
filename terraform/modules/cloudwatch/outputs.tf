output "application_log_group_name" {
  value = aws_cloudwatch_log_group.application.name
}
output "dashboard_name" {
  value = aws_cloudwatch_dashboard.this.dashboard_name
}
output "dashboard_arn" {
  value = aws_cloudwatch_dashboard.this.dashboard_arn
}
