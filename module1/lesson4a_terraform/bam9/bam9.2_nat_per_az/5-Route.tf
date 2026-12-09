# Public: one route table for all three public subnets, default route to the IGW.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.app1.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "public" }
}

resource "aws_route_table_association" "public" {
  count          = 3
  subnet_id      = local.public_subnets[count.index]
  route_table_id = aws_route_table.public.id
}

# Private: one route table PER AZ, each pointing at the NAT in its own AZ.
resource "aws_route_table" "private" {
  count  = 3
  vpc_id = aws_vpc.app1.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat[count.index].id
  }
  tags = { Name = "private-${local.azs[count.index]}" }
}

resource "aws_route_table_association" "private" {
  count          = 3
  subnet_id      = local.private_subnets[count.index]
  route_table_id = aws_route_table.private[count.index].id
}
