resource "aws_db_subnet_group" "this" {
  name        = "${var.name}-subnets"
  subnet_ids  = var.database_subnet_ids
  description = "Private subnet group for ${var.name}"

  tags = var.tags
}
