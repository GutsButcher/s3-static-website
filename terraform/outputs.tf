output "s3_bucket_name" {
  description = "Name of the S3 bucket"
  value       = module.s3_website.bucket_name
}

output "s3_bucket_website_endpoint" {
  description = "Website endpoint of the S3 bucket"
  value       = module.s3_website.website_endpoint
}

output "cloudfront_distribution_id" {
  description = "CloudFront Distribution ID"
  value       = module.cloudfront.cloudfront_distribution_id
}

output "cloudfront_domain_name" {
  description = "CloudFront Distribution Domain Name"
  value       = module.cloudfront.cloudfront_domain_name
}

output "website_url" {
  description = "Website URL"
  value       = "https://${var.subdomain}"
}

output "certificate_arn" {
  description = "ACM Certificate ARN"
  value       = module.cloudfront.certificate_arn
}