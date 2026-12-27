output "api_fqdn" {
  description = "DNS name routed to the application load balancer."
  value       = aws_route53_record.api.fqdn
}
