resource "aws_db_parameter_group" "this" {
  name   = "${var.name}-postgres"
  family = "postgres16"

  parameter {
    name         = "rds.force_ssl"
    value        = "1"
    apply_method = "pending-reboot"
  }

  tags = var.tags
}
