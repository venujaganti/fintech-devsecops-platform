variable "name" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "public_subnet_ids" {
  type = list(string)
}
variable "certificate_arn" {
  type = string
}
variable "target_port" {
  type    = number
  default = 8000
}
variable "health_check_path" {
  type    = string
  default = "/health/live"
}
variable "internal" {
  type    = bool
  default = false
}
variable "tags" {
  type    = map(string)
  default = {}
}

variable "waf_log_kms_key_arn" {
  description = "Customer-managed KMS key ARN for WAF logs."
  type        = string
  default     = null
}
