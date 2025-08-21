# Configure AWS Provider
provider "aws" {
  region = var.aws_region
}

# Configure AWS Provider for us-east-1 (required for CloudFront certificates)
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

# Configure Cloudflare Provider
provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

# Data source for Cloudflare zone
data "cloudflare_zone" "main" {
  name = var.domain_name
}

# S3 Website Module
module "s3_website" {
  source = "./modules/s3-website"
  
  bucket_name = var.bucket_name
  
  tags = var.tags
}

# CloudFlare Module for DNS and Certificate Validation
module "cloudflare_dns" {
  source = "./modules/cloudflare-dns"
  
  zone_id     = data.cloudflare_zone.main.id
  domain_name = var.domain_name
  subdomain   = var.subdomain
  
  # Certificate validation records will be passed from cloudfront module
  certificate_validation_records = module.cloudfront.certificate_validation_records
  
  # CloudFront domain name will be passed from cloudfront module
  cloudfront_domain_name = module.cloudfront.cloudfront_domain_name
}

# CloudFront Module
module "cloudfront" {
  source = "./modules/cloudfront"
  
  providers = {
    aws.us_east_1 = aws.us_east_1
  }
  
  bucket_name                = module.s3_website.bucket_name
  bucket_regional_domain_name = module.s3_website.bucket_regional_domain_name
  subdomain                  = var.subdomain
  
  tags = var.tags
}

# Update S3 bucket policy after CloudFront distribution is created
resource "aws_s3_bucket_policy" "website" {
  bucket = module.s3_website.bucket_name
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${module.s3_website.bucket_arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = module.cloudfront.cloudfront_distribution_arn
          }
        }
      }
    ]
  })
}