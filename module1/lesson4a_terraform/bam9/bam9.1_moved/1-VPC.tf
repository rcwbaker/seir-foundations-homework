# this  makes vpc.id which is aws_vpc.mine.id (BAM_8.1: my Week 7 CIDR)
resource "aws_vpc" "mine_renamed" {
  cidr_block = "10.193.0.0/16"

  tags = {
    Name    = "mine"
    Service = "application1"
    Owner   = "Chewbacca"
    Planet  = "Mustafar"
  }
}
