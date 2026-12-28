resource "aws_vpc" "branch" {
  cidr_block           = var.branch_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "niletech-branch-cairo" }
}

resource "aws_internet_gateway" "branch" {
  vpc_id = aws_vpc.branch.id
  tags   = { Name = "niletech-branch-igw" }
}

resource "aws_subnet" "branch" {
  vpc_id     = aws_vpc.branch.id
  cidr_block = var.branch_cidr
  tags       = { Name = "niletech-branch-subnet" }
}

resource "aws_route_table" "branch" {
  vpc_id = aws_vpc.branch.id
  tags   = { Name = "niletech-branch-rt" }
}

resource "aws_route" "branch_internet" {
  route_table_id         = aws_route_table.branch.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.branch.id
}

resource "aws_route_table_association" "branch" {
  subnet_id      = aws_subnet.branch.id
  route_table_id = aws_route_table.branch.id
}
