resource "aws_route_table" "this" {
  for_each = toset(["public", "private-app", "private-data"])
  vpc_id   = aws_vpc.main.id
  tags     = { Name = "niletech-${each.key}-rt" }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.this["public"].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route" "app_nat" {
  route_table_id         = aws_route_table.this["private-app"].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main.id
}

resource "aws_route_table_association" "this" {
  for_each       = var.subnets
  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.this[each.value.tier].id
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids = [
    aws_route_table.this["private-app"].id,
    aws_route_table.this["private-data"].id,
  ]
  tags = { Name = "niletech-s3-endpoint" }
}
