variable "name" {
  description = "KMS key resource name."
  type        = string
}

variable "alias_name" {
  description = "KMS alias without the alias/ prefix."
  type        = string
}

variable "description" {
  description = "Purpose of the KMS key."
  type        = string
}

variable "deletion_window_in_days" {
  description = "Waiting period before a scheduled key deletion."
  type        = number
  default     = 30
  validation {
    condition     = var.deletion_window_in_days >= 7 && var.deletion_window_in_days <= 30
    error_message = "KMS deletion window must be between 7 and 30 days."
  }
}

variable "multi_region" {
  description = "Whether to create a multi-Region KMS key."
  type        = bool
  default     = false
}

variable "key_admin_role_arns" {
  description = "IAM role ARNs permitted to administer the key."
  type        = list(string)
  default     = []
}

variable "key_user_role_arns" {
  description = "IAM role ARNs permitted to use cryptographic operations."
  type        = list(string)
  default     = []
}

variable "service_principal_arns" {
  description = "AWS service principals permitted to use cryptographic operations."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}

variable "grant_service_principal_arns" {
  description = "AWS service principals allowed to create KMS grants for AWS resources."
  type        = list(string)
  default     = []
}
