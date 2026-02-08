variable "vpc_name" {
  type = string
}
variable "vpc_cidr" {
  type = string
}
variable "public_subnets" {
  type = list(string)
}
variable "private_subnets" {
  type    = list(string)
  default = []
}
variable "azs" {
  type = list(string)
}
variable "retention_in_days" {
  type = number
}