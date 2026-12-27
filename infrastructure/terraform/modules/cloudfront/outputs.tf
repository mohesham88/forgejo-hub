output "distribution_id" {
  description = "ID of the CloudFront distribution."
  value       = aws_cloudfront_distribution.forgejo.id
}

output "domain_name" {
  description = "CloudFront-assigned HTTPS hostname for Forgejo."
  value       = aws_cloudfront_distribution.forgejo.domain_name
}
