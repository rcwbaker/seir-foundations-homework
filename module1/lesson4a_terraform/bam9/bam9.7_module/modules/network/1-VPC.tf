# this  makes  vpc.id which is aws_vpc.app1.id
resource "aws_vpc" "app1" {
  cidr_block = "10.170.0.0/16"

  tags = {
    Name = "bam97"
    Service = "application1"
    Owner = "Chewbacca"
    Planet = "Mustafar"
  }
}
