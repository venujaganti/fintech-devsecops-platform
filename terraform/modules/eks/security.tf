resource "aws_security_group" "cluster" {
  name        = "${var.name}-cluster"
  description = "Additional EKS cluster control plane security group"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from the VPC for private Kubernetes API access"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.selected.cidr_block]
  }

  egress {
    description = "Control plane communication within VPC"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [data.aws_vpc.selected.cidr_block]
  }

  tags = merge(var.tags, { Name = "${var.name}-cluster-sg" })
}

data "aws_vpc" "selected" {
  id = var.vpc_id
}
