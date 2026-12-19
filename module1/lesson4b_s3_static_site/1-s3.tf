# Bonus: Terraform picks a unique suffix so the bucket name never collides.
resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "site" {
  bucket        = "seir-static-site-ronniebaker-${random_id.suffix.hex}"
  force_destroy = true # lets terraform destroy remove the bucket even with objects in it
}

# Static website hosting: index document + custom error document.
resource "aws_s3_bucket_website_configuration" "site" {
  bucket = aws_s3_bucket.site.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

# Maarek's lab turns "Block all public access" off so a public bucket policy is allowed.
resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id

  block_public_acls       = true # still no ACLs (lab rule); only the policy grants access
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}
