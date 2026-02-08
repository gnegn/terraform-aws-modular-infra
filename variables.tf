variable "region" {
  description = "AWS region"
  type        = string
}
variable "profile" {
  description = "AWS SSO profile"
  type        = string
}
variable "my_ip" {
  description = "IP address that is allowed to access Bastion"
  type        = string
}
variable "retention_in_days" {
  description = "How many days logs exist"
  type        = number
  default     = 3
}