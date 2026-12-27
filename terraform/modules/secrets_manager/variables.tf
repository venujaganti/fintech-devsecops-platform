variable "name" {
  type = string
}
variable "kms_key_arn" {
  type = string
}
variable "recovery_window_in_days" {
  type    = number
  default = 30
}
variable "secret_names" {
  description = "Names of empty secret containers; populate values out-of-band after deployment."
  type        = set(string)
  default     = []
}
variable "tags" {
  type    = map(string)
  default = {}
}
