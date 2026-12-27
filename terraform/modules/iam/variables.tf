variable "name" {
  description = "Name prefix for IAM resources."
  type        = string
}

variable "oidc_issuer_url" {
  description = "EKS OIDC issuer URL including https://."
  type        = string
}

variable "oidc_provider_arn" {
  description = "IAM OIDC provider ARN created for the EKS cluster."
  type        = string
}

variable "namespace" {
  description = "Kubernetes namespace allowed to assume the workload role."
  type        = string
  default     = "fintech"
}

variable "service_account_name" {
  description = "Kubernetes service account allowed to assume the workload role."
  type        = string
  default     = "fintech-api"
}

variable "secrets_manager_arns" {
  description = "Specific Secrets Manager secret ARNs the workload may read."
  type        = list(string)
  default     = []
}

variable "kms_key_arns" {
  description = "Specific KMS key ARNs the workload may use to decrypt secrets."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
