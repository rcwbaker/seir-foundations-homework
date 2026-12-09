# BAM_9.6: the two values that changed by hand in every one of the 21 runs, now as input variables.
variable "vpc_name" {
  description = "Name tag for the VPC (the IGW becomes <vpc_name>_IG)"
  type        = string
  default     = "bam96"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,20}$", var.vpc_name))
    error_message = "vpc_name must be 3-21 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "second_octet" {
  description = "Second octet of the VPC CIDR 10.<second_octet>.0.0/16 (class rule: 10.1YY, so 100-199)"
  type        = number
  default     = 160
  validation {
    condition     = var.second_octet >= 100 && var.second_octet <= 199 && floor(var.second_octet) == var.second_octet
    error_message = "second_octet must be a whole number from 100 to 199 (10.1YY.0.0/16)."
  }
}
