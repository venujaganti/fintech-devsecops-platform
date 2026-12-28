variable "name" {
  description = "EKS cluster name."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes control plane version supported by the selected AWS provider."
  type        = string
  default     = "1.34"
}

variable "vpc_id" {
  description = "VPC ID for the cluster."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for EKS control plane and managed nodes."
  type        = list(string)
}

variable "cluster_endpoint_public_access" {
  description = "Enable public API endpoint access. Restrict it with cluster_endpoint_public_access_cidrs."
  type        = bool
  default     = false
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Trusted IPv4 CIDRs allowed to access the public Kubernetes API endpoint."
  type        = list(string)
  default     = []
  validation {
    condition     = length(var.cluster_endpoint_public_access_cidrs) > 0 || !var.cluster_endpoint_public_access
    error_message = "Specify at least one trusted CIDR when public endpoint access is enabled."
  }
}

variable "cluster_endpoint_private_access" {
  description = "Enable private API endpoint access."
  type        = bool
  default     = true
}

variable "cluster_admin_role_arn" {
  description = "Optional IAM role to grant cluster administrator access through an EKS access entry."
  type        = string
  default     = null
}

variable "node_instance_types" {
  description = "EC2 instance types for the managed node group."
  type        = list(string)
  default     = ["m7i-flex.large"]
}

variable "node_capacity_type" {
  description = "Managed node capacity type."
  type        = string
  default     = "ON_DEMAND"
  validation {
    condition     = contains(["ON_DEMAND", "SPOT"], var.node_capacity_type)
    error_message = "node_capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "node_desired_size" {
  description = "Desired worker node count."
  type        = number
  default     = 1
}

variable "node_min_size" {
  description = "Minimum worker node count."
  type        = number
  default     = 1
  validation {
    condition     = var.node_min_size >= 1 && var.node_min_size <= var.node_desired_size && var.node_desired_size <= var.node_max_size
    error_message = "Node scaling must satisfy 1 <= min_size <= desired_size <= max_size."
  }
}

variable "node_max_size" {
  description = "Maximum worker node count."
  type        = number
  default     = 2
}

variable "node_disk_size" {
  description = "Worker node root volume size in GiB."
  type        = number
  default     = 30
}

variable "cluster_log_retention_days" {
  description = "CloudWatch retention for EKS control plane logs."
  type        = number
  default     = 365
}

variable "cluster_encryption_key_arn" {
  description = "Optional KMS key ARN for EKS Kubernetes secret encryption."
  type        = string
  default     = null
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
