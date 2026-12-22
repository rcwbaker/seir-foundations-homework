# Section 3, Steps 05-06: EC2 Instance resource with user data
resource "aws_instance" "myec2vm" {
  ami           = "ami-01552ab9e4036d558" # Amazon Linux 2023, eu-west-1
  instance_type = "t3.micro"
  user_data     = file("${path.module}/app1-install.sh")
  tags = {
    "Name" = "EC2 Demo"
  }
}
