resource "aws_security_group" "alb" {
  #checkov:skip=CKV_AWS_260: Public port 80 is intentionally limited to an HTTP-to-HTTPS redirect; application traffic is served only over TLS.
  name        = "${var.name}-alb"
  description = "Public HTTPS ingress for the FinTech API load balancer"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from clients"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP for redirect to HTTPS"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Forward application traffic within VPC"
    from_port   = var.target_port
    to_port     = var.target_port
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.selected.cidr_block]
  }

  tags = var.tags
}

data "aws_vpc" "selected" {
  id = var.vpc_id
}
