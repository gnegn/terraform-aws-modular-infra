module "management_vpc" {
  source            = "./modules/vpc"
  vpc_name          = "Management-VPC"
  vpc_cidr          = "192.168.0.0/16"
  public_subnets    = ["192.168.1.0/24"]
  azs               = ["eu-north-1a"]
  retention_in_days = var.retention_in_days
}

module "app_vpc" {
  source            = "./modules/vpc"
  vpc_name          = "App-VPC"
  vpc_cidr          = "172.32.0.0/16"
  public_subnets    = ["172.32.1.0/24", "172.32.2.0/24"]
  private_subnets   = ["172.32.10.0/24", "172.32.11.0/24"]
  azs               = ["eu-north-1a", "eu-north-1b"]
  retention_in_days = var.retention_in_days
}
# Creating two VPCs using VPC module

resource "aws_ec2_transit_gateway" "tgw" {
  description = "main-tgw"
  tags = {
    Name = "main-tgw"
  }
}
# Transit Gateway

resource "aws_ec2_transit_gateway_vpc_attachment" "mgmt_attach" {
  subnet_ids         = module.management_vpc.public_subnet_ids
  transit_gateway_id = aws_ec2_transit_gateway.tgw.id
  vpc_id             = module.management_vpc.vpc_id
}

resource "aws_ec2_transit_gateway_vpc_attachment" "app_attach" {
  subnet_ids         = module.app_vpc.private_subnet_ids
  transit_gateway_id = aws_ec2_transit_gateway.tgw.id
  vpc_id             = module.app_vpc.vpc_id
}
# Attachment of VPCs to Transit Gateway

resource "aws_route" "mgmt_to_app" {
  route_table_id         = module.management_vpc.public_route_table_id
  destination_cidr_block = module.app_vpc.vpc_cidr
  transit_gateway_id     = aws_ec2_transit_gateway.tgw.id
}

resource "aws_route" "app_to_mgmt" {
  route_table_id         = module.app_vpc.private_route_table_id
  destination_cidr_block = module.management_vpc.vpc_cidr
  transit_gateway_id     = aws_ec2_transit_gateway.tgw.id
}
# Routes via Transit Gateway

module "security_group" {
  source      = "./modules/security"
  mgmt_vpc_id = module.management_vpc.vpc_id
  app_vpc_id  = module.app_vpc.vpc_id
  my_ip       = var.my_ip
}
# SG 

module "bastion" {
  source            = "./modules/bastion"
  subnet_id         = module.management_vpc.public_subnet_ids[0]
  security_group_id = module.security_group.bastion_sg_id
}
# Bastion Instance

module "app" {
  source                = "./modules/app"
  private_subnet_ids    = module.app_vpc.private_subnet_ids
  security_group_id     = module.security_group.app_sg_id
  instance_profile_name = module.iam_s3.instance_profile_name
  bucket_name           = module.iam_s3.s3_bucket_name
  key_name              = module.bastion.key_name
}
# App Instance

module "iam_s3" {
  source = "./modules/s3"
}
# S3 creation and security

module "alb" {
  source      = "./modules/alb"
  alb_subnets = module.app_vpc.public_subnet_ids
  vpc_id      = module.app_vpc.vpc_id
  asg_name    = module.app.asg_name
  alb_sg_id   = module.security_group.alb_sg_id
}
# ALB for App Instances