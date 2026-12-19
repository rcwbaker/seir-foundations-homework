# Week 10 "messing around": what happens when you remove an item from the MIDDLE of a list?
# terraform_data is a built-in resource with no cloud provider, so this costs nothing.

variable "subnets" {
  type    = list(string)
  default = ["public-a", "public-b", "public-c"]
}

# Version 1: count -> instances are addressed by POSITION: subnet_count[0], [1], [2]
resource "terraform_data" "subnet_count" {
  count = length(var.subnets)
  input = var.subnets[count.index]
}

# Version 2: for_each -> instances are addressed by KEY: subnet_each["public-a"], ...
resource "terraform_data" "subnet_each" {
  for_each = toset(var.subnets)
  input    = each.key
}
