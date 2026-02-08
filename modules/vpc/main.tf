resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = var.vpc_name
  }
}
# VPC Module

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  count                   = length(var.public_subnets)
  cidr_block              = var.public_subnets[count.index]
  map_public_ip_on_launch = true
  availability_zone       = var.azs[count.index]
  tags = {
    Name = "${var.vpc_name}-public-${count.index}"
  }
}
# Public Subnets Module

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.main.id
  count                   = length(var.private_subnets)
  cidr_block              = var.private_subnets[count.index]
  map_public_ip_on_launch = false
  availability_zone       = var.azs[count.index]
  tags = {
    Name = "${var.vpc_name}-private-${count.index}"
  }
}
# Private Subnets Module

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.vpc_name}-igw"
  }
}
# Internet Gateway Module

resource "aws_eip" "eip" {
  count      = length(var.private_subnets) > 0 ? 1 : 0 # if private subnet count isn't 0, return 1, otherwise return 0
  domain     = "vpc"
  depends_on = [aws_internet_gateway.igw]
}

resource "aws_nat_gateway" "ngw" {
  count         = length(var.private_subnets) > 0 ? 1 : 0
  allocation_id = aws_eip.eip[0].id
  subnet_id     = aws_subnet.public[0].id
  tags = {
    Name = "${var.vpc_name}-ngw"
  }
}

# Elastic IP and NAT Gateway Module are being created only if at least one private subnet exists.
# This is controlled by the `count` expression: when private_subnets length > 0, count = 1, otherwise 0.
# Using `count` makes the resource a list, so we must reference it with an index ([0]).
# This pattern avoids creating unnecessary NAT resources when there are no private subnets.

resource "aws_route_table" "rt_public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}
# Public Subnet Route Table Module.
# Number of route tables depends of the number of public subnets.

resource "aws_route_table" "rt_private" {
  vpc_id = aws_vpc.main.id
  count  = length(var.private_subnets) > 0 ? 1 : 0
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ngw[0].id
  }
}
# Private Subnet Route Table Module.
# Number of route tables depends of the number of priavate subnets.

resource "aws_route_table_association" "public_assoc" {
  count          = length(var.public_subnets)
  route_table_id = aws_route_table.rt_public.id
  subnet_id      = aws_subnet.public[count.index].id
}

resource "aws_route_table_association" "private_assoc" {
  count          = length(var.private_subnets)
  route_table_id = length(aws_route_table.rt_private) > 0 ? aws_route_table.rt_private[0].id : null
  subnet_id      = aws_subnet.private[count.index].id
}
# Public and Private subnet associations Modules

