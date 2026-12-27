output "load_balancer_arn" { value = aws_lb.this.arn }
output "load_balancer_dns_name" { value = aws_lb.this.dns_name }
output "load_balancer_zone_id" { value = aws_lb.this.zone_id }
output "load_balancer_arn_suffix" { value = aws_lb.this.arn_suffix }
output "security_group_id" { value = aws_security_group.alb.id }
output "target_group_arn" { value = aws_lb_target_group.api.arn }
output "target_group_arn_suffix" { value = aws_lb_target_group.api.arn_suffix }
