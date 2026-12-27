variable "name" {
  description = "Name prefix for VPC resources."
  type        = string
}

variable "aws_region" {
  description = "AWS region used to construct VPC endpoint service names."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones used by subnet tiers."
  type        = list(string)
  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "At least two availability zones are required."
  }
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs; one per configured AZ."
  type        = list(string)
  validation {
    condition     = length(var.public_subnet_cidrs) == length(var.availability_zones)
    error_message = "Provide exactly one public subnet CIDR per availability zone."
  }
}

variable "private_subnet_cidrs" {
  description = "Private application subnet CIDRs."
  type        = list(string)
  validation {
    condition     = length(var.private_subnet_cidrs) == length(var.availability_zones)
    error_message = "Provide exactly one private subnet CIDR per availability zone."
  }
}

variable "database_subnet_cidrs" {
  description = "Isolated database subnet CIDRs."
  type        = list(string)
  validation {
    condition     = length(var.database_subnet_cidrs) == length(var.availability_zones)
    error_message = "Provide exactly one database subnet CIDR per availability zone."
  }
}

variable "create_internet_gateway" {
  description = "Create an Internet Gateway and public route."
  type        = bool
  default     = true
}

variable "enable_nat_gateway" {
  description = "Create NAT gateways for private subnet egress."
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  description = "Use one shared NAT gateway rather than one per AZ."
  type        = bool
  default     = true
}

variable "enable_vpc_endpoints" {
  description = "Create S3 and configured interface endpoints."
  type        = bool
  default     = true
}

variable "interface_endpoint_services" {
  description = "Short service names for interface endpoints, e.g. ecr.api, ecr.dkr, logs, sts, secretsmanager."
  type        = list(string)
  default     = ["ecr.api", "ecr.dkr", "logs", "sts", "secretsmanager"]
}

variable "database_port" {
  description = "Database TCP port permitted through the database NACL."
  type        = number
  default     = 5432
}

variable "flow_log_retention_in_days" {
  description = "CloudWatch retention period for VPC flow logs."
  type        = number
  default     = 365
}

variable "flow_log_kms_key_arn" {
  description = "Customer-managed KMS key ARN for VPC flow log encryption."
  type        = string
  default     = null
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
