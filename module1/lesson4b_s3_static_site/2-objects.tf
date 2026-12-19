# One object per file in site/, uploaded to the bucket root (no "folders").
locals {
  content_types = {
    html = "text/html"
    css  = "text/css"
    js   = "text/javascript"
    png  = "image/png"
  }
}

resource "aws_s3_object" "site" {
  for_each = fileset("site", "*")

  bucket       = aws_s3_bucket.site.id
  key          = each.value
  source       = "site/${each.value}"
  etag         = filemd5("site/${each.value}") # re-uploads a file when I edit it locally
  content_type = local.content_types[reverse(split(".", each.value))[0]]
}
