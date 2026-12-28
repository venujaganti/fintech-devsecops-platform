variable "name" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "key_name" { type = string }
variable "private_key_path" { type = string }
variable "admin_access_cidrs" {
  description = "Trusted IPv4 CIDRs allowed to SSH to the admin instance. Use your public IP with /32."
  type        = list(string)
  default     = []
}
variable "monitoring_access_cidrs" {
  description = "Trusted IPv4 CIDRs allowed to access Prometheus (9090) and Grafana (3000)."
  type        = list(string)
  default     = []
}
variable "tags" {
  type    = map(string)
  default = {}
}
