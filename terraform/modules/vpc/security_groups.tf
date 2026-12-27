resource "aws_security_group" "application" {
  name        = "${var.name}-application"
  description = "Application workload security group"
  vpc_id      = aws_vpc.this.id

  egress {
    description = "HTTPS outbound to external services"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "DNS over UDP to VPC resolver"
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "DNS over TCP to VPC resolver"
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = merge(var.tags, { Name = "${var.name}-application-sg" })
}

# The security groups are exported for attachment by the EKS and RDS modules.
# Checkov cannot resolve all cross-module attachment relationships in this reusable module.
#checkov:skip=CKV2_AWS_5: Security groups are intentionally exported for downstream EKS and RDS attachment.
resource "aws_security_group" "database" {
  name        = "${var.name}-database"
  description = "Database accepts traffic only from application security group"
  vpc_id      = aws_vpc.this.id

  ingress {
    description     = "Database access from application workloads"
    from_port       = var.database_port
    to_port         = var.database_port
    protocol        = "tcp"
    security_groups = [aws_security_group.application.id]
  }

  egress {
    description = "Allow database response traffic within VPC"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = merge(var.tags, { Name = "${var.name}-database-sg" })
}
