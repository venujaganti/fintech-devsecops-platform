variable "project_name" {
  description = "Project identifier used in resource names and tags."
  type        = string
  default     = "fintech-devsecops"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS deployment region."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "VPC CIDR."
  type        = string
  default     = "10.20.0.0/16"
}

variable "availability_zones" {
  description = "Two or more availability zones in the selected region."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Configure at least two availability zones."
  }
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs."
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private application subnet CIDRs."
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]
}

variable "database_subnet_cidrs" {
  description = "Isolated database subnet CIDRs."
  type        = list(string)
  default     = ["10.20.21.0/24", "10.20.22.0/24"]
}

variable "enable_nat_gateway" {
  description = "Enable NAT for private subnet outbound access; incurs hourly and data charges."
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for development cost savings."
  type        = bool
  default     = true
}

variable "enable_vpc_endpoints" {
  description = "Enable VPC endpoints; interface endpoints have hourly and data charges."
  type        = bool
  default     = false
}

variable "interface_endpoint_services" {
  description = "AWS interface endpoint service suffixes."
  type        = list(string)
  default     = ["ecr.api", "ecr.dkr", "logs", "sts", "secretsmanager"]
}

variable "database_port" {
  description = "PostgreSQL database port."
  type        = number
  default     = 5432
}

variable "kms_admin_role_arns" {
  description = "Optional IAM role ARNs allowed to administer project KMS keys."
  type        = list(string)
  default     = []
}

variable "kms_user_role_arns" {
  description = "Optional IAM role ARNs allowed to use project KMS keys."
  type        = list(string)
  default     = []
}
