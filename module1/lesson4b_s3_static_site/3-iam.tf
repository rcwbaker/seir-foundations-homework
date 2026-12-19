# Bucket policy provided by Aaron, rewritten (bonus) with the aws_iam_policy_document data source.
data "aws_iam_policy_document" "public_read" {
  statement {
    sid       = "PublicReadGetObject"
    effect    = "Allow"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.site.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.public_read.json

  # S3 rejects a public policy while Block Public Access is still on, and nothing in
  # this block references the access-block resource, so the ordering must be explicit.
  depends_on = [aws_s3_bucket_public_access_block.site]
}
