variable "alb_subnets" {
  type = list(string)
}
variable "vpc_id" {
  type = string
}
variable "asg_name" {
  type = string
}
variable "alb_sg_id" {
  type = string
}