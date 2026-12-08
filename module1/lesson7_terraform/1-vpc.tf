# Lab 2 - deploy, modify and destroy a VPC
# Same CIDR as my Lesson 4 network design (second octet 193, subnets end in .0).
resource "aws_vpc" "ronnie_vpc" {
  cidr_block = "10.194.0.0/16"

  tags = {
    Name    = "ronnie-vpc-renamed"
    Owner   = "Ronnie Baker"
    Lesson  = "SEIR Class 8 - Terraform Lab 2"
  }
}
