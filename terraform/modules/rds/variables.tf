variable "name" {
  type = string
}
variable "database_subnet_ids" {
  type = list(string)
}
variable "database_security_group_id" {
  type = string
}
variable "database_name" {
  type    = string
  default = "fintech"
}
variable "master_username" {
  type    = string
  default = "fintech_admin"
}
variable "instance_class" {
  type    = string
  default = "db.t4g.micro"
}
variable "allocated_storage" {
  type    = number
  default = 20
}
variable "max_allocated_storage" {
  type    = number
  default = 100
}
variable "engine_version" {
  type    = string
  default = "16.4"
}
variable "kms_key_arn" {
  type = string
}
variable "backup_retention_period" {
  type    = number
  default = 7
}
variable "multi_az" {
  type    = bool
  default = false
}
variable "deletion_protection" {
  type    = bool
  default = true
}
variable "skip_final_snapshot" {
  type    = bool
  default = false
}
variable "performance_insights_enabled" {
  type    = bool
  default = true
}
variable "monitoring_interval" {
  type    = number
  default = 60
}
variable "monitoring_role_arn" {
  type    = string
  default = null
}
variable "tags" {
  type    = map(string)
  default = {}
}
