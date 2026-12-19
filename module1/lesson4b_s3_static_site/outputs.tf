output "website_url" {
  description = "Static website endpoint (clickable in VS Code)"
  value       = "http://${aws_s3_bucket_website_configuration.site.website_endpoint}"
}

output "bucket_policy" {
  description = "Bucket policy JSON, for: terraform output -raw bucket_policy > policy.json"
  value       = aws_s3_bucket_policy.site.policy
}
