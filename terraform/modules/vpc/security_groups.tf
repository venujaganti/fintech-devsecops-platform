resource "aws_security_group" "application" {
  name        = "${var.name}-application"
  description = "Application workload security group"
  vpc_id      = aws_vpc.this.id

  egress {
    description = "Allow outbound connections; restrict further with workload policies and destination SG rules."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-application-sg" })
}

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
    description = "Allow database response traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = merge(var.tags, { Name = "${var.name}-database-sg" })
}
