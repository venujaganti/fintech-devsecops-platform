output "load_balancer_arn" { value = aws_lb.this.arn }
output "load_balancer_dns_name" { value = aws_lb.this.dns_name }
output "load_balancer_zone_id" { value = aws_lb.this.zone_id }
output "load_balancer_arn_suffix" { value = aws_lb.this.arn_suffix }
output "security_group_id" { value = aws_security_group.alb.id }
output "target_group_arn" { value = aws_lb_target_group.api.arn }
output "target_group_arn_suffix" { value = aws_lb_target_group.api.arn_suffix }

output "web_acl_arn" {
  description = "WAFv2 web ACL associated with the ALB."
  value       = aws_wafv2_web_acl.this.arn
}

output "access_log_bucket_name" {
  description = "Private S3 bucket storing ALB access logs."
  value       = aws_s3_bucket.access_logs.bucket
}

output "waf_log_group_name" {
  description = "CloudWatch log group receiving WAF logs."
  value       = aws_cloudwatch_log_group.waf.name
}
