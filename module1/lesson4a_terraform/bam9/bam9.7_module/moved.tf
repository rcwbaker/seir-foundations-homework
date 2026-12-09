moved {
  from = aws_eip.nat
  to   = module.network.aws_eip.nat
}
moved {
  from = aws_internet_gateway.igw
  to   = module.network.aws_internet_gateway.igw
}
moved {
  from = aws_nat_gateway.nat
  to   = module.network.aws_nat_gateway.nat
}
moved {
  from = aws_route_table.private
  to   = module.network.aws_route_table.private
}
moved {
  from = aws_route_table.public
  to   = module.network.aws_route_table.public
}
moved {
  from = aws_route_table_association.private-eu-west-1a
  to   = module.network.aws_route_table_association.private-eu-west-1a
}
moved {
  from = aws_route_table_association.private-eu-west-1b
  to   = module.network.aws_route_table_association.private-eu-west-1b
}
moved {
  from = aws_route_table_association.private-eu-west-1c
  to   = module.network.aws_route_table_association.private-eu-west-1c
}
moved {
  from = aws_route_table_association.public-eu-west-1a
  to   = module.network.aws_route_table_association.public-eu-west-1a
}
moved {
  from = aws_route_table_association.public-eu-west-1b
  to   = module.network.aws_route_table_association.public-eu-west-1b
}
moved {
  from = aws_route_table_association.public-eu-west-1c
  to   = module.network.aws_route_table_association.public-eu-west-1c
}
moved {
  from = aws_subnet.private-eu-west-1a
  to   = module.network.aws_subnet.private-eu-west-1a
}
moved {
  from = aws_subnet.private-eu-west-1b
  to   = module.network.aws_subnet.private-eu-west-1b
}
moved {
  from = aws_subnet.private-eu-west-1c
  to   = module.network.aws_subnet.private-eu-west-1c
}
moved {
  from = aws_subnet.public-eu-west-1a
  to   = module.network.aws_subnet.public-eu-west-1a
}
moved {
  from = aws_subnet.public-eu-west-1b
  to   = module.network.aws_subnet.public-eu-west-1b
}
moved {
  from = aws_subnet.public-eu-west-1c
  to   = module.network.aws_subnet.public-eu-west-1c
}
moved {
  from = aws_vpc.app1
  to   = module.network.aws_vpc.app1
}
