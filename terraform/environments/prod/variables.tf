variable "project_name" {
  description = "Project identifier used in resource names and tags."
  type        = string
  default     = "fintech-devsecops"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "aws_region" {
  description = "AWS deployment region."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "VPC CIDR."
  type        = string
  default     = "10.30.0.0/16"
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
  default     = ["10.30.1.0/24", "10.30.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private application subnet CIDRs."
  type        = list(string)
  default     = ["10.30.11.0/24", "10.30.12.0/24"]
}

variable "database_subnet_cidrs" {
  description = "Isolated database subnet CIDRs."
  type        = list(string)
  default     = ["10.30.21.0/24", "10.30.22.0/24"]
}

variable "enable_nat_gateway" {
  description = "Enable NAT for private subnet outbound access; incurs hourly and data charges. Required unless private AWS service endpoints cover all node bootstrap dependencies."
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use one shared NAT gateway for development cost savings."
  type        = bool
  default     = false
}

variable "enable_vpc_endpoints" {
  description = "Enable VPC endpoints; interface endpoints have hourly and data charges."
  type        = bool
  default     = true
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

variable "kubernetes_version" {
  description = "EKS Kubernetes version."
  type        = string
  default     = "1.34"
}

variable "cluster_endpoint_public_access" {
  description = "Enable public Kubernetes API access; keep disabled unless required."
  type        = bool
  default     = false
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Trusted public IPv4 CIDRs for Kubernetes API access."
  type        = list(string)
  default     = []
  validation {
    condition     = length(var.cluster_endpoint_public_access_cidrs) > 0 || !var.cluster_endpoint_public_access
    error_message = "Provide at least one trusted CIDR when public cluster access is enabled."
  }
}

variable "cluster_admin_role_arn" {
  description = "Optional IAM role ARN to grant EKS cluster administrator access."
  type        = string
  default     = null
}

variable "node_instance_types" {
  description = "EC2 instance types for EKS managed nodes."
  type        = list(string)
  default     = ["m7i-flex.large"]
}

variable "node_capacity_type" {
  description = "EKS node capacity type."
  type        = string
  default     = "ON_DEMAND"
}

variable "node_desired_size" {
  description = "Desired EKS worker node count."
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum EKS worker node count."
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum EKS worker node count."
  type        = number
  default     = 6
}

variable "node_disk_size" {
  description = "EKS worker node root disk size in GiB."
  type        = number
  default     = 50
}

variable "cluster_log_retention_days" {
  description = "EKS control plane log retention days."
  type        = number
  default     = 365
}

variable "workload_namespace" {
  description = "Namespace bound to the application IRSA role."
  type        = string
  default     = "fintech"
}

variable "workload_service_account_name" {
  description = "Service account bound to the application IRSA role."
  type        = string
  default     = "fintech-api"
}

variable "workload_secret_arns" {
  description = "Explicit Secrets Manager secret ARNs accessible by the application workload."
  type        = list(string)
  default     = []
}

variable "workload_kms_key_arns" {
  description = "Explicit KMS key ARNs accessible for secret decryption."
  type        = list(string)
  default     = []
}

variable "ecr_repository_names" {
  description = "ECR repositories to create."
  type        = set(string)
  default     = ["api"]
}

variable "ecr_tagged_image_retention_count" {
  description = "Number of tagged images to retain per ECR repository."
  type        = number
  default     = 20
}

variable "ecr_untagged_image_expiration_days" {
  description = "Days before untagged ECR images are expired."
  type        = number
  default     = 14
}

variable "enable_rds" {
  description = "Create the encrypted PostgreSQL RDS instance. RDS incurs ongoing charges."
  type        = bool
  default     = true
}

variable "database_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "fintech"
}

variable "database_master_username" {
  description = "RDS master username; its password is generated and stored by RDS in Secrets Manager."
  type        = string
  default     = "fintech_admin"
}

variable "database_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.medium"
}

variable "database_allocated_storage" {
  description = "Initial RDS storage in GiB."
  type        = number
  default     = 100
}

variable "database_max_allocated_storage" {
  description = "Maximum autoscaled RDS storage in GiB."
  type        = number
  default     = 500
}

variable "database_engine_version" {
  description = "PostgreSQL engine version available in the selected AWS region."
  type        = string
  default     = "16.4"
}

variable "database_backup_retention_days" {
  description = "Automated backup retention days."
  type        = number
  default     = 35
}

variable "database_multi_az" {
  description = "Enable Multi-AZ RDS deployment; increases cost."
  type        = bool
  default     = true
}

variable "application_secret_names" {
  description = "Empty Secrets Manager containers for application-managed secrets. Populate secret values outside Terraform."
  type        = set(string)
  default     = ["api-jwt-signing-key", "database-app-user"]
}

variable "enable_public_ingress" {
  description = "Create ACM, public ALB and Route 53 resources. Requires an owned domain and hosted zone."
  type        = bool
  default     = false
}

variable "api_domain_name" {
  description = "Fully qualified API hostname, e.g. api.example.com."
  type        = string
  default     = null
  nullable    = true
}

variable "api_subject_alternative_names" {
  description = "Optional ACM SANs."
  type        = list(string)
  default     = []
}

variable "route53_hosted_zone_id" {
  description = "Existing public Route 53 hosted zone ID for the API domain."
  type        = string
  default     = null
  nullable    = true
}

variable "api_target_port" {
  description = "Target port expected by the ALB IP target group."
  type        = number
  default     = 8000
}

variable "application_log_retention_days" {
  description = "Application and RDS CloudWatch log retention days."
  type        = number
  default     = 365
}

variable "cloudwatch_alarm_actions" {
  description = "Optional SNS topic ARNs to notify when CloudWatch alarms fire."
  type        = list(string)
  default     = []
}

variable "enable_admin_ec2" {
  description = "Create a public administrator EC2 host with SSM, restricted SSH, and CloudWatch monitoring."
  type        = bool
  default     = false
}
variable "admin_ec2_instance_type" {
  description = "Instance type for the administrator and monitoring host."
  type        = string
  default     = "t3.micro"
}
variable "admin_access_cidrs" {
  description = "Trusted public IPv4 CIDRs permitted to SSH to the administrator host. Use your current public IP followed by /32."
  type        = list(string)
  default     = []
}
variable "monitoring_access_cidrs" {
  description = "Trusted public IPv4 CIDRs permitted to access Prometheus (9090) and Grafana (3000) on the monitoring host."
  type        = list(string)
  default     = []
}
