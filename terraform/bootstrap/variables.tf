variable "aws_region" {
  description = "Region where the Terraform state bucket is created."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name for tags."
  type        = string
  default     = "fintech-devsecops"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform state."
  type        = string
}

variable "kms_deletion_window_days" {
  description = "KMS key deletion waiting period."
  type        = number
  default     = 30
}
