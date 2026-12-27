variable "name" {
  type = string
}
variable "log_retention_days" {
  type    = number
  default = 365
}
variable "kms_key_arn" {
  type    = string
  default = null
}
variable "rds_identifier" {
  type    = string
  default = null
}
variable "alb_arn_suffix" {
  type    = string
  default = null
}
variable "target_group_arn_suffix" {
  type    = string
  default = null
}
variable "alarm_actions" {
  type    = list(string)
  default = []
}
variable "tags" {
  type    = map(string)
  default = {}
}
