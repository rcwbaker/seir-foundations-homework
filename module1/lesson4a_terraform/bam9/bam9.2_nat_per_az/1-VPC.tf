# this  makes  vpc.id which is aws_vpc.app1.id
resource "aws_vpc" "app1" {
  cidr_block = "10.180.0.0/16"

  tags = {
    Name = "bam92"
    Service = "application1"
    Owner = "Chewbacca"
    Planet = "Mustafar"
  }
}
