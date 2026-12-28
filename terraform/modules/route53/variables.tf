variable "hosted_zone_id" {
  type = string
}
variable "record_name" {
  type = string
}
variable "load_balancer_dns_name" {
  type = string
}
variable "load_balancer_zone_id" {
  type = string
}
variable "evaluate_target_health" {
  type    = bool
  default = true
}
