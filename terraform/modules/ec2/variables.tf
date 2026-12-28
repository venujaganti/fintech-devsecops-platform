variable "name" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "instance_type" {
  type    = string
  default = "m7i-flex.large"
}
variable "key_name" { type = string }
variable "private_key_path" { type = string }
variable "admin_access_cidrs" {
  description = "Trusted IPv4 CIDRs allowed to SSH to the admin instance. Use your public IP with /32."
  type        = list(string)
  default     = []
}
variable "tags" {
  type    = map(string)
  default = {}
}
