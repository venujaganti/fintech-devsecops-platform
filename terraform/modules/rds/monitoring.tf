output "monitoring_enabled" {
  description = "Whether Enhanced Monitoring is enabled for this database."
  value       = var.monitoring_interval > 0
}
