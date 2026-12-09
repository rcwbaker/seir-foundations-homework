# BAM_9.2: one NAT gateway per AZ instead of one shared NAT.
# If eu-west-1a goes down, private subnets in 1b and 1c keep their own way out,
# and no traffic crosses AZs to reach a NAT (no cross-AZ data charges).
locals {
  azs            = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]
  public_subnets = [aws_subnet.public-eu-west-1a.id, aws_subnet.public-eu-west-1b.id, aws_subnet.public-eu-west-1c.id]
  private_subnets = [aws_subnet.private-eu-west-1a.id, aws_subnet.private-eu-west-1b.id, aws_subnet.private-eu-west-1c.id]
}

resource "aws_eip" "nat" {
  count = 3
  vpc   = true
  tags  = { Name = "nat-${local.azs[count.index]}" }
}

resource "aws_nat_gateway" "nat" {
  count         = 3
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = local.public_subnets[count.index]
  tags          = { Name = "nat-${local.azs[count.index]}" }
  depends_on    = [aws_internet_gateway.igw]
}
