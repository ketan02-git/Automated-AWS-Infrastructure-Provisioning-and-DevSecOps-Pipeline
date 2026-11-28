
locals {
  az_map = {
    for index, az in var.availability_zones :
    az => index
  }

  # Use the first configured AZ for the single NAT Gateway.
  nat_az = var.availability_zones[0]

  nat_az_map = {
    (local.nat_az) = local.az_map[local.nat_az]
  }
}

# VPC

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# Internet Gateway

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Public Subnets

resource "aws_subnet" "public" {
  for_each = local.az_map

  vpc_id = aws_vpc.main.id

  availability_zone = each.key

  cidr_block = cidrsubnet(
    var.vpc_cidr,
    8,
    each.value
  )

  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-${each.key}"

    "kubernetes.io/role/elb" = "1"

    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  }
}

# Private Subnets

resource "aws_subnet" "private" {
  for_each = local.az_map

  vpc_id = aws_vpc.main.id

  availability_zone = each.key

  cidr_block = cidrsubnet(
    var.vpc_cidr,
    8,
    each.value + 10
  )

  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-private-${each.key}"

    "kubernetes.io/role/internal-elb" = "1"

    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  }
}

# Public Route Table

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# Single NAT Elastic IP

resource "aws_eip" "nat" {
  for_each = local.nat_az_map

  domain = "vpc"

  tags = {
    Name = "${var.project_name}-nat-eip-${each.key}"
  }
}

# Single NAT Gateway

resource "aws_nat_gateway" "main" {
  for_each = local.nat_az_map

  allocation_id = aws_eip.nat[each.key].id

  subnet_id = aws_subnet.public[each.key].id

  depends_on = [
    aws_internet_gateway.main
  ]

  tags = {
    Name = "${var.project_name}-nat-${each.key}"
  }
}

# Private Route Tables
# Both private subnets use the same NAT Gateway.

resource "aws_route_table" "private" {
  for_each = local.az_map

  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[local.nat_az].id
  }

  tags = {
    Name = "${var.project_name}-private-rt-${each.key}"
  }
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}

# DynamoDB Gateway Endpoint

resource "aws_vpc_endpoint" "dynamodb" {
  vpc_id = aws_vpc.main.id

  service_name = "com.amazonaws.${data.aws_region.current.region}.dynamodb"

  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    for route_table in aws_route_table.private :
    route_table.id
  ]

  tags = {
    Name = "${var.project_name}-dynamodb-endpoint"
  }
}

data "aws_region" "current" {}
