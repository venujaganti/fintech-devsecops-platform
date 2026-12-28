data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "tls_private_key" "admin" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "admin" {
  key_name   = var.key_name
  public_key = tls_private_key.admin.public_key_openssh
  tags       = var.tags
}

resource "local_sensitive_file" "admin_private_key" {
  content         = tls_private_key.admin.private_key_pem
  filename        = var.private_key_path
  file_permission = "0600"
}

resource "aws_security_group" "admin" {
  name        = "${var.name}-admin-sg"
  description = "Restricted administration and monitoring access"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow outbound updates, SSM and CloudWatch"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name}-admin-sg" })
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each          = toset(var.admin_access_cidrs)
  security_group_id = aws_security_group.admin.id
  description       = "SSH from explicitly trusted administrator CIDR"
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "prometheus" {
  for_each          = toset(var.monitoring_access_cidrs)
  security_group_id = aws_security_group.admin.id
  description       = "Prometheus UI from trusted monitoring CIDR"
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = 9090
  to_port           = 9090
}

resource "aws_vpc_security_group_ingress_rule" "grafana" {
  for_each          = toset(var.monitoring_access_cidrs)
  security_group_id = aws_security_group.admin.id
  description       = "Grafana UI from trusted monitoring CIDR"
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = 3000
  to_port           = 3000
}

resource "aws_iam_role" "instance" {
  name = "${var.name}-admin-ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = aws_iam_role.instance.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "this" {
  name = "${var.name}-admin-ec2-profile"
  role = aws_iam_role.instance.name
  tags = var.tags
}

resource "aws_instance" "admin" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.admin.id]
  key_name                    = aws_key_pair.admin.key_name
  iam_instance_profile        = aws_iam_instance_profile.this.name
  associate_public_ip_address = true
  monitoring                  = false

  user_data = <<-USERDATA
    #!/bin/bash
    dnf install -y amazon-cloudwatch-agent
    cat >/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<'CWCONFIG'
    {
      "metrics": {
        "namespace": "FinTech/EC2",
        "append_dimensions": {"InstanceId": "${aws:InstanceId}"},
        "metrics_collected": {
          "mem": {"measurement": ["mem_used_percent"], "metrics_collection_interval": 60},
          "disk": {"measurement": ["used_percent"], "resources": ["*"], "metrics_collection_interval": 60}
        }
      }
    }
    CWCONFIG
    /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json -s
  USERDATA

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
    volume_size = 20
  }

  depends_on = [aws_iam_role_policy_attachment.ssm, aws_iam_role_policy_attachment.cloudwatch_agent, local_sensitive_file.admin_private_key]
  tags = merge(var.tags, { Name = "${var.name}-admin" })
}
