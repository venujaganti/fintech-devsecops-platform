variable "project_name" {
  description = "Project name prefix for ECR repositories."
  type        = string
}

variable "repository_names" {
  description = "Repository suffixes to create, for example api and worker."
  type        = set(string)
  default     = ["api"]
}

variable "image_tag_mutability" {
  description = "ECR image tag mutability mode."
  type        = string
  default     = "IMMUTABLE"
  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}

variable "kms_key_arn" {
  description = "Optional customer-managed KMS key ARN for ECR encryption."
  type        = string
  default     = null
}

variable "tagged_image_retention_count" {
  description = "Number of tagged images to retain per repository."
  type        = number
  default     = 20
}

variable "untagged_image_expiration_days" {
  description = "Days before untagged images are expired."
  type        = number
  default     = 14
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
